import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/formatters.dart';
import 'classificacao.dart';
import 'relatorio_avaliacao.dart';

// Cores do app (lib/theme/app_colors.dart), em tons legíveis na impressão.
const _azul = PdfColor.fromInt(0xFF0A6BC1);
const _textoEscuro = PdfColor.fromInt(0xFF051F38);
const _textoSecundario = PdfColor.fromInt(0xFF4A6079);
const _borda = PdfColor.fromInt(0xFFD5DEE8);
const _fundo = PdfColor.fromInt(0xFFF3F7FB);

PdfColor _corTexto(Semaforo s) => switch (s) {
  Semaforo.verde => const PdfColor.fromInt(0xFF066C3E),
  Semaforo.amarelo => const PdfColor.fromInt(0xFF8A5A00),
  Semaforo.vermelho => const PdfColor.fromInt(0xFFC62828),
};

PdfColor _corFundo(Semaforo s) => switch (s) {
  Semaforo.verde => const PdfColor.fromInt(0xFFE3F5EC),
  Semaforo.amarelo => const PdfColor.fromInt(0xFFFFF3D6),
  Semaforo.vermelho => const PdfColor.fromInt(0xFFFDE4E4),
};

/// Gera o PDF (A4) do [relatorio], com a fonte Almarai do app (acentos) e
/// o logo. [geradoEm] aparece no rodapé.
Future<Uint8List> gerarPdfRelatorio(
  RelatorioAvaliacao relatorio, {
  DateTime? geradoEm,
}) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Almarai-Regular.ttf'),
  );
  final negrito = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Almarai-Bold.ttf'),
  );
  final logo = pw.MemoryImage(
    (await rootBundle.load(
      'assets/images/logo_completo.png',
    )).buffer.asUint8List(),
  );
  final data = geradoEm ?? DateTime.now();

  final doc = pw.Document(
    title: 'Relatório NutriMirim - ${relatorio.criancaNome}',
    author: 'NutriMirim',
    theme: pw.ThemeData.withFont(base: regular, bold: negrito),
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 36),
      header: (_) => _cabecalho(logo),
      footer: (ctx) => _rodape(ctx, data),
      build: (_) => [
        pw.Text(
          'Relatório de avaliação nutricional',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: _textoEscuro,
          ),
        ),
        pw.SizedBox(height: 14),
        _secao('Criança'),
        _tabelaDados([
          ('Nome', relatorio.criancaNome),
          ('Sexo', relatorio.sexoTexto),
          ('Data de nascimento', formatarData(relatorio.nascimento)),
        ]),
        pw.SizedBox(height: 14),
        _secao('Avaliação'),
        _tabelaDados([
          ('Data da avaliação', formatarData(relatorio.dataAvaliacao)),
          ('Idade na avaliação', relatorio.idadeTexto),
          if (relatorio.pesoKg != null)
            ('Peso', formatarPeso(relatorio.pesoKg!)),
          if (relatorio.alturaCm != null)
            ('Comprimento/altura', formatarAltura(relatorio.alturaCm!)),
        ]),
        pw.SizedBox(height: 14),
        _secao('Classificação geral'),
        _classificacaoGeral(relatorio),
        pw.SizedBox(height: 14),
        _secao('Indicadores (OMS 2006)'),
        _tabelaIndicadores(relatorio.indicadores),
        if (relatorio.alertas.isNotEmpty) ...[
          pw.SizedBox(height: 14),
          _secao('Atenção'),
          for (final a in relatorio.alertas)
            pw.Bullet(
              text: a,
              style: const pw.TextStyle(fontSize: 10, color: _textoEscuro),
            ),
        ],
        pw.SizedBox(height: 18),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: _fundo,
            border: pw.Border.all(color: _borda),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final a in RelatorioAvaliacao.avisos)
                pw.Text(
                  a,
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: _textoSecundario,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
  return doc.save();
}

