import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/file_size_format.dart';

class AttachmentTile extends StatelessWidget {
  const AttachmentTile({
    super.key,
    required this.name,
    required this.kind,
    this.size,
    required this.isDownloading,
    required this.onOpen,
    this.progress,
  });

  final String name;
  final String kind;
  final int? size;
  final bool isDownloading;
  final double? progress;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final sizeBytes = size;
    final subtitle = sizeBytes != null && sizeBytes > 0
        ? '$kind \u00b7 ${formatFileSize(sizeBytes, strings)}'
        : kind;
    return ListTile(
      title: Text(name),
      subtitle: Text(subtitle),
      onTap: onOpen,
      trailing: isDownloading
          ? SizedBox.square(
              dimension: AppDimens.downloadIndicatorSize,
              child: CircularProgressIndicator(value: progress),
            )
          : IconButton(
              tooltip: strings.downloadAttachment,
              onPressed: onOpen,
              icon: const Icon(Icons.download_outlined),
            ),
    );
  }
}
