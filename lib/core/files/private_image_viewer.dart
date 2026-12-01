import 'dart:async';

import 'package:flutter/material.dart';
import 'package:on_air/core/files/private_file_image.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// Full-screen private photos: swipe and pinch only, no download, no share.
final class PrivateImageViewer extends StatefulWidget {
  const PrivateImageViewer({
    required this.attachmentIds,
    required this.initialIndex,
    super.key,
  });

  final List<String> attachmentIds;
  final int initialIndex;

  static void open(
    BuildContext context, {
    required List<String> attachmentIds,
    required int initialIndex,
  }) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PrivateImageViewer(
          attachmentIds: attachmentIds,
          initialIndex: initialIndex,
        ),
      ),
    ),
  );

  @override
  State<PrivateImageViewer> createState() => _PrivateImageViewerState();
}

final class _PrivateImageViewerState extends State<PrivateImageViewer> {
  late int _page = widget.initialIndex;
  late final _controller = PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.claimEvidencePhoto(
            '${_page + 1}',
            '${widget.attachmentIds.length}',
          ),
        ),
        leading: IconButton(
          icon: const Icon(AppIcons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        onPageChanged: (page) => setState(() => _page = page),
        itemCount: widget.attachmentIds.length,
        itemBuilder: (context, index) => InteractiveViewer(
          child: SizedBox.expand(
            child: PrivateFileImage(
              attachmentId: widget.attachmentIds[index],
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
