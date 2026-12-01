import '../data/models.dart';
import '../utils/formatters.dart';
import 'antropometria_oms.dart';
import 'classificacao.dart';
import 'zscore_avaliacao.dart';

/// Validação OMS de uma avaliação já registrada, para gerar o relatório
/// fora do Registro de Medidas (ex.: Curva de Crescimento).
///
/// Nula sem data de nascimento, porque não há como calcular a idade.
ValidacaoAntropometrica? validacaoDaAvaliacao(
  TabelasOms tabelas,
  Crianca crianca,
  Avaliacao avaliacao,
) {
  final nascimento = crianca.nascimento;
  if (nascimento == null) return null;
  return tabelas.validar(
    sexo: crianca.sexo == Sexo.feminino ? SexoOms.feminino : SexoOms.masculino,
    nascimento: nascimento,
    medicao: avaliacao.data,
    hoje: avaliacao.data,
    pesoKg: avaliacao.pesoKg,
    alturaCm: avaliacao.alturaCm,
    posicao: posicaoDaAvaliacao(
      avaliacao,
      idadeDias: idadeEmDias(nascimento, avaliacao.data),
    ),
    edema: avaliacao.edema ?? false,
  );
}

/// Um indicador do relatório. [zScore] e [classificacao] são nulos quando
/// o z-score não pôde ser calculado.
class IndicadorRelatorio {
  const IndicadorRelatorio({
    required this.rotulo,
    this.zScore,
    this.classificacao,
  });

  final String rotulo;
  final double? zScore;
  final ClassificacaoIndicador? classificacao;
}

/// Conteúdo do relatório de uma avaliação, usado pelo texto ([texto]) e
/// pelo PDF (`relatorio_pdf.dart`).
class RelatorioAvaliacao {
  const RelatorioAvaliacao({
    required this.criancaNome,
    required this.sexo,
    required this.nascimento,
    required this.dataAvaliacao,
    required this.indicadores,
    required this.alertas,
    this.pesoKg,
    this.alturaCm,
    this.classificacaoGeral,
    this.edema = false,
  });

  /// Classificação geral com edema bilateral, igual ao Resultado (tela 07).
  static const diagnosticoEdema = 'Desnutrição aguda grave (edema bilateral)';

  final String criancaNome;
  final Sexo sexo;
  final DateTime nascimento;
  final DateTime dataAvaliacao;
  final double? pesoKg;
  final double? alturaCm;

  /// Pior indicador entre os disponíveis; nula sem nenhum z-score.
  final ClassificacaoIndicador? classificacaoGeral;

  /// Edema bilateral observado. Pela OMS ele invalida os indicadores de peso
  /// e, sozinho, já classifica a criança como desnutrição aguda grave; sem
  /// isto o relatório mostrava só o que sobrava (ex.: "Estatura adequada").
  final bool edema;
  final List<IndicadorRelatorio> indicadores;
  final List<String> alertas;

  String get sexoTexto => sexo == Sexo.feminino ? 'Feminino' : 'Masculino';

  String get idadeTexto => formatarIdade(nascimento, hoje: dataAvaliacao);

  /// Nome sugerido para o arquivo PDF.
  String get nomeArquivo {
    final nome = criancaNome
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9À-ÿ]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final d = dataAvaliacao;
    final data =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return 'Relatorio-NutriMirim-$nome-$data';
  }

  static const avisos = [
    'Confira os dados antes de compartilhar.',
    'A interpretação deve ser feita por um profissional de saúde.',
  ];

  /// Versão em texto simples do relatório.
  String get texto {
    final linhas = <String>[
      'Relatório resumido de avaliação — NutriMirim',
      '',
      'Criança: $criancaNome',
      'Sexo: $sexoTexto',
      'Data de nascimento: ${formatarData(nascimento)}',
      'Data da avaliação: ${formatarData(dataAvaliacao)}',
      if (pesoKg != null) 'Peso: ${formatarPeso(pesoKg!)}',
      if (alturaCm != null) 'Comprimento/altura: ${formatarAltura(alturaCm!)}',
      '',
      edema
          ? 'Classificação geral: $diagnosticoEdema.'
          : classificacaoGeral == null
          ? 'Classificação geral: indisponível (nenhum z-score calculado).'
          : 'Classificação geral (indicadores disponíveis): '
                '${classificacaoGeral!.diagnostico}.',
      '',
      'Indicadores:',
      for (final i in indicadores)
        i.zScore == null
            ? '- ${i.rotulo}: z-score indisponível.'
            : '- ${i.rotulo}: z = ${formatarDecimal(i.zScore!, casas: 2)}; '
                  '${i.classificacao!.diagnostico}.',
      for (final a in alertas) ...['', 'Atenção: $a'],
      '',
      ...avisos,
    ];
    return linhas.join('\n');
  }
}

/// Monta o relatório a partir da validação OMS da avaliação.
RelatorioAvaliacao montarRelatorioAvaliacao({
  required Crianca crianca,
  required DateTime nascimento,
  required DateTime dataAvaliacao,
  required ValidacaoAntropometrica validacao,
  double? pesoKg,
  double? alturaCm,
  bool edema = false,
}) {
  final zScores = <IndicadorAntropometrico, double>{};
  final indicadores = <IndicadorRelatorio>[];
  for (final indicador in IndicadorOms.values) {
    ResultadoIndicadorOms? resultado;
    for (final item in validacao.indicadores) {
      if (item.indicador == indicador) {
        resultado = item;
        break;
      }
    }
    final zScore = resultado?.zScore;
    if (zScore == null || !zScore.isFinite) {
      indicadores.add(IndicadorRelatorio(rotulo: indicador.rotulo));
      continue;
    }
    final tipo = _indicadorParaClassificacao(indicador);
    zScores[tipo] = zScore;
    indicadores.add(
      IndicadorRelatorio(
        rotulo: indicador.rotulo,
        zScore: zScore,
        classificacao: classificarIndicador(tipo, zScore),
      ),
    );
  }

  return RelatorioAvaliacao(
    criancaNome: crianca.nome,
    sexo: crianca.sexo,
    nascimento: nascimento,
    dataAvaliacao: dataAvaliacao,
    pesoKg: pesoKg,
    alturaCm: alturaCm,
    classificacaoGeral: zScores.isEmpty
        ? null
        : classificarAvaliacao(zScores).pior,
    edema: edema,
    indicadores: indicadores,
    alertas: [
      if (validacao.precisaConferencia)
        'um ou mais indicadores exigem conferência das medidas.',
      ...validacao.erros,
    ],
  );
}

/// Versão em texto do relatório (mesmo conteúdo do PDF).
String gerarRelatorioAvaliacao({
  required Crianca crianca,
  required DateTime nascimento,
  required DateTime dataAvaliacao,
  required ValidacaoAntropometrica validacao,
  double? pesoKg,
  double? alturaCm,
  bool edema = false,
}) => montarRelatorioAvaliacao(
  crianca: crianca,
  nascimento: nascimento,
  dataAvaliacao: dataAvaliacao,
  validacao: validacao,
  pesoKg: pesoKg,
  alturaCm: alturaCm,
  edema: edema,
).texto;

IndicadorAntropometrico _indicadorParaClassificacao(IndicadorOms indicador) =>
    switch (indicador) {
      IndicadorOms.pesoIdade => IndicadorAntropometrico.pesoIdade,
      IndicadorOms.alturaIdade => IndicadorAntropometrico.estaturaIdade,
      IndicadorOms.pesoAltura => IndicadorAntropometrico.pesoEstatura,
      IndicadorOms.imcIdade => IndicadorAntropometrico.imcIdade,
    };
