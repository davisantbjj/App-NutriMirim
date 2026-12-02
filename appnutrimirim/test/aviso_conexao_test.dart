import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appnutrimirim/repositories/firestore/offline.dart';
import 'package:appnutrimirim/services/conexao.dart';
import 'package:appnutrimirim/theme/app_theme.dart';
import 'package:appnutrimirim/widgets/aviso_conexao.dart';

class _ConnectivityFalsa implements Connectivity {
  _ConnectivityFalsa(this.atual);
  List<ConnectivityResult> atual;
  final mudancas = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => atual;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => mudancas.stream;
}

Future<void> _abrir(WidgetTester t) async {
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => AvisoConexao(child: child!),
      home: const Scaffold(body: Text('TELA')),
    ),
  );
}

void main() {
  tearDown(() {
    semConexao.value = false;
    gravacoesNaoConfirmadas.value = 0;
  });

  test('texto da faixa conforme a rede e as pendências', () {
    expect(AvisoConexao.texto(semRede: false, pendentes: 0), isNull);
    expect(
      AvisoConexao.texto(semRede: true, pendentes: 0),
      startsWith('Sem internet.'),
    );
    expect(
      AvisoConexao.texto(semRede: true, pendentes: 2),
      'Sem internet: 2 registros aguardando envio.',
    );
    expect(
      AvisoConexao.texto(semRede: false, pendentes: 1),
      'Enviando: 1 registro aguardando envio.',
    );
  });

  testWidgets('com rede e sem pendências, a faixa não aparece', (t) async {
    await _abrir(t);
    expect(find.text('TELA'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsNothing);
  });

  testWidgets('sem rede, a faixa aparece e some quando a rede volta', (
    t,
  ) async {
    await _abrir(t);
    semConexao.value = true;
    await t.pump();
    expect(find.textContaining('Sem internet'), findsOneWidget);
    expect(find.text('TELA'), findsOneWidget);

    gravacoesNaoConfirmadas.value = 1;
    await t.pump();
    expect(
      find.text('Sem internet: 1 registro aguardando envio.'),
      findsOneWidget,
    );

    semConexao.value = false;
    gravacoesNaoConfirmadas.value = 0;
    await t.pump();
    expect(find.textContaining('Sem internet'), findsNothing);
  });

  test('monitor acompanha a rede do aparelho', () async {
    final c = _ConnectivityFalsa([ConnectivityResult.none]);
    await iniciarMonitorConexao(c);
    expect(semConexao.value, isTrue);

    c.mudancas.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(Duration.zero);
    expect(semConexao.value, isFalse);

    c.mudancas.add([ConnectivityResult.none]);
    await Future<void>.delayed(Duration.zero);
    expect(semConexao.value, isTrue);
  });
}
