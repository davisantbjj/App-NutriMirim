// Falsos do Firestore, como em sessao_service_test.dart.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appnutrimirim/repositories/firestore/offline.dart';
import 'package:appnutrimirim/repositories/repositorios.dart';

/// Documento falso: o servidor responde depois de [atrasoServidor] (ou
/// nunca, se nulo) e o cache responde na hora.
class _DocFalso implements DocumentReference<Map<String, dynamic>> {
  _DocFalso({this.atrasoServidor});
  final Duration? atrasoServidor;
  final fontes = <Source>[];

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) {
    final fonte = options?.source ?? Source.serverAndCache;
    fontes.add(fonte);
    final snap = _SnapFalso(fonte);
    if (fonte == Source.cache) return Future.value(snap);
    final atraso = atrasoServidor;
    if (atraso == null) return Completer<_SnapFalso>().future;
    return Future.delayed(atraso, () => snap);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _SnapFalso implements DocumentSnapshot<Map<String, dynamic>> {
  _SnapFalso(this.fonte);
  final Source fonte;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  tearDown(() => gravacoesNaoConfirmadas.value = 0);

  group('gravarSemEsperarRede', () {
    test('com rede: termina quando o servidor confirma', () async {
      final ok = await gravarSemEsperarRede(Future<void>.value());
      expect(ok, isTrue);
      expect(Repositorios.haGravacoesPendentes, isFalse);
    });

    test('recusa do servidor a tempo chega a quem chamou', () async {
      await expectLater(
        gravarSemEsperarRede(
          Future<void>.error(
            FirebaseException(plugin: 'cloud_firestore', code: 'denied'),
          ),
        ),
        throwsA(isA<FirebaseException>()),
      );
      expect(Repositorios.haGravacoesPendentes, isFalse);
    });

    test('sem rede: segue sem esperar e conta como pendente', () async {
      final servidor = Completer<void>();
      final ok = await gravarSemEsperarRede(
        servidor.future,
        limite: const Duration(milliseconds: 20),
      );
      expect(ok, isFalse);
      expect(Repositorios.gravacoesPendentes.value, 1);

      // A rede voltou e o servidor confirmou: sai da contagem.
      servidor.complete();
      await Future<void>.delayed(Duration.zero);
      expect(Repositorios.haGravacoesPendentes, isFalse);
    });

    test('recusa depois do envio também sai da contagem', () async {
      final servidor = Completer<void>();
      await gravarSemEsperarRede(
        servidor.future,
        limite: const Duration(milliseconds: 20),
      );
      servidor.completeError(
        FirebaseException(plugin: 'cloud_firestore', code: 'denied'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(Repositorios.haGravacoesPendentes, isFalse);
    });
  });

  group('lerDocumento', () {
    test('com rede: usa a resposta do servidor', () async {
      final ref = _DocFalso(atrasoServidor: Duration.zero);
      final snap = await lerDocumento(ref) as _SnapFalso;
      expect(snap.fonte, Source.serverAndCache);
      expect(ref.fontes, [Source.serverAndCache]);
    });

    test('sem resposta do servidor: lê do cache', () async {
      final ref = _DocFalso();
      final snap =
          await lerDocumento(ref, limite: const Duration(milliseconds: 20))
              as _SnapFalso;
      expect(snap.fonte, Source.cache);
      expect(ref.fontes, [Source.serverAndCache, Source.cache]);
    });
  });
}
