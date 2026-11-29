import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models.dart';
import '../repositories/sessao_profissional.dart';
import '../utils/formatters.dart';
import 'antropometria_oms.dart';
import 'resultado_nutricional.dart';

/// Documento da prévia atual. Gerar o arquivo não persiste a avaliação.
Future<Uint8List> gerarRelatorioPdf({
  required Crianca crianca,
  required DateTime nascimento,
  required DateTime dataAvaliacao,
  required double pesoKg,
  required double alturaCm,
  required PosicaoMedicao posicao,
  required bool edema,
  required ValidacaoAntropometrica validacao,
  SessaoProfissional? profissional,
  DateTime? emitidoEm,
}) async {
  final resultado = montarResultadoNutricional(
    criancaId: crianca.id,
    validacao: validacao,
    dataAvaliacao: dataAvaliacao,
    nascimento: nascimento,
    edema: edema,
  );
  final azul = PdfColor.fromHex('#123952');
  final cinza = PdfColor.fromHex('#526574');
  final fundo = PdfColor.fromHex('#EFF5F8');
  final documento = pw.Document(
    title: 'Relatório de avaliação - NutriMirim',
    author: 'NutriMirim',
    creator: 'NutriMirim',
  );
  pw.Widget titulo(String texto) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 12, bottom: 3),
    child: pw.Text(
      texto,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: azul,
      ),
    ),
  );
  pw.Widget linha(String rotulo, String valor) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Text('$rotulo: $valor'),
  );
  final classificacoes = {
    for (final i in resultado?.classificacao.indicadores ?? [])
      i.indicador.chave: i.diagnostico,
  };
  final indicadores = <List<String>>[];
  for (final tipo in IndicadorOms.values) {
    final itens = validacao.indicadores.where((i) => i.indicador == tipo);
    final item = itens.isEmpty ? null : itens.first;
    final z = item?.zScore;
    indicadores.add([
      tipo.rotulo,
      z == null || !z.isFinite ? 'Indisponível' : formatarDecimal(z, casas: 2),
      resultado == null
          ? 'Não classificado: conferir medidas e dados.'
          : classificacoes[indicadorAntropometrico(tipo).chave] ??
                item?.motivo ??
                'Indisponível para esta avaliação.',
    ]);
  }
  documento.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme:
          pw.ThemeData.withFont(
            base: pw.Font.helvetica(),
            bold: pw.Font.helveticaBold(),
          ).copyWith(
            defaultTextStyle: pw.TextStyle(
              font: pw.Font.helvetica(),
              fontSize: 10.5,
            ),
          ),
      build: (context) => [
        pw.Text(
          'NutriMirim',
          style: pw.TextStyle(
            fontSize: 25,
            color: azul,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Relatório detalhado de avaliação nutricional',
          style: pw.TextStyle(fontSize: 15, color: cinza),
        ),
        pw.SizedBox(height: 14),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          color: fundo,
          child: pw.Text(
            'PRÉVIA DO FORMULÁRIO\nConfira os dados e salve a avaliação no app. Este arquivo não comprova o salvamento.',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ),
        titulo('Identificação da criança'),
        linha('Nome', crianca.nome),
        linha('Nascimento', formatarData(nascimento)),
        linha(
          'Idade na medição',
          formatarIdade(nascimento, hoje: dataAvaliacao),
        ),
        linha('Sexo', crianca.sexo == Sexo.feminino ? 'Feminino' : 'Masculino'),
        linha('UBS', crianca.ubs.isEmpty ? 'Não informada' : crianca.ubs),
        if (crianca.responsavel != null)
          linha('Responsável', crianca.responsavel!.nome),
        titulo('Medição'),
        linha('Data da avaliação', formatarData(dataAvaliacao)),
        linha('Peso registrado', '${formatarMedidaParaEdicao(pesoKg)} kg'),
        linha(
          'Altura / comprimento registrado',
          '${formatarMedidaParaEdicao(alturaCm)} cm',
        ),
        linha(
          'Posição',
          posicao == PosicaoMedicao.deitado
              ? 'Deitado (comprimento)'
              : 'Em pé (altura)',
        ),
        linha('Edema bilateral nos pés', edema ? 'Presente' : 'Ausente'),
        if (validacao.medidaAjustadaCm != null &&
            (validacao.medidaAjustadaCm! - alturaCm).abs() > 0.001)
          linha(
            'Medida ajustada usada no cálculo OMS',
            formatarAltura(validacao.medidaAjustadaCm!),
          ),
        titulo('Indicadores antropométricos - referência OMS 2006'),
        pw.TableHelper.fromTextArray(
          headers: ['Indicador', 'Z-score', 'Classificação / observação'],
          data: indicadores,
          headerDecoration: pw.BoxDecoration(color: azul),
          headerStyle: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 10,
          ),
          cellStyle: const pw.TextStyle(fontSize: 10),
          cellPadding: const pw.EdgeInsets.all(8),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(3),
          },
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
        ),
        titulo('Síntese da avaliação'),
        pw.Text(
          resultado == null
              ? 'Classificação indisponível: confira os dados antes de interpretar os indicadores.'
              : edema
              ? 'Edema bilateral: desnutrição aguda grave.'
              : resultado.classificacao.pior.diagnostico,
        ),
        for (final erro in validacao.erros) linha('Conferir', erro),
        if (validacao.precisaConferencia)
          pw.Text(
            'Há medidas fora dos limites de plausibilidade. Elas não foram classificadas.',
          ),
        if (resultado?.alerta case final alerta?) ...[
          titulo(alerta.titulo),
          pw.Text(alerta.mensagem),
        ],
        if (resultado != null) ...[
          titulo('Condutas e acompanhamento'),
          for (final conduta in resultado.condutas)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text('- $conduta'),
            ),
          linha(
            'Retorno sugerido',
            resultado.retorno == null
                ? 'A definir pelo profissional'
                : formatarData(resultado.retorno!),
          ),
        ],
        pw.NewPage(freeSpace: 120),
        pw.Container(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              titulo('Emissão'),
              linha('Gerado em', formatarDataHora(emitidoEm ?? DateTime.now())),
              linha(
                'Profissional que gerou o relatório',
                profissional?.nome ?? 'Não informado',
              ),
              if (profissional != null) linha('Papel', profissional.nomePapel),
              pw.SizedBox(height: 10),
              pw.Text(
                'Classificação e orientações reproduzem o resultado do NutriMirim. '
                'A interpretação e a conduta final cabem ao profissional de saúde.',
                style: pw.TextStyle(fontSize: 9, color: cinza),
              ),
            ],
          ),
        ),
      ],
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'NutriMirim | Prévia da avaliação',
              style: pw.TextStyle(fontSize: 9, color: cinza),
            ),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: pw.TextStyle(fontSize: 9, color: cinza),
            ),
          ],
        ),
      ),
    ),
  );
  return documento.save();
}
