import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/redirect.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/env/env_config.dart';
import 'package:on_air/design_system/components/on_air_primary_button.dart';
import 'package:on_air/design_system/components/on_air_text_field.dart';
import 'package:on_air/design_system/components/social_sign_in_button.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/domain/password_rule.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/auth/presentation/auth_error_message.dart';
import 'package:on_air/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:on_air/features/auth/presentation/widgets/auth_flow_scaffold.dart';
import 'package:on_air/features/auth/presentation/widgets/password_strength_hint.dart';
import 'package:on_air/features/auth/presentation/widgets/rapid_submit_guard.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

final class LoginScreen extends StatefulWidget {
  const LoginScreen({this.registration = false, super.key});

  final bool registration;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

final class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showValidation = false;
  bool _loading = false;
  bool _acceptedTerms = false;
  String? _requestError;
  String? _generalError;
  final _submitGuard = RapidSubmitGuard();
  final _socialSubmitGuard = RapidSubmitGuard();
  AuthCubit? _cubit;

  @override
  void initState() {
    super.initState();
    for (final controller in [_name, _email, _password]) {
      controller.addListener(_submitGuard.reset);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Harnesses that pump the raw screen (goldens) have no AuthCubit.
    AuthCubit? cubit;
    try {
      cubit = context.read<AuthCubit>();
    } on ProviderNotFoundException {
      cubit = null;
    }
    if (!identical(cubit, _cubit)) {
      _detach(_cubit);
      _cubit = cubit?..social.addListener(_onSocialChanged);
    }
  }

  void _onSocialChanged() {
    if (mounted) setState(() {});
  }

  /// The cubit may close before this screen unmounts; a disposed notifier
  /// must not be touched again.
  void _detach(AuthCubit? cubit) {
    if (cubit == null || cubit.isClosed) return;
    cubit.social.removeListener(_onSocialChanged);
  }

  bool get _validEmail => RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  ).hasMatch(_email.text.trim());
  bool get _validName {
    final value = _name.text.trim();
    return value.length >= 2 && value.length <= 80;
  }

  bool get _validEmailForm =>
      _validEmail &&
      (widget.registration
          ? PasswordRule.isValid(_password.text)
          : _password.text.isNotEmpty) &&
      (!widget.registration || (_validName && _acceptedTerms));

  String? _requiredOrInvalid(
    String value,
    bool valid,
    String invalidMessage,
    AppLocalizations l10n,
  ) {
    if (!_showValidation || valid) return null;
    return value.trim().isEmpty ? l10n.authFieldRequired : invalidMessage;
  }

  String? _passwordError(AppLocalizations l10n) {
    if (!_showValidation) return null;
    if (_password.text.isEmpty) return l10n.authFieldRequired;
    if (widget.registration && !PasswordRule.isValid(_password.text)) {
      return l10n.authPasswordRule;
    }
    return null;
  }

  @override
  void dispose() {
    _detach(_cubit);
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    if (_loading) return;
    if (!_validEmailForm) {
      setState(() => _showValidation = true);
      return;
    }
    await _runRequest(() async {
      if (widget.registration) {
        final config = await context.read<AppConfigSource>().load(
          refresh: true,
        );
        if (!mounted) return;
        // No phone here any more (S005 US6): «أكّد رقمك» collects it after
        // the email code.
        // The signup metadata carries the app's language (FR-016), the same
        // way «أكّد رقمك» sends it with the phone.
        await context.read<AuthCubit>().requestEmailSignup(
          _name.text,
          _email.text,
          _password.text,
          config.currentTermsVersion,
          locale: Localizations.localeOf(context).languageCode,
        );
      } else {
        await context.read<AuthCubit>().signInEmail(
          _email.text,
          _password.text,
        );
      }
    });
  }

