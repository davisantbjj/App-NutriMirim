import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appnutrimirim/data/models.dart';
import 'package:appnutrimirim/repositories/repositorios.dart';
import 'package:appnutrimirim/screens/crianca/dados_crianca_screen.dart';
import 'package:appnutrimirim/services/antropometria_oms.dart';
import 'package:appnutrimirim/services/zscore_avaliacao.dart';
import 'package:appnutrimirim/theme/app_theme.dart';
import 'package:appnutrimirim/utils/formatters.dart';
import 'package:appnutrimirim/widgets/common.dart';

import 'antropometria_oms_test.dart' show lerTabelas;
import 'fontes.dart';

final _crianca = Crianca(
  id: 'ficha-teste',
  nome: 'Criança Fictícia',
  sexo: Sexo.feminino,
  bairro: 'Bairro de Teste',
  cadastradoEm: DateTime(2026, 11, 1),
  nascimento: DateTime(2026, 6, 19),
);

final _avaliacao = Avaliacao(
  id: 'avaliacao-teste',
  criancaId: _crianca.id,
  data: DateTime(2026, 11, 28),
  pesoKg: 6.79,
  alturaCm: 63.3,
  tipoMedida: 'deitado',
  edema: false,
  situacao: Situacao.normal,
  indicadores: const {'pi': Indicador('P/I', -1.23, Situacao.normal)},
);

Future<void> _abrir(
  WidgetTester t, {
  required Future<TabelasOms> Function() carregarTabelas,
  double escala = 1,
}) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(escala)),
        child: child!,
      ),
      initialRoute: '/ficha',
      onGenerateRoute: (_) => MaterialPageRoute(
        settings: RouteSettings(name: '/ficha', arguments: _crianca.id),
        builder: (_) => DadosCriancaScreen(carregarTabelas: carregarTabelas),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  late TabelasOms tabelas;
  late BancoMemoria banco;
  setUpAll(() async {
    await carregarFontes();
    tabelas = lerTabelas();
  });
  setUp(() {
    banco = Repositorios.usarMemoria(
      comMock: false,
      agora: () => DateTime(2026, 12, 20),
    );
    banco.criancas[_crianca.id] = _crianca;
    banco.avaliacoes[_avaliacao.id] = _avaliacao;
  });
  tearDown(Repositorios.reiniciar);

  testWidgets('exibe idade na avaliação e indicador salvo mesmo sem tabelas', (
    t,
  ) async {
    await _abrir(t, carregarTabelas: () async => throw Exception('Sem assets'));
    expect(find.text('5 meses'), findsOneWidget);
    expect(find.text('-1,23'), findsOneWidget);
    expect(find.text('P10,9'), findsOneWidget);
    expect(find.textContaining('Peso/Idade (OMS 2006)'), findsOneWidget);
    expect(find.textContaining('Classificação geral'), findsOneWidget);
    expect(find.textContaining('Não foi possível'), findsNothing);
  });

  testWidgets(
    'calcula pelas tabelas OMS quando a avaliação não tem indicador',
    (t) async {
      final antiga = _avaliacao.copyWith(indicadores: {});
      banco.avaliacoes[antiga.id] = antiga;
      await _abrir(t, carregarTabelas: () async => tabelas);
      final z = zScoreDaAvaliacao(
        tabelas,
        _crianca,
        antiga,
        IndicadorOms.pesoIdade,
      )!;
      expect(find.text(formatarDecimal(z, casas: 2)), findsOneWidget);
      expect(find.text(formatarPercentil(z)), findsOneWidget);
      expect(find.text('5 meses'), findsOneWidget);
    },
  );

  testWidgets('atualiza idade, z-score e percentil com nova avaliação', (
    t,
  ) async {
    await _abrir(t, carregarTabelas: () async => tabelas);
    await Repositorios.avaliacoes.registrar(
      _avaliacao.copyWith(
        id: 'avaliacao-mais-antiga',
        data: DateTime(2026, 10, 18),
        indicadores: {'pi': const Indicador('P/I', 1, Situacao.normal)},
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('5 meses'), findsOneWidget);
    expect(find.text('-1,23'), findsOneWidget);

    final recente = await Repositorios.avaliacoes.registrar(
      _avaliacao.copyWith(
        id: 'avaliacao-recente',
        data: DateTime(2026, 12, 19),
        indicadores: {'pi': const Indicador('P/I', 0, Situacao.normal)},
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('0,00'), findsOneWidget);
    expect(find.text('P50,0'), findsOneWidget);
    expect(find.text('19/12/2026'), findsWidgets);
    expect(find.text('6 meses'), findsOneWidget);
    expect(find.text('-1,23'), findsNothing);

    await Repositorios.avaliacoes.excluir(
      recente.id,
      motivo: 'Teste de exclusão',
    );
    await t.pumpAndSettle();
    expect(find.text('-1,23'), findsOneWidget);
    expect(find.text('28/11/2026'), findsWidgets);
  });

  testWidgets('edema impede mostrar indicador de peso mesmo se gravado', (
    t,
  ) async {
    banco.avaliacoes[_avaliacao.id] = _avaliacao.copyWith(
      edema: true,
      situacao: Situacao.abaixo,
    );
    await _abrir(t, carregarTabelas: () async => tabelas);
    final card = t.widget<LastEvaluationCard>(find.byType(LastEvaluationCard));
    expect(card.idade, '5 meses');
    expect(card.zScore, '—');
    expect(card.percentil, '—');
    expect(card.situacao, Situacao.abaixo);
    expect(find.textContaining('indisponíveis com edema'), findsOneWidget);
  });

  testWidgets('sem nascimento nem indicador explica a indisponibilidade', (
    t,
  ) async {
    banco.criancas[_crianca.id] = _crianca.copyWith(limparNascimento: true);
    banco.avaliacoes[_avaliacao.id] = _avaliacao.copyWith(indicadores: {});
    await _abrir(t, carregarTabelas: () async => tabelas);
    final card = t.widget<LastEvaluationCard>(find.byType(LastEvaluationCard));
    expect(card.idade, '—');
    expect(card.zScore, '—');
    expect(card.percentil, '—');
    expect(
      find.textContaining('Data de nascimento não informada'),
      findsOneWidget,
    );
  });

  testWidgets('falha nas tabelas preserva data, idade e peso e explica erro', (
    t,
  ) async {
    banco.avaliacoes[_avaliacao.id] = _avaliacao.copyWith(indicadores: {});
    await _abrir(t, carregarTabelas: () async => throw Exception('Sem assets'));
    final card = t.widget<LastEvaluationCard>(find.byType(LastEvaluationCard));
    expect(card.data, '28/11/2026');
    expect(card.idade, '5 meses');
    expect(card.peso, '6,8 kg');
    expect(card.zScore, '—');
    expect(card.percentil, '—');
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('sem avaliações não mostra indicadores de outra criança', (
    t,
  ) async {
    banco.avaliacoes.clear();
    await _abrir(t, carregarTabelas: () async => tabelas);
    expect(find.byType(LastEvaluationCard), findsNothing);
    expect(find.text('Sem avaliações registradas'), findsWidgets);
  });

  testWidgets('indicadores cabem em 360 dp com fonte 2x', (t) async {
    await _abrir(t, carregarTabelas: () async => tabelas, escala: 2);
    await t.ensureVisible(find.textContaining('Peso/Idade (OMS 2006)'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
