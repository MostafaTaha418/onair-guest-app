import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/files/attachment_picker.dart';
import 'package:on_air/core/files/image_sanitizer.dart';
import 'package:on_air/core/files/private_file_image.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/files/private_file_uploader.dart';
import 'package:on_air/core/files/private_image_viewer.dart';
import 'package:on_air/core/files/upload_limits.dart';
import 'package:on_air/design_system/components/message_bubble.dart'
    hide MessageAuthor, MessageSendState;
import 'package:on_air/design_system/components/state_views.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/support/data/mock_support_server.dart';
import 'package:on_air/features/support/domain/support_case.dart';
import 'package:on_air/features/support/presentation/case/case_details_cubit.dart';
import 'package:on_air/features/support/presentation/case/case_details_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_private_files.dart';
import '../../../helpers/fake_support_files.dart';
import '../../../helpers/fake_support_repository.dart';

void main() {
  late AppLocalizations l10n;
  late FakeConnectivity connectivity;
  late FakeSupportRepository repository;
  late FakePrivateFileServer files;
  late Directory directory;
  late PrivateFileStore store;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  setUp(() {
    connectivity = FakeConnectivity();
    repository = FakeSupportRepository();
    files = FakePrivateFileServer();
    directory = Directory.systemTemp.createTempSync('on_air_case_files');
    store = files.store(directory);
  });

  tearDown(() {
    connectivity.dispose();
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Future<void> pump(WidgetTester tester) async {
    final connectivityCubit = connectivity.createCubit();
    addTearDown(connectivityCubit.close);
    final router = GoRouter(
      initialLocation: '/case/${sampleSupportCase().id}',
      routes: [
        GoRoute(
          path: '/case/:id',
          builder: (context, state) => BlocProvider(
            create: (_) {
              final cubit = CaseDetailsCubit(
                caseId: state.pathParameters['id']!,
                repository: repository,
              );
              unawaited(cubit.load());
              return cubit;
            },
            child: CaseDetailsScreen(caseId: state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/support/new',
          builder: (_, state) => Text('new:${state.uri}'),
        ),
        GoRoute(
          path: '/support',
          builder: (_, _) => const Text('support-home'),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AttachmentPicker>.value(
            value: const EmptyAttachmentPicker(),
          ),
          RepositoryProvider<ImageSanitizer>.value(
            value: fakeSupportSanitizer(),
          ),
          RepositoryProvider<PrivateFileUploader>.value(
            value: fakeSupportUploader,
          ),
          RepositoryProvider<MockSupportServer?>.value(
            value: MockSupportServer(latency: Duration.zero),
          ),
          RepositoryProvider<PrivateFileStore>.value(value: store),
        ],
        child: BlocProvider<ConnectivityCubit>.value(
          value: connectivityCubit,
          child: MaterialApp.router(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: OnAirTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  CaseDetails withAttachments() {
    final base = sampleDetails();
    return base.copyWith(
      messages: [
        CaseMessage(
          id: 'm-photos',
          author: MessageAuthor.guest,
          body: 'photos',
          createdAt: DateTime.utc(2026, 11, 16, 11),
          attachments: const [
            AttachmentRef(
              id: 'photo-1',
              kind: AttachmentKind.image,
              sizeBytes: 2048,
            ),
            AttachmentRef(
              id: 'photo-2',
              kind: AttachmentKind.image,
              sizeBytes: 2048,
            ),
            AttachmentRef(
              id: 'receipt',
              kind: AttachmentKind.pdf,
              sizeBytes: 4096,
            ),
          ],
        ),
      ],
    );
  }

  testWidgets('sent photos show in the conversation, each fetched once', (
    tester,
  ) async {
    repository.detailPages.add(withAttachments());
    await pump(tester);
    await tester.pump();
    await settlePrivateImages(tester);

    expect(find.byType(PrivateFileImage), findsNWidgets(2));
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('PDF'), findsOneWidget);
    expect(files.downloads, 2, reason: 'the PDF is not fetched');

    // Leaving and entering the page again reads the device copies.
    await tester.pumpWidget(const SizedBox.shrink());
    repository.detailPages.add(withAttachments());
    await pump(tester);
    await tester.pump();
    await settlePrivateImages(tester);

    expect(find.byType(Image), findsNWidgets(2));
    expect(files.signed, 2);
    expect(files.downloads, 2);
  });

  testWidgets('tapping a photo opens it full screen without a new fetch', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final label = RegExp(l10n.claimEvidencePhoto('2', '2'));
    repository.detailPages.add(withAttachments());
    await pump(tester);
    await tester.pump();
    await settlePrivateImages(tester);

    expect(find.bySemanticsLabel(label), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('photo-2')));
    await tester.pumpAndSettle();
    await settlePrivateImages(tester);

    expect(find.byType(PrivateImageViewer), findsOneWidget);
    expect(find.text(l10n.claimEvidencePhoto('2', '2')), findsOneWidget);
    expect(files.downloads, 2);
    semantics.dispose();
  });

  testWidgets('a photo that failed to load can be retried', (tester) async {
    files.fail = true;
    repository.detailPages.add(withAttachments());
    await pump(tester);
    await tester.pump();
    await settlePrivateImages(tester);

    expect(find.byTooltip(l10n.claimPhotoFailed), findsNWidgets(2));

    files.fail = false;
    await tester.tap(find.byTooltip(l10n.claimPhotoFailed).first);
    await settlePrivateImages(tester);

    expect(find.byTooltip(l10n.claimPhotoFailed), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(files.downloads, 3);
  });

  for (final (name, size, keyboard) in [
    ('portrait', const Size(400, 800), 320.0),
    ('landscape', const Size(800, 360), 220.0),
  ]) {
    testWidgets('the reply box stays above the keyboard in $name', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester);
      await tester.pump();

      // Rotating and opening the keyboard happen once the conversation and its
      // reply box are there.
      tester.view.physicalSize = size;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump();

      final top = size.height - keyboard;
      expect(
        tester.getRect(find.byIcon(AppIcons.send)).bottom,
        lessThanOrEqualTo(top),
      );
      expect(
        tester.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(top),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows loading then conversation success', (tester) async {
    await pump(tester);
    expect(find.byType(LoadingView), findsOneWidget);
    await tester.pump();
    expect(find.byType(MessageBubble), findsOneWidget);
    expect(find.text('SC-1042'), findsOneWidget);
  });

  testWidgets('resolved notice appears above the composer', (tester) async {
    repository.detailPages.add(sampleDetails(status: CaseStatus.resolved));
    await pump(tester);
    await tester.pump();
    expect(find.text(l10n.supportResolvedNotice), findsOneWidget);
  });

  testWidgets('closed notice opens a new linked case', (tester) async {
    repository.detailPages.add(sampleDetails(status: CaseStatus.closed));
    await pump(tester);
    await tester.pump();
    expect(find.text(l10n.supportCaseClosed), findsOneWidget);
    await tester.tap(find.text(l10n.supportOpenNewCase));
    await tester.pumpAndSettle();
    expect(find.textContaining('booking='), findsOneWidget);
  });

  testWidgets('not found stays neutral and returns to support', (tester) async {
    repository.nextError = const AppFailure(
      ApiError(code: ErrorCode.notFound, messageKey: 'notFound'),
    );
    await pump(tester);
    await tester.pump();
    expect(find.text(l10n.supportCaseNotFound), findsOneWidget);
    expect(find.text(l10n.supportBackToSupport), findsOneWidget);
  });
}
