import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import 'portal_contract.dart';

@singleton
class AttachmentCache {
  AttachmentCache() : _tempDirectory = getTemporaryDirectory;

  AttachmentCache.withDirectory(this._tempDirectory);

  static const int maxFileNameLength = 120;
  static const int _maxKeyPrefixLength = 48;
  static const int _maxExtensionLength = 16;

  final Future<Directory> Function() _tempDirectory;

  Future<String> pathFor(String id, String fileName) async {
    final directory = await _tempDirectory();
    final basename = fileName.replaceAll('\\', '/').split('/').last.trim();
    final safeBase = basename.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_');
    final normalizedName =
        safeBase.isEmpty || safeBase == '.' || safeBase == '..'
        ? PortalContract.defaultAttachmentName
        : safeBase;

    final safeId = Uri.encodeComponent(
      id,
    ).replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_');
    final keyPrefix = safeId.length > _maxKeyPrefixLength
        ? safeId.substring(0, _maxKeyPrefixLength)
        : safeId;
    final hash = _stableHash('$id|$fileName');
    final prefix = '$hash-$keyPrefix-';

    final dotIndex = normalizedName.lastIndexOf('.');
    final hasValidExt =
        dotIndex > 0 &&
        dotIndex < normalizedName.length - 1 &&
        normalizedName.length - dotIndex <= _maxExtensionLength;
    final ext = hasValidExt ? normalizedName.substring(dotIndex) : '';
    final stem = hasValidExt
        ? normalizedName.substring(0, dotIndex)
        : normalizedName;

    final availableForStem = maxFileNameLength - prefix.length - ext.length;
    final clippedStem = availableForStem <= 0
        ? ''
        : stem.length > availableForStem
        ? stem.substring(0, availableForStem)
        : stem;
    final combined = '$prefix$clippedStem$ext';
    return '${directory.path}/$combined';
  }

  static String _stableHash(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
