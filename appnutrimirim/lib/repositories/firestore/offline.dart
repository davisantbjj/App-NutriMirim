import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Uso offline do Firestore (RF07/RF08: o app é usado onde a internet é
/// instável).
///
/// O Firestore aplica toda gravação no cache do aparelho na hora (as telas
/// já mostram o dado), mas o `Future` da gravação só termina quando o
/// servidor confirma. Sem rede, esperar por ele travaria o "Salvar" até a
/// internet voltar. E uma leitura comum (`get()`) offline tenta o servidor
/// por cerca de 10 s antes de usar o cache.

/// Gravações já aplicadas no aparelho que o servidor ainda não confirmou.
/// Sobe quando [gravarSemEsperarRede] deixa uma gravação na fila e desce
/// quando o servidor confirma (ou recusa). As telas usam para avisar
/// "salvo no aparelho".
final ValueNotifier<int> gravacoesNaoConfirmadas = ValueNotifier<int>(0);

/// Tempo esperando a confirmação do servidor antes de seguir com a
/// gravação na fila. Com rede, a confirmação (ou a recusa das regras)
/// costuma chegar bem antes disso.
const limiteConfirmacao = Duration(seconds: 2);

/// Tempo esperando o servidor numa leitura antes de usar o cache.
const limiteLeitura = Duration(seconds: 3);

/// Espera a [gravacao] por até [limite]. Se o servidor confirmar (ou
/// recusar) a tempo, termina igual a ela: erro das regras chega a quem
/// chamou. Se não, a gravação segue na fila do Firestore, que envia
/// sozinho quando a rede voltar, e este `Future` termina sem erro.
///
/// Devolve `true` quando o servidor confirmou e `false` quando ficou na
/// fila.
Future<bool> gravarSemEsperarRede(
  Future<void> gravacao, {
  Duration limite = limiteConfirmacao,
}) async {
  try {
    await gravacao.timeout(limite);
    return true;
  } on TimeoutException {
    gravacoesNaoConfirmadas.value++;
    unawaited(
      gravacao.then(
        (_) => gravacoesNaoConfirmadas.value--,
        onError: (Object e) {
          gravacoesNaoConfirmadas.value--;
          // Recusada depois, já com o app adiante: o Firestore desfaz a
          // gravação no cache. Fica no log para investigar.
          debugPrint('Gravação recusada pelo servidor depois do envio: $e');
        },
      ),
    );
    return false;
  }
}

/// Lê o documento no servidor por até [limite]; sem resposta, lê do cache.
Future<DocumentSnapshot<T>> lerDocumento<T>(
  DocumentReference<T> ref, {
  Duration limite = limiteLeitura,
}) async {
  try {
    return await ref.get().timeout(limite);
  } on TimeoutException {
    return ref.get(const GetOptions(source: Source.cache));
  }
}

/// Faz a consulta no servidor por até [limite]; sem resposta, no cache.
Future<QuerySnapshot<T>> lerConsulta<T>(
  Query<T> consulta, {
  Duration limite = limiteLeitura,
}) async {
  try {
    return await consulta.get().timeout(limite);
  } on TimeoutException {
    return consulta.get(const GetOptions(source: Source.cache));
  }
}
