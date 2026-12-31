import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';

class ZipInvalidException implements Exception {
  final String message;
  ZipInvalidException(this.message);
  @override
  String toString() => 'ZipInvalidException: $message';
}

/// Returns the chat text of an exported file, given its [name] and [bytes].
///
/// Works on bytes instead of paths because browsers have no file system.
/// Throws [ZipInvalidException] if a ZIP file has no usable chat inside.
String readChatFile(String name, Uint8List bytes) =>
    name.toLowerCase().endsWith('.zip')
    ? extractFirstTxtFromZip(bytes)
    : _decodeText(bytes);

String _decodeText(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    // fallback to latin1 if utf8 fails
    return latin1.decode(bytes);
  }
}

/// Extracts the first .txt file contents from a ZIP file.
/// Throws [ZipInvalidException] if more than 10 nested zip files are found
/// or if no .txt file is present.
String extractFirstTxtFromZip(Uint8List bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);

  int innerZipCount = 0;
  ArchiveFile? txtEntry;

  for (final entry in archive) {
    final name = entry.name.toLowerCase();
    if (name.endsWith('.zip')) {
      innerZipCount++;
      if (innerZipCount > 10) {
        throw ZipInvalidException('ZIP inválido: contiene más de 10 archivos .zip internos');
      }
    }
    if (txtEntry == null && name.endsWith('.txt')) {
      txtEntry = entry;
    }
  }

  if (txtEntry == null) {
    throw ZipInvalidException('ZIP inválido: no contiene archivos .txt');
  }

  return _decodeText(txtEntry.content);
}
