import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:chat_analyzer_ui/src/utils/zip_utils.dart';
import 'package:test/test.dart';

Uint8List zipOf(Map<String, String> files) {
  final archive = Archive();
  files.forEach((name, text) => archive.addFile(ArchiveFile.string(name, text)));
  return ZipEncoder().encodeBytes(archive);
}

void main() {
  test('lee un .txt en UTF-8', () {
    expect(readChatFile('chat.txt', utf8.encode('¡Año nuevo! 🎉')), '¡Año nuevo! 🎉');
  });

  test('usa latin1 si el .txt no es UTF-8 válido', () {
    expect(readChatFile('chat.txt', latin1.encode('año')), 'año');
  });

  test('extrae el .txt de un .zip aunque la extensión esté en mayúsculas', () {
    final bytes = zipOf({'foto.jpg': 'x', 'Chat de WhatsApp.txt': 'hola ñ'});
    expect(readChatFile('CHAT.ZIP', bytes), 'hola ñ');
  });

  test('rechaza un .zip sin .txt', () {
    expect(
      () => readChatFile('chat.zip', zipOf({'foto.jpg': 'x'})),
      throwsA(isA<ZipInvalidException>()),
    );
  });
}
