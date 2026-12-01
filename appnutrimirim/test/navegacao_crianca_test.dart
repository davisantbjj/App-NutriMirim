import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appnutrimirim/data/mock_data.dart';
import 'package:appnutrimirim/routes.dart';
import 'package:appnutrimirim/screens/crianca/dados_crianca_screen.dart';
import 'package:appnutrimirim/services/antropometria_oms.dart';
import 'package:appnutrimirim/services/zscore_avaliacao.dart';
import 'package:appnutrimirim/theme/app_theme.dart';
import 'package:appnutrimirim/utils/formatters.dart';

import 'antropometria_oms_test.dart' show lerTabelas;

Future<void> _abrirDados(
  WidgetTester tester, {
  Future<TabelasOms> Function()? tabelas,
  String id = 'c9',
}) async {
  tester.view.physicalSize = const Size(1170, 4000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: Routes.dadosCrianca,
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(
          settings: RouteSettings(name: Routes.dadosCrianca, arguments: id),
          builder: (_) => DadosCriancaScreen(carregarTabelas: tabelas),
        ),
      ],
      routes: Routes.table,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final luana = MockData.criancaPorId('c9')!;

  testWidgets('Dados passa o id para Registrar Avaliação', (tester) async {
    await _abrirDados(tester);

    await tester.ensureVisible(find.text('Registrar Avaliação'));
    await tester.tap(find.text('Registrar Avaliação'));
    await tester.pumpAndSettle();

    expect(find.text('Registro de Medidas'), findsOneWidget);
    expect(find.text(luana.nome), findsOneWidget);
  });

  testWidgets('Dados passa o id para Curva de Crescimento', (tester) async {
    await _abrirDados(tester);

    await tester.ensureVisible(find.text('Curva de Crescimento'));
    await tester.tap(find.text('Curva de Crescimento'));
    await tester.pumpAndSettle();

    expect(find.text('Curva de Crescimento'), findsOneWidget);
    expect(find.text(luana.nome), findsOneWidget);
  });

  testWidgets('Dados passa o id para o Histórico', (tester) async {
    await _abrirDados(tester);

    await tester.ensureVisible(find.text('Ver histórico'));
    await tester.tap(find.text('Ver histórico'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text(luana.nome), findsOneWidget);
  });

  testWidgets('Editar dados abre o cadastro preenchido da criança', (
    tester,
  ) async {
    await _abrirDados(tester);

    await tester.ensureVisible(find.text('Editar dados'));
    await tester.tap(find.text('Editar dados'));
    await tester.pumpAndSettle();

    expect(find.text('Cadastro da Criança'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, luana.nome), findsOneWidget);
  });

  testWidgets('Dados mostra idade, z-score e percentil da última avaliação', (
    tester,
  ) async {
    final tabelas = lerTabelas();
    final c = MockData.criancaDestaque;
    await _abrirDados(tester, tabelas: () async => tabelas, id: c.id);
    final a = MockData.ultimaAvaliacaoDe(c.id)!;
    final z = zScoreDaAvaliacao(tabelas, c, a, IndicadorOms.pesoIdade)!;

    // Antes os três apareciam como "—", enquanto a Curva mostrava os valores.
    expect(
      find.text(formatarIdade(c.nascimento!, hoje: a.data)),
      findsOneWidget,
    );
    expect(find.text(formatarDecimal(z, casas: 2)), findsOneWidget);
    expect(find.text(formatarPercentil(z)), findsOneWidget);
    expect(
      find.text('Z-score e percentil de Peso/Idade (OMS 2006).'),
      findsOneWidget,
    );
  });

  testWidgets('sem nascimento, idade e z-score ficam "—"', (tester) async {
    final tabelas = lerTabelas();
    await _abrirDados(tester, tabelas: () async => tabelas);
    expect(luana.nascimento, isNull);
    expect(find.text('—'), findsNWidgets(3));
  });
}
