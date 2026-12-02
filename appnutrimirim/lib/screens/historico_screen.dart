import 'package:flutter/material.dart';

import '../data/models.dart';
import '../repositories/repositorios.dart';
import '../routes.dart';
import 'avaliacao/resultado_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import '../widgets/estado_assincrono.dart';
import '../utils/formatters.dart';

/// TELA 09 — Histórico de avaliações (mais recente primeiro).
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  Stream<List<Avaliacao>>? _avaliacoes;
  Stream<List<Crianca>>? _criancas;

  /// Criança da rota; nulo = histórico geral (agrupado por criança).
  String? _criancaId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_avaliacoes != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    final criancaId = arg is String
        ? arg
        : arg is Crianca
        ? arg.id
        : null;
    _criancaId = criancaId;
    _avaliacoes = criancaId == null
        ? Repositorios.avaliacoes.observarTodas()
        : Repositorios.avaliacoes.observarDe(criancaId);
    _criancas = Repositorios.criancas.observarTodas();
  }

  Widget _moldura(Widget corpo) => Scaffold(
    appBar: const BackAppBar(title: 'Histórico'),
    body: corpo,
    bottomNavigationBar: const AppBottomNav(current: NavTab.historico),
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Avaliacao>>(
      stream: _avaliacoes,
      builder: (context, snap) {
        if (snap.hasError) {
          return _moldura(
            const MensagemCentro(
              'Não foi possível carregar o histórico.',
              icone: Icons.error_outline,
            ),
          );
        }
        if (!snap.hasData) return _moldura(const CarregandoCentro());
        // Nomes das crianças ativas, atualizados ao vivo; crianças desativadas
        // (que mantêm histórico) são buscadas por id em cada item.
        return StreamBuilder<List<Crianca>>(
          stream: _criancas,
          builder: (context, snapC) {
            if (snapC.hasError) {
              return _moldura(
                const MensagemCentro(
                  'Não foi possível carregar o histórico.',
                  icone: Icons.error_outline,
                ),
              );
            }
            if (!snapC.hasData) return _moldura(const CarregandoCentro());
            final nomes = {for (final c in snapC.data!) c.id: c.nome};
            return _criancaId == null
                ? _porCrianca(context, snap.data!, nomes)
                : _lista(context, snap.data!, nomes);
          },
        );
      },
    );
  }

  /// Histórico geral: um cartão por criança (a mais recentemente avaliada
  /// primeiro), com a última avaliação e quantas ela tem. Tocar abre os
  /// Dados da criança (última avaliação); de lá, o botão "Histórico" mostra
  /// todas as avaliações dela (RF05). Antes era um cartão por avaliação,
  /// e a mesma criança aparecia repetida como se fossem crianças diferentes.
  Widget _porCrianca(
    BuildContext context,
    List<Avaliacao> itens,
    Map<String, String> nomes,
  ) {
    final grupos = agruparPorCrianca(itens);
    return _moldura(
      ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        children: [
          if (grupos.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Nenhuma avaliação registrada.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.cores.textoSecundario),
              ),
            ),
          for (final g in grupos)
            Padding(
              key: ValueKey(g.first.criancaId),
              padding: const EdgeInsets.only(bottom: 8),
              child: _CartaoCrianca(
                avaliacoes: g,
                nome: nomes[g.first.criancaId],
              ),
            ),
        ],
      ),
    );
  }

  Widget _lista(
    BuildContext context,
    List<Avaliacao> itens,
    Map<String, String> nomes,
  ) {
    final ordenadas = [...itens]..sort((a, b) => b.data.compareTo(a.data));
    return _moldura(
      ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        children: [
          if (itens.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Nenhuma avaliação registrada.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.cores.textoSecundario),
              ),
            ),
          for (final a in ordenadas)
            Padding(
              key: ValueKey(a.id),
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: EdgeInsets.zero,
                onTap: () => abrirResultadoDaAvaliacao(context, a),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _NomeCrianca(
                                  id: a.criancaId,
                                  nome: nomes[a.criancaId],
                                ),
                                Text(
                                  formatarData(a.data),
                                  style: TextStyle(
                                    color: context.cores.textoSecundario,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'Peso: ${formatarNumero(a.pesoKg)} kg  |  Altura: ${formatarAltura(a.alturaCm)}',
                                  style: TextStyle(
                                    color: context.cores.textoSecundario,
                                    fontSize: 12,
                                  ),
                                ),
                                if (autorDaAvaliacao(a) case final autor?)
                                  Text(
                                    autor,
                                    style: TextStyle(
                                      color: context.cores.textoSecundario,
                                      fontSize: 12,
                                    ),
                                  ),
                                if (a.pendenteEnvio) const _PendenteEnvio(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(a.situacao, dense: true),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: context.cores.bordaSuave),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              minimumSize: const Size.fromHeight(40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: const TextStyle(fontSize: 13),
                              shape: const RoundedRectangleBorder(),
                            ),
                            onPressed: () =>
                                abrirResultadoDaAvaliacao(context, a),
                            icon: const Icon(
                              Icons.assessment_outlined,
                              size: 18,
                            ),
                            label: const Text('Ver resultado'),
                          ),
                        ),
                        SizedBox(
                          height: 24,
                          child: VerticalDivider(
                            width: 1,
                            color: context.cores.bordaSuave,
                          ),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              minimumSize: const Size.fromHeight(40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: const TextStyle(fontSize: 13),
                              shape: const RoundedRectangleBorder(),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              Routes.registroMedidas,
                              arguments: a,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Corrigir'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Avaliações agrupadas por criança. Cada grupo vem da mais recente para a
/// mais antiga, e os grupos pela avaliação mais recente de cada criança.
List<List<Avaliacao>> agruparPorCrianca(List<Avaliacao> itens) {
  final porId = <String, List<Avaliacao>>{};
  for (final a in itens) {
    porId.putIfAbsent(a.criancaId, () => []).add(a);
  }
  final grupos = [
    for (final g in porId.values) g..sort((a, b) => b.data.compareTo(a.data)),
  ]..sort((a, b) => b.first.data.compareTo(a.first.data));
  return grupos;
}

/// Cartão de uma criança no histórico geral.
class _CartaoCrianca extends StatelessWidget {
  const _CartaoCrianca({required this.avaliacoes, this.nome});

  /// Da mais recente para a mais antiga (não vazia).
  final List<Avaliacao> avaliacoes;
  final String? nome;

  @override
  Widget build(BuildContext context) {
    final ultima = avaliacoes.first;
    final n = avaliacoes.length;
    final secundario = TextStyle(
      color: context.cores.textoSecundario,
      fontSize: 12,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      // Abre a criança (cartão da última avaliação); o histórico completo
      // fica no botão "Histórico" de lá.
      onTap: () => Navigator.pushNamed(
        context,
        Routes.dadosCrianca,
        arguments: ultima.criancaId,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NomeCrianca(id: ultima.criancaId, nome: nome),
                Text('Última: ${formatarData(ultima.data)}', style: secundario),
                Text(
                  'Peso: ${formatarNumero(ultima.pesoKg)} kg  |  Altura: ${formatarAltura(ultima.alturaCm)}',
                  style: secundario,
                ),
                Text(
                  n == 1 ? '1 avaliação' : '$n avaliações',
                  style: secundario,
                ),
                if (avaliacoes.any((a) => a.pendenteEnvio))
                  const _PendenteEnvio(),
              ],
            ),
          ),
          StatusBadge(ultima.situacao, dense: true),
          Icon(Icons.chevron_right, size: 20, color: context.cores.icone),
        ],
      ),
    );
  }
}

