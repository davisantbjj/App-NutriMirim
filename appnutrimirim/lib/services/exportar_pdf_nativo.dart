import 'dart:typed_data';
import 'dart:ui';
import 'package:share_plus/share_plus.dart';

Future<void> exportarPdf(Uint8List bytes, String nome, {Rect? origem}) async {
  final resultado = await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
      fileNameOverrides: [nome],
      sharePositionOrigin: origem,
    ),
  );
  if (resultado.status == ShareResultStatus.unavailable) {
    throw StateError('Compartilhamento indisponível');
  }
}
