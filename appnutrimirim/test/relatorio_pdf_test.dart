import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:appnutrimirim/data/models.dart';
import 'package:appnutrimirim/repositories/firestore/conversoes.dart';
import 'package:appnutrimirim/repositories/sessao_profissional.dart';
import 'package:appnutrimirim/services/antropometria_oms.dart';
import 'package:appnutrimirim/services/relatorio_detalhado.dart';
import 'package:appnutrimirim/services/relatorio_pdf.dart';

void main() {
  final nascimento = DateTime(2026, 6, 19);
  final data = DateTime(2026, 11, 25);
  final crianca = Crianca(
    id: 'teste',
    nome: 'Criança de Teste - João Gonçalves',
    sexo: Sexo.masculino,
    bairro: 'Centro',
    cadastradoEm: data,
    nascimento: nascimento,
    ubs: 'UBS Centro',
  );
  const profissional = SessaoProfissional(
    uid: 'teste',
    nome: 'Profissional de Teste',
    papel: PapelProfissional.acs,
    ubsIds: ['ubs-centro'],
    ubsAtualId: 'ubs-centro',
  );
  ValidacaoAntropometrica validacao({
    bool edema = false,
    bool invalida = false,
  }) => ValidacaoAntropometrica(
    indicadores: [
      ResultadoIndicadorOms(
        IndicadorOms.pesoIdade,
        edema
            ? null
            : invalida
            ? -8
            : -0.24,
        edema ? 'Indisponível por edema bilateral.' : null,
      ),
      const ResultadoIndicadorOms(IndicadorOms.alturaIdade, -0.51),
      ResultadoIndicadorOms(
        IndicadorOms.pesoAltura,
        edema ? null : 0.17,
        edema ? 'Indisponível por edema bilateral.' : null,
      ),
      ResultadoIndicadorOms(
        IndicadorOms.imcIdade,
        edema ? null : 0.05,
        edema ? 'Indisponível por edema bilateral.' : null,
      ),
    ],
    erros: [],
    idadeDias: 159,
    medidaAjustadaCm: 63.3,
  );
  String texto({bool edema = false, bool invalida = false}) =>
      gerarRelatorioDetalhado(
        crianca: crianca,
        nascimento: nascimento,
        dataAvaliacao: data,
        pesoKg: 6.79,
        alturaCm: 63.3,
        posicao: PosicaoMedicao.deitado,
        edema: edema,
        validacao: validacao(edema: edema, invalida: invalida),
        profissional: profissional,
      );
  test(
    'texto inclui medidas, profissional, indicadores, condutas e retorno',
    () {
      final t = texto();
      for (final trecho in [
        '6,79',
        '63,3',
        '25/11/2026',
        'João',
        'Profissional de Teste',
        'Condutas:',
        'Retorno sugerido:',
        'z = -0,24',
      ]) {
        expect(t, contains(trecho));
      }
    },
  );
  test('edema preserva gravidade e indicadores indisponíveis no relatório', () {
    final t = texto(edema: true);
    expect(t, contains('desnutrição aguda grave'));
    expect(t, contains('Indisponível por edema bilateral'));
    expect(t, contains('30/11/2026'));
  });
  test('medidas a conferir não recebem classificação nem condutas', () {
    final t = texto(invalida: true);
    expect(t, contains('Não classificado'));
    expect(t, isNot(contains('Condutas:')));
    expect(t, isNot(contains('Eutrofia')));
  });
  test(
    'texto faz ida e volta Firestore e avaliações antigas continuam legíveis',
    () {
      final a = Avaliacao(
        criancaId: 'teste',
        data: data,
        pesoKg: 6.79,
        alturaCm: 63.3,
        situacao: Situacao.normal,
        relatorioTexto: texto(),
      );
      final m = avaliacaoParaMap(
        a,
        ubsId: 'ubs-centro',
        profissionalId: 'teste',
        profissionalNome: 'Teste',
      );
      expect(avaliacaoDeMap('a1', m).relatorioTexto, texto());
      m.remove('relatorioTexto');
      expect(avaliacaoDeMap('antiga', m).relatorioTexto, isNull);
    },
  );
  for (final caso in ['normal', 'edema', 'conferencia', 'nome-longo']) {
    test('PDF válido e paginado: $caso', () async {
      final bytes = await gerarRelatorioPdf(
        crianca: caso == 'nome-longo'
            ? crianca.copyWith(
                nome: List.filled(12, 'João Gonçalves').join(' '),
              )
            : crianca,
        nascimento: nascimento,
        dataAvaliacao: data,
        pesoKg: 6.79,
        alturaCm: 63.3,
        posicao: PosicaoMedicao.deitado,
        edema: caso == 'edema',
        validacao: validacao(
          edema: caso == 'edema',
          invalida: caso == 'conferencia',
        ),
        profissional: profissional,
        emitidoEm: DateTime(2026, 11, 28, 12),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(2000));
      final pasta = Platform.environment['NUTRIMIRIM_PDF_QA'];
      if (pasta != null) {
        Directory(pasta).createSync(recursive: true);
        File('$pasta/$caso.pdf').writeAsBytesSync(bytes);
      }
    });
  }
}
