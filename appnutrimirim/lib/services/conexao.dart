import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Se o aparelho está sem rede (RF08/RF16), pelo `connectivity_plus`.
///
/// Começa como "com rede" e é atualizado por [iniciarMonitorConexao] (no
/// `main.dart`). Nos testes fica parado; para simular, atribua o valor.
///
/// O pacote diz se há Wi-Fi ou dados móveis, não se a internet responde: com
/// sinal muito fraco ele pode dizer "com rede". Por isso o aviso também usa
/// as gravações ainda não confirmadas (`Repositorios.gravacoesPendentes`).
final ValueNotifier<bool> semConexao = ValueNotifier<bool>(false);

StreamSubscription<List<ConnectivityResult>>? _assinatura;

bool _semRede(List<ConnectivityResult> r) =>
    r.isEmpty || r.every((c) => c == ConnectivityResult.none);

/// Lê o estado atual e passa a acompanhar as mudanças de rede.
Future<void> iniciarMonitorConexao([Connectivity? connectivity]) async {
  final c = connectivity ?? Connectivity();
  await _assinatura?.cancel();
  _assinatura = c.onConnectivityChanged.listen(
    (r) => semConexao.value = _semRede(r),
    onError: (Object _) {},
  );
  try {
    semConexao.value = _semRede(await c.checkConnectivity());
  } catch (_) {
    // Sem como saber: mantém "com rede" e deixa o aviso para as pendências.
  }
}
