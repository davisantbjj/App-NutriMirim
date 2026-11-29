import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui';
import 'package:web/web.dart' as web;

Future<void> exportarPdf(Uint8List bytes, String nome, {Rect? origem}) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/pdf'),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = nome;
  web.document.body!.appendChild(link);
  try {
    link.click();
  } finally {
    link.remove();
    // Dá tempo ao navegador para consumir o arquivo antes de liberar a URL.
    Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
  }
}
