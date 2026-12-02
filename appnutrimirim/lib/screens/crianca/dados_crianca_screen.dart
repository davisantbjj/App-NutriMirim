import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/oms_assets.dart';
import '../../routes.dart';
import '../../services/antropometria_oms.dart';
import '../../services/zscore_avaliacao.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/common.dart';
import '../../widgets/estado_assincrono.dart';
import '../avaliacao/resultado_screen.dart';
import '../../utils/formatters.dart';

/// TELA 10 — Dados da criança.
class DadosCriancaScreen extends StatelessWidget {
  const DadosCriancaScreen({super.key, this.carregarTabelas});

  /// Tabelas da OMS para o z-score do card (por padrão os assets do app,
  /// já carregados na Abertura).
  final Future<TabelasOms> Function()? carregarTabelas;

  /// Sem argumento mostra a criança em destaque (`c0`); id inexistente mostra
  /// "Criança não encontrada".
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return CriancaComAvaliacoes(
      argumento: arg,
      titulo: 'Dados da criança',
      builder: (context, c, avaliacoes) => _conteudo(
        context,
        arg,
        c,
        avaliacoes.isEmpty ? null : avaliacoes.first,
      ),
    );
  }

  /// Card da última avaliação com idade, z-score e percentil de Peso/Idade
  /// (o mesmo da 1ª aba da Curva). Sem as tabelas, sem nascimento ou com
  /// medida a conferir, o z-score fica "—".
  Widget _ultimaAvaliacao(
    BuildContext context,
    Crianca c,
    Avaliacao ultima,
    TabelasOms? tabelas,
  ) {
    final nascimento = c.nascimento;
    final z = tabelas == null
        ? null
        : zScoreDaAvaliacao(tabelas, c, ultima, IndicadorOms.pesoIdade);
    return LastEvaluationCard(
      data: formatarData(ultima.data),
      idade: nascimento == null
          ? '—'
          : formatarIdade(nascimento, hoje: ultima.data),
      peso: formatarPeso(ultima.pesoKg),
      zScore: z == null ? '—' : formatarDecimal(z, casas: 2),
      percentil: z == null ? '—' : formatarPercentil(z),
      situacao: ultima.situacao,
      footer: Column(
        children: [
          Text(
            'Z-score e percentil de Peso/Idade (OMS 2006).',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.cores.textoSecundario,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          // Margem lateral: o rodapé do cartão não tem padding próprio, e sem
          // ela os botões encostavam/passavam da borda.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: _botaoCompacto,
                    onPressed: () => abrirResultadoDaAvaliacao(
                      context,
                      ultima,
                      crianca: c,
                      carregarTabelas: carregarTabelas,
                    ),
                    icon: const Icon(Icons.assessment_outlined, size: 16),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Ver resultado'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: _botaoCompacto,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      Routes.historico,
                      arguments: c.id,
                    ),
                    icon: const Icon(Icons.history, size: 16),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Ver histórico'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conteudo(
    BuildContext context,
    Object? arg,
    Crianca c,
    Avaliacao? ultima,
  ) {
    final r = c.responsavel;

    return Scaffold(
      appBar: const BackAppBar(title: 'Dados da criança'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        children: [
          if (!c.ativa) ...[
            const AvisoDesativado(),
            const SizedBox(height: 12),
          ],
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.nome,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                InfoRow(
                  'Endereço',
                  c.endereco.isEmpty ? 'Bairro ${c.bairro}' : c.endereco,
                ),
                InfoRow('UBS Vinculada', c.ubs),
                InfoRow(
                  'Data de nascimento',
                  c.nascimento == null
                      ? 'Não informado'
                      : formatarData(c.nascimento!),
                ),
                InfoRow(
                  'Última avaliação',
                  ultima == null
                      ? 'Sem avaliações registradas'
                      : formatarData(ultima.data),
                ),
              ],
            ),
          ),
          Center(
            child: TextButton(
              onPressed: c.ativa
                  ? () => Navigator.pushNamed(
                      context,
                      Routes.cadastroCrianca,
                      arguments: c.id,
                    )
                  : null,
              child: const Text('Editar dados'),
            ),
          ),
          if (ultima == null)
            AppCard(
              child: Text(
                'Sem avaliações registradas',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.cores.textoSecundario),
              ),
            )
          else
            FutureBuilder<TabelasOms>(
              future: (carregarTabelas ?? carregarTabelasOms)(),
              builder: (context, tabelas) =>
                  _ultimaAvaliacao(context, c, ultima, tabelas.data),
            ),
          const SizedBox(height: 18),
          _ArrowButton(
            label: 'Curva de Crescimento',
            onPressed: () => Navigator.pushNamed(
              context,
              Routes.curvaCrescimento,
              arguments: c.id,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Dados do Responsável',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: r == null
                  ? const [
                      Text(
                        'Não informado',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ]
                  : [
                      Text(
                        r.nome,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'CPF: ${r.cpfMascarado}',
                        style: TextStyle(
                          color: context.cores.textoSecundario,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Sem e-mail: o cadastro não pede e-mail do responsável.
                      _contato(context, Icons.phone_outlined, r.telefone),
                    ],
            ),
          ),
          const SizedBox(height: 18),
          _ArrowButton(
            label: 'Registrar Avaliação',
            onPressed: c.ativa
                ? () => Navigator.pushNamed(
                    context,
                    Routes.registroMedidas,
                    arguments: arg is Crianca ? c : c.id,
                  )
                : null,
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _contato(BuildContext context, IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: context.cores.icone),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(color: context.cores.textoSecundario, fontSize: 12),
        ),
      ),
    ],
  );
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 24),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          const Icon(Icons.arrow_forward, size: 24),
        ],
      ),
    );
  }
}

/// Botões do cartão da última avaliação: mais baixos que o padrão (48dp)
/// para não pesar no celular.
final _botaoCompacto = OutlinedButton.styleFrom(
  minimumSize: const Size.fromHeight(40),
  padding: const EdgeInsets.symmetric(horizontal: 8),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
);