  Future<void> _runRequest(Future<void> Function() request) async {
    if (_loading || !_submitGuard.tryEnter()) return;
    setState(() {
      _loading = true;
      _requestError = null;
      _generalError = null;
    });
    try {
      await request();
      if (!mounted) return;
      final authState = context.read<AuthCubit>().state;
      if (authState is SignedIn) {
        final origin = GoRouterState.of(context).uri.queryParameters['from'];
        final destination = resolveAuthReturnDestination(origin);
        // Only an explicitly incomplete account enters «أكّد رقمك»; a
        // suspended or unknown one goes to the destination and the redirect
        // decides from there.
        context.go(
          authState.account.needsPhoneStep
              ? Uri(
                  path: AppRoutes.completeProfile,
                  queryParameters: {'from': destination},
                ).toString()
              : destination,
        );
        return;
      }
      // Only confirm when a code was really sent (not when rate-limited).
      if (mounted && context.read<AuthCubit>().state is CodeSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).authCodeSent)),
        );
        // The redirect's refresh pass re-evaluates an app route (not this
        // pushed screen) and cannot see this screen's `from`; navigate to
        // the code screen explicitly and carry the return target, so
        // sign-in ends where the guest started (SC-007, research R10).
        // The *return* destination keeps account-gated routes, unlike a
        // cancellation: after the code the guest is signed in.
        final origin = GoRouterState.of(context).uri.queryParameters['from'];
        context.go(
          Uri(
            path: AppRoutes.otp,
            queryParameters: {'from': resolveAuthReturnDestination(origin)},
          ).toString(),
        );
      }
    } on AuthRequestRejected catch (error) {
      if (!mounted) return;
      setState(() {
        _requestError = error.code;
        if (!_inlineCodes.contains(error.code)) {
          _generalError = authErrorMessage(error, AppLocalizations.of(context));
        }
      });
    } on Object catch (error) {
      // Rate limit, no connection, or anything unexpected (FR-029, FR-039).
      if (mounted) {
        setState(
          () => _generalError = authErrorMessage(
            error,
            AppLocalizations.of(context),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Codes that already have their own message next to the related field.
  static const _inlineCodes = {'INVALID_CREDENTIALS'};

  bool get _socialBusy => _cubit?.social.value.busy != null;

  void _signInWithGoogle() =>
      unawaited(_signInWithSocial((cubit) => cubit.signInWithGoogle()));

  void _signInWithApple() =>
      unawaited(_signInWithSocial((cubit) => cubit.signInWithApple()));

  Future<void> _signInWithSocial(
    Future<void> Function(AuthCubit cubit) signIn,
  ) async {
    if (!_socialSubmitGuard.tryEnter()) return;
    final cubit = _cubit;
    if (cubit == null) return;
    final router = GoRouter.maybeOf(context);
    final origin = router == null
        ? null
        : GoRouterState.of(context).uri.queryParameters['from'];
    await signIn(cubit);
    if (!mounted) return;
    final authState = cubit.state;
    if (authState is! SignedIn || router == null) return;
    final destination = resolveAuthReturnDestination(origin);
    router.go(
      authState.account.needsPhoneStep
          ? Uri(
              path: AppRoutes.completeProfile,
              queryParameters: {'from': destination},
            ).toString()
          : destination,
    );
  }

  bool _googleVisible(BuildContext context) {
    try {
      final env = context.read<EnvConfig>();
      // Mock mode always shows it (no client id exists there).
      if (env.backendMode == BackendMode.mock) return true;
      return env.googleServerClientId != null;
    } on ProviderNotFoundException {
      // Harnesses without an env (tests) behave like mock mode.
      return true;
    }
  }

  bool _isMockMode(BuildContext context) {
    try {
      return context.read<EnvConfig>().backendMode == BackendMode.mock;
    } on ProviderNotFoundException {
      return true;
    }
  }

  /// Debug-only scenario picker so testers can reach every mock social
  /// outcome (T034).
  Future<void> _pickMockScenario(BuildContext context) async {
    final repo = context.read<AuthRepository>();
    if (repo is! MockAuthRepository) return;
    final picked = await showDialog<MockSocialScenario>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Mock social scenario'),
        children: [
          for (final scenario in MockSocialScenario.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, scenario),
              child: Text(scenario.name),
            ),
        ],
      ),
    );
    if (picked != null) repo.scenario = picked;
  }

  Widget _socialSection(AppLocalizations l10n) {
    final social = _cubit?.social.value ?? const SocialSignInUiState();
    final showApple = defaultTargetPlatform == TargetPlatform.iOS;
    final showGoogle = _googleVisible(context);
    if (!showApple && !showGoogle) return const SizedBox.shrink();
    final mockPicker = kDebugMode && _isMockMode(context)
        ? () => _pickMockScenario(context)
        : null;
    return Column(
      children: [
        if (social.errorKey != null) ...[
          const SizedBox(height: Dimens.space12),
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              l10n.authSocialFailed,
              key: const ValueKey('social-auth-error'),
              style: TextStyle(color: context.colors.errorText),
            ),
          ),
        ],
        const SizedBox(height: Dimens.space24),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: Dimens.space12,
              ),
              child: Text(l10n.authOr),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: Dimens.space16),
        Wrap(
          spacing: Dimens.space16,
          alignment: WrapAlignment.center,
          children: [
            if (showApple)
              SocialSignInButton(
                provider: SocialProvider.apple,
                onPressed: _socialBusy ? null : _signInWithApple,
                busy: social.busy == SocialProvider.apple,
              ),
            if (showGoogle)
              SocialSignInButton(
                provider: SocialProvider.google,
                onPressed: _socialBusy ? null : _signInWithGoogle,
                busy: social.busy == SocialProvider.google,
                onLongPress: mockPicker,
              ),
          ],
        ),
      ],
    );
  }

  Widget _generalErrorText() => Padding(
    padding: const EdgeInsetsDirectional.only(top: Dimens.space12),
    child: Semantics(
      container: true,
      liveRegion: true,
      child: Text(
        _generalError!,
        key: const ValueKey('auth-request-error'),
        style: TextStyle(color: context.colors.errorText),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final compact = MediaQuery.sizeOf(context).height < 700;
    final invalidCredentials = _requestError == 'INVALID_CREDENTIALS';
    if (!widget.registration) {
      return _buildSignIn(l10n, invalidCredentials: invalidCredentials);
    }
    return AuthFlowScaffold(
      topSpaceFactor: 0.08,
      minTopSpace: compact ? 24 : 40,
      maxTopSpace: 56,
      onBack: () => context.go(AppRoutes.login),
      children: [
        const AuthBrandHeader(),
        SizedBox(height: compact ? Dimens.space24 : Dimens.space32),
        Text(l10n.authRegisterTitle, style: context.textStyles.authTitle),
        const SizedBox(height: Dimens.space4),
        _accountSwitch(l10n),
        const SizedBox(height: Dimens.space24),
        ..._emailFields(l10n, invalidCredentials),
      ],
    );
  }

  Widget _buildSignIn(
    AppLocalizations l10n, {
    required bool invalidCredentials,
  }) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: colors.gradient('authBackground')),
      child: Scaffold(
        backgroundColor: colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: colors.transparent,
          surfaceTintColor: colors.transparent,
          elevation: 0,
          leading: IconButton(
            key: const ValueKey('close-login-button'),
            tooltip: l10n.authClose,
            onPressed: _cancelSignIn,
            icon: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? AppIcons.chevronRight
                  : AppIcons.chevronLeft,
            ),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final topSpace = ((constraints.maxHeight - 560) * 0.15 + 24)
                  .clamp(
                    24.0,
                    64.0,
                  );
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      28,
                      topSpace,
                      28,
                      Dimens.space32,
                    ),
                    children: [
                      const AuthBrandHeader(),
                      const SizedBox(height: Dimens.space32),
                      Text(l10n.signIn, style: context.textStyles.authTitle),
                      const SizedBox(height: Dimens.space4),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _accountSwitch(l10n),
                      ),
                      const SizedBox(height: Dimens.space40),
                      ..._signInEmailFields(l10n, invalidCredentials),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _signInEmailFields(
    AppLocalizations l10n,
    bool invalidCredentials,
  ) => [
    OnAirTextField(
      key: const ValueKey('email-field'),
      controller: _email,
      label: l10n.email,
      prefixIcon: AppIcons.mailOutlineRounded,
      pill: true,
      keyboardType: TextInputType.emailAddress,
      enabled: !_loading,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      errorText: _requiredOrInvalid(
        _email.text,
        _validEmail,
        l10n.authEmailInvalid,
        l10n,
      ),
      onChanged: (_) => setState(() {
        _requestError = null;
        _generalError = null;
      }),
    ),
    const SizedBox(height: Dimens.space20),
    OnAirTextField(
      key: const ValueKey('password-field'),
      controller: _password,
      label: l10n.password,
      prefixIcon: AppIcons.lockOutlineRounded,
      suffix: _forgotBelowField ? null : _forgotPasswordAction(l10n),
      pill: true,
      obscureText: true,
      enabled: !_loading,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      errorText: _passwordError(l10n),
      onChanged: (_) => setState(() {
        _requestError = null;
        _generalError = null;
      }),
      onSubmitted: (_) => _submitEmail(),
    ),
    if (_forgotBelowField)
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: _forgotPasswordAction(l10n),
      ),
    if (invalidCredentials) ...[
      const SizedBox(height: Dimens.space12),
      Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          l10n.authInvalidCredentials,
          key: const ValueKey('email-auth-error'),
          style: TextStyle(color: context.colors.errorText),
        ),
      ),
    ],
    if (_generalError != null) _generalErrorText(),
    const SizedBox(height: Dimens.space40),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SizedBox(
        width: 205,
        child: OnAirPrimaryButton(
          key: const ValueKey('email-submit-button'),
          label: l10n.signIn,
          onPressed: (_loading || _socialBusy) ? null : _submitEmail,
          isLoading: _loading,
          gradient: true,
          pill: true,
          height: 62,
        ),
      ),
    ),
    _socialSection(l10n),
  ];

  bool get _forgotBelowField =>
      MediaQuery.textScalerOf(context).scale(1) > 1.15 ||
      MediaQuery.sizeOf(context).width < 350;

  Widget _forgotPasswordAction(AppLocalizations l10n) => TextButton(
    key: const ValueKey('forgot-password-action'),
    onPressed: () => context.go(AppRoutes.forgotPassword),
    style: TextButton.styleFrom(foregroundColor: context.colors['textAccent']),
    child: Text(l10n.authForgotPassword),
  );

  void _cancelSignIn() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    final origin = GoRouterState.of(context).uri.queryParameters['cancelTo'];
    router.go(resolveAuthCancelDestination(origin));
  }

  List<Widget> _emailFields(
    AppLocalizations l10n,
    bool invalidCredentials,
  ) => [
    if (widget.registration) ...[
      OnAirTextField(
        key: const ValueKey('email-name-field'),
        controller: _name,
        label: l10n.fullName,
        prefixIcon: AppIcons.personOutlineRounded,
        pill: true,
        enabled: !_loading,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        errorText: _requiredOrInvalid(
          _name.text,
          _validName,
          l10n.authNameInvalid,
          l10n,
        ),
        onChanged: (_) => setState(() => _generalError = null),
      ),
      const SizedBox(height: Dimens.space20),
    ],
    OnAirTextField(
      key: const ValueKey('email-field'),
      controller: _email,
      label: l10n.email,
      prefixIcon: AppIcons.mailOutlineRounded,
      pill: true,
      keyboardType: TextInputType.emailAddress,
      enabled: !_loading,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      errorText: _requiredOrInvalid(
        _email.text,
        _validEmail,
        l10n.authEmailInvalid,
        l10n,
      ),
      onChanged: (_) => setState(() {
        _requestError = null;
        _generalError = null;
      }),
    ),
    const SizedBox(height: Dimens.space20),
    OnAirTextField(
      key: const ValueKey('password-field'),
      controller: _password,
      label: l10n.password,
      prefixIcon: AppIcons.lockOutlineRounded,
      pill: true,
      obscureText: true,
      enabled: !_loading,
      textInputAction: TextInputAction.done,
      autofillHints: [
        if (widget.registration)
          AutofillHints.newPassword
        else
          AutofillHints.password,
      ],
      errorText: _passwordError(l10n),
      onChanged: (_) => setState(() {
        _requestError = null;
        _generalError = null;
      }),
      onSubmitted: (_) => _submitEmail(),
    ),
    const SizedBox(height: Dimens.space8),
    PasswordStrengthHint(password: _password.text),
    if (widget.registration)
      CheckboxListTile(
        key: const ValueKey('email-terms-checkbox'),
        contentPadding: EdgeInsets.zero,
        value: _acceptedTerms,
        onChanged: _loading
            ? null
            : (value) => setState(() => _acceptedTerms = value ?? false),
        title: Text(l10n.authAcceptTerms),
        subtitle: _showValidation && !_acceptedTerms
            ? Text(l10n.authTermsRequired)
            : null,
        controlAffinity: ListTileControlAffinity.leading,
      ),
    if (invalidCredentials)
      Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          l10n.authInvalidCredentials,
          key: const ValueKey('email-auth-error'),
          style: TextStyle(color: context.colors.errorText),
        ),
      ),
    if (_generalError != null) _generalErrorText(),
    const SizedBox(height: Dimens.space24),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SizedBox(
        width: 230,
        child: OnAirPrimaryButton(
          key: const ValueKey('email-submit-button'),
          label: l10n.authSignUpWithEmail,
          onPressed: (_loading || _socialBusy) ? null : _submitEmail,
          isLoading: _loading,
          gradient: true,
          pill: true,
          height: 62,
        ),
      ),
    ),
    _socialSection(l10n),
  ];

  Widget _accountSwitch(AppLocalizations l10n) => Wrap(
    alignment: widget.registration ? WrapAlignment.center : WrapAlignment.start,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(widget.registration ? l10n.authHasAccount : l10n.authNoAccount),
      TextButton(
        onPressed: () {
          final current = GoRouterState.of(context).uri;
          context.go(
            Uri(
              path: widget.registration ? AppRoutes.login : AppRoutes.register,
              queryParameters: {
                if (current.queryParameters['from'] case final String from)
                  'from': from,
                if (current.queryParameters['cancelTo']
                    case final String cancelTo)
                  'cancelTo': cancelTo,
              },
            ).toString(),
          );
        },
        style: TextButton.styleFrom(
          foregroundColor: context.colors['textAccent'],
        ),
        child: Text(widget.registration ? l10n.signIn : l10n.authCreateAccount),
      ),
    ],
  );
}