pw.Widget _cabecalho(pw.ImageProvider logo) => pw.Container(
  margin: const pw.EdgeInsets.only(bottom: 16),
  padding: const pw.EdgeInsets.only(bottom: 8),
  decoration: const pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(color: _azul, width: 1.5)),
  ),
  child: pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Image(logo, height: 52),
      pw.Text(
        'Monitoramento Nutricional Infantil',
        style: const pw.TextStyle(fontSize: 9, color: _textoSecundario),
      ),
    ],
  ),
);

pw.Widget _rodape(pw.Context ctx, DateTime geradoEm) => pw.Container(
  margin: const pw.EdgeInsets.only(top: 12),
  child: pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(
        'Gerado pelo NutriMirim em ${formatarDataHora(geradoEm)}',
        style: const pw.TextStyle(fontSize: 8, color: _textoSecundario),
      ),
      pw.Text(
        'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: _textoSecundario),
      ),
    ],
  ),
);

pw.Widget _secao(String titulo) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 6),
  child: pw.Text(
    titulo,
    style: pw.TextStyle(
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
      color: _azul,
    ),
  ),
);

pw.Widget _tabelaDados(List<(String, String)> linhas) => pw.Table(
  border: pw.TableBorder.all(color: _borda, width: .7),
  columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
  children: [
    for (final (rotulo, valor) in linhas)
      pw.TableRow(
        children: [
          _celula(rotulo, fundo: _fundo, cor: _textoSecundario),
          _celula(valor, negrito: true),
        ],
      ),
  ],
);

pw.Widget _classificacaoGeral(RelatorioAvaliacao relatorio) {
  final c = relatorio.classificacaoGeral;
  // Edema bilateral: desnutrição aguda grave, como no Resultado.
  if (relatorio.edema) {
    return _caixaClassificacao(
      RelatorioAvaliacao.diagnosticoEdema,
      Semaforo.vermelho,
    );
  }
  if (c == null) {
    return pw.Text(
      'Indisponível: nenhum z-score pôde ser calculado.',
      style: const pw.TextStyle(fontSize: 10, color: _textoSecundario),
    );
  }
  return _caixaClassificacao(c.diagnostico, c.semaforo);
}

pw.Widget _caixaClassificacao(String texto, Semaforo semaforo) => pw.Container(
  width: double.infinity,
  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  decoration: pw.BoxDecoration(
    color: _corFundo(semaforo),
    borderRadius: pw.BorderRadius.circular(6),
  ),
  child: pw.Text(
    texto,
    style: pw.TextStyle(
      fontSize: 13,
      fontWeight: pw.FontWeight.bold,
      color: _corTexto(semaforo),
    ),
  ),
);

pw.Widget _tabelaIndicadores(List<IndicadorRelatorio> indicadores) => pw.Table(
  border: pw.TableBorder.all(color: _borda, width: .7),
  columnWidths: const {
    0: pw.FlexColumnWidth(3),
    1: pw.FlexColumnWidth(1.2),
    2: pw.FlexColumnWidth(3),
  },
  children: [
    pw.TableRow(
      decoration: const pw.BoxDecoration(color: _fundo),
      children: [
        _celula('Indicador', negrito: true),
        _celula('Z-score', negrito: true),
        _celula('Classificação', negrito: true),
      ],
    ),
    for (final i in indicadores)
      pw.TableRow(
        children: [
          _celula(i.rotulo),
          _celula(
            i.zScore == null ? '—' : formatarDecimal(i.zScore!, casas: 2),
          ),
          i.classificacao == null
              ? _celula('Indisponível', cor: _textoSecundario)
              : _celula(
                  i.classificacao!.diagnostico,
                  negrito: true,
                  cor: _corTexto(i.classificacao!.semaforo),
                  fundo: _corFundo(i.classificacao!.semaforo),
                ),
        ],
      ),
  ],
);

pw.Widget _celula(
  String texto, {
  bool negrito = false,
  PdfColor cor = _textoEscuro,
  PdfColor? fundo,
}) => pw.Container(
  color: fundo,
  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
  child: pw.Text(
    texto,
    style: pw.TextStyle(
      fontSize: 10,
      color: cor,
      fontWeight: negrito ? pw.FontWeight.bold : pw.FontWeight.normal,
    ),
  ),
);