/// Quem registrou: "Ana Souza · ACS". Sem papel (avaliações anteriores a
/// 26/11/2026), só o nome; sem nome, nulo.
String? autorDaAvaliacao(Avaliacao a) {
  final nome = a.profissionalNome?.trim();
  if (nome == null || nome.isEmpty) return null;
  final papel = a.profissionalPapel;
  return papel == null ? nome : '$nome · ${papel.sigla}';
}

/// Selo da avaliação salva no aparelho e ainda não enviada ao servidor.
class _PendenteEnvio extends StatelessWidget {
  const _PendenteEnvio();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: 16,
          color: AppColors.statusAttentionText,
        ),
        SizedBox(width: 4),
        Flexible(
          child: Text(
            'Pendente de envio',
            style: TextStyle(
              color: AppColors.statusAttentionText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Nome da criança no item do histórico. Se ela não está entre as ativas
/// (foi desativada), busca por id uma única vez.
class _NomeCrianca extends StatefulWidget {
  const _NomeCrianca({required this.id, this.nome});

  final String id;
  final String? nome;

  @override
  State<_NomeCrianca> createState() => _NomeCriancaState();
}

class _NomeCriancaState extends State<_NomeCrianca> {
  Future<Crianca?>? _porId;

  @override
  void initState() {
    super.initState();
    if (widget.nome == null) _porId = Repositorios.criancas.porId(widget.id);
  }

  @override
  void didUpdateWidget(_NomeCrianca old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      _porId = widget.nome == null
          ? Repositorios.criancas.porId(widget.id)
          : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(fontWeight: FontWeight.w700, fontSize: 14);
    if (widget.nome != null) return Text(widget.nome!, style: estilo);
    _porId ??= Repositorios.criancas.porId(widget.id);
    return FutureBuilder<Crianca?>(
      future: _porId,
      builder: (context, snap) => Text(snap.data?.nome ?? '', style: estilo),
    );
  }
}
