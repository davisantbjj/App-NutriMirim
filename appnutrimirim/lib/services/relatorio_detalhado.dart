import '../data/models.dart';
import '../repositories/sessao_profissional.dart';
import '../utils/formatters.dart';
import 'antropometria_oms.dart';
import 'resultado_nutricional.dart';

/// Snapshot textual que acompanha as medidas no mesmo salvamento/auditoria.
String gerarRelatorioDetalhado({
  required Crianca crianca,
  required DateTime nascimento,
  required DateTime dataAvaliacao,
  required double pesoKg,
  required double alturaCm,
  required PosicaoMedicao posicao,
  required bool edema,
  required ValidacaoAntropometrica validacao,
  SessaoProfissional? profissional,
}) {
  final resultado = montarResultadoNutricional(
    criancaId: crianca.id,
    validacao: validacao,
    dataAvaliacao: dataAvaliacao,
    nascimento: nascimento,
    edema: edema,
  );
  final faixas = {
    for (final i in resultado?.classificacao.indicadores ?? [])
      i.indicador.chave: i.diagnostico,
  };
  final linhas = <String>[
    'Relatório detalhado de avaliação - NutriMirim',
    'Criança: ${crianca.nome}',
    'Nascimento: ${formatarData(nascimento)}',
    'Idade na medição: ${formatarIdade(nascimento, hoje: dataAvaliacao)}',
    'Sexo: ${crianca.sexo == Sexo.feminino ? 'Feminino' : 'Masculino'}',
    'UBS: ${crianca.ubs}',
    if (crianca.responsavel != null)
      'Responsável: ${crianca.responsavel!.nome}',
    'Data da avaliação: ${formatarData(dataAvaliacao)}',
    'Peso: ${formatarMedidaParaEdicao(pesoKg)} kg',
    'Altura/comprimento: ${formatarMedidaParaEdicao(alturaCm)} cm',
    'Posição: ${posicao == PosicaoMedicao.deitado ? 'Deitado (comprimento)' : 'Em pé (altura)'}',
    'Edema bilateral: ${edema ? 'Presente' : 'Ausente'}',
    if (validacao.medidaAjustadaCm != null)
      'Medida usada no cálculo: ${formatarAltura(validacao.medidaAjustadaCm!)}',
    '',
    'Indicadores - OMS 2006:',
  ];
  for (final tipo in IndicadorOms.values) {
    final itens = validacao.indicadores.where((i) => i.indicador == tipo);
    final item = itens.isEmpty ? null : itens.first;
    final z = item?.zScore;
    final valor = z == null || !z.isFinite
        ? 'indisponível'
        : formatarDecimal(z, casas: 2);
    final faixa = resultado == null
        ? 'Não classificado: conferir medidas e dados.'
        : faixas[indicadorAntropometrico(tipo).chave] ??
              item?.motivo ??
              'Indisponível';
    linhas.add('- ${tipo.rotulo}: z = $valor; $faixa');
  }
  linhas.addAll([
    '',
    'Síntese: ${resultado == null
        ? 'Indisponível: confira os dados.'
        : edema
        ? 'Edema bilateral: desnutrição aguda grave.'
        : resultado.classificacao.pior.diagnostico}',
    ...validacao.erros,
    if (validacao.precisaConferencia)
      'Medidas fora dos limites de plausibilidade: conferir.',
    if (resultado?.alerta case final alerta?)
      '${alerta.titulo}: ${alerta.mensagem}',
    if (resultado != null) ...[
      '',
      'Condutas:',
      ...resultado.condutas.map((c) => '- $c'),
      'Retorno sugerido: ${resultado.retorno == null ? 'A definir pelo profissional' : formatarData(resultado.retorno!)}',
    ],
    '',
    'Responsável pelo registro/correção: ${profissional?.nome ?? 'Não informado'}',
    if (profissional != null) 'Papel: ${profissional.nomePapel}',
    'A interpretação e a conduta final cabem ao profissional de saúde.',
  ]);
  return linhas.join('\n');
}
