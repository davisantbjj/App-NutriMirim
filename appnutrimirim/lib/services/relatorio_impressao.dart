import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'relatorio_avaliacao.dart';
import 'relatorio_pdf.dart';

/// Abre a tela de impressão do sistema com o PDF do [relatorio]. Nela dá
/// para salvar em PDF, imprimir ou compartilhar (Android, iOS e navegador).
///
/// Falhas viram mensagem na tela, nunca exceção. [abrirRelatorio] substitui
/// a impressão nos testes.
Future<void> abrirRelatorioPdf(
  BuildContext context,
  RelatorioAvaliacao relatorio, {
  Future<void> Function(RelatorioAvaliacao relatorio)? abrirRelatorio,
}) async {
  final mensagens = ScaffoldMessenger.of(context);
  try {
    if (abrirRelatorio != null) {
      await abrirRelatorio(relatorio);
      return;
    }
    await Printing.layoutPdf(
      name: relatorio.nomeArquivo,
      onLayout: (_) => gerarPdfRelatorio(relatorio),
    );
  } catch (_) {
    mensagens.showSnackBar(
      const SnackBar(content: Text('Não foi possível gerar o relatório.')),
    );
  }
}
