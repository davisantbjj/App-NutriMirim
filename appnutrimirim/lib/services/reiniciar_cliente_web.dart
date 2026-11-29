import 'dart:async';
import 'package:web/web.dart' as web;

/// FlutterFire Web mantém o delegate encerrado em cache. Reinicia o runtime
/// após apagar a persistência, sem exigir Ctrl+R do usuário.
Future<void> reiniciarClienteAposLogout() async {
  web.window.location.reload();
  // Não permite outro login na instância encerrada enquanto a página sai.
  await Completer<void>().future;
}
