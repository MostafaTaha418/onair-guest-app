import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// A private photo shown from the device copy in [PrivateFileStore]. A failed
/// load offers a retry that fetches the file again.
final class PrivateFileImage extends StatefulWidget {
  const PrivateFileImage({
    required this.attachmentId,
    this.fit = BoxFit.cover,
    this.logicalWidth,
    super.key,
  });

  final String attachmentId;
  final BoxFit fit;

  /// The width it is drawn at, to decode no more than that. Null decodes the
  /// whole photo (the full-screen viewer).
  final double? logicalWidth;

  @override
  State<PrivateFileImage> createState() => _PrivateFileImageState();
}

final class _PrivateFileImageState extends State<PrivateFileImage> {
  late Future<File> _file = _load();
  ImageProvider? _provider;

  Future<File> _load() =>
      context.read<PrivateFileStore>().fileFor(widget.attachmentId);

  @override
  void didUpdateWidget(PrivateFileImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attachmentId != widget.attachmentId) {
      _provider = null;
      _file = _load();
    }
  }

  Future<void> _retry() async {
    final store = context.read<PrivateFileStore>();
    // A stored file that does not decode is dropped and fetched again.
    await _provider?.evict();
    await store.remove(widget.attachmentId);
    if (!mounted) return;
    setState(() {
      _file = store.fileFor(widget.attachmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.logicalWidth;
    final cacheWidth = width == null
        ? null
        : (width * MediaQuery.devicePixelRatioOf(context)).round();
    return FutureBuilder<File>(
      future: _file,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return ColoredBox(color: context.colors['detailCard']);
        }
        final file = snapshot.data;
        if (file == null) return _Failed(onRetry: () => unawaited(_retry()));
        final provider = _provider = ResizeImage.resizeIfNeeded(
          cacheWidth,
          null,
          FileImage(file),
        );
        return Image(
          image: provider,
          fit: widget.fit,
          width: width,
          height: width,
          errorBuilder: (_, _, _) =>
              _Failed(onRetry: () => unawaited(_retry())),
        );
      },
    );
  }
}

final class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors['detailCard'],
    child: Center(
      child: IconButton(
        tooltip: AppLocalizations.of(context).claimPhotoFailed,
        onPressed: onRetry,
        icon: const Icon(AppIcons.imageNotSupportedOutlined),
      ),
    ),
  );
}
