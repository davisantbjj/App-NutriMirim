import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:appnutrimirim/data/models.dart';
import 'package:appnutrimirim/services/relatorio_avaliacao.dart';
import 'package:appnutrimirim/services/relatorio_pdf.dart';
import 'antropometria_oms_test.dart' show lerTabelas;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final crianca = Crianca(
    id: 'c1',
    nome: 'Criança Ficção',
    sexo: Sexo.masculino,
    bairro: 'Centro',
    cadastradoEm: DateTime(2026, 6, 15),
    nascimento: DateTime(2026, 6, 15),
  );

  RelatorioAvaliacao relatorio({bool edema = false}) {
    final avaliacao = Avaliacao(
      id: 'a1',
      criancaId: 'c1',
      data: DateTime(2026, 11, 30),
      pesoKg: 7.5,
      alturaCm: 66,
      situacao: Situacao.normal,
      tipoMedida: 'deitado',
      edema: edema,
    );
    final validacao = validacaoDaAvaliacao(lerTabelas(), crianca, avaliacao)!;
    return montarRelatorioAvaliacao(
      crianca: crianca,
      nascimento: crianca.nascimento!,
      dataAvaliacao: avaliacao.data,
      validacao: validacao,
      pesoKg: avaliacao.pesoKg,
      alturaCm: avaliacao.alturaCm,
      edema: edema,
    );
  }

  // Antes, com edema o relatório ignorava a desnutrição aguda grave e a
  // classificação geral saía só pela estatura (ex.: "Estatura adequada").
  test('com edema, a classificação geral é desnutrição aguda grave', () async {
    final r = relatorio(edema: true);
    expect(r.edema, isTrue);
    expect(
      r.texto,
      contains('Classificação geral: ${RelatorioAvaliacao.diagnosticoEdema}.'),
    );
    final bytes = await gerarPdfRelatorio(
      r,
      geradoEm: DateTime(2026, 12, 1, 9, 30),
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('sem edema, a classificação geral continua pelo pior indicador', () {
    final r = relatorio();
    expect(r.edema, isFalse);
    expect(r.texto, isNot(contains(RelatorioAvaliacao.diagnosticoEdema)));
  });

  test('relatório traz medidas, idade, indicadores e classificação', () {
    final r = relatorio();
    expect(r.idadeTexto, isNotEmpty);
    expect(r.indicadores, hasLength(4));
    expect(r.indicadores.every((i) => i.zScore != null), isTrue);
    expect(r.classificacaoGeral, isNotNull);
    expect(r.texto, contains('Peso: 7,5 kg'));
    expect(r.texto, contains('Comprimento/altura: 66 cm'));
    expect(r.nomeArquivo, 'Relatorio-NutriMirim-Criança-Ficção-2026-11-30');
  });

  test('gera um PDF válido com a fonte e o logo do app', () async {
    final bytes = await gerarPdfRelatorio(
      relatorio(),
      geradoEm: DateTime(2026, 12, 1, 9, 30),
    );
    expect(bytes.length, greaterThan(1000));
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
  });
}
