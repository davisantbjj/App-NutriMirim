import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../repositories/repositorios.dart';
import '../repositories/validacao.dart';

String? bloqueioCorrecao(Avaliacao? avaliacao, {DateTime? agora}) {
  if (avaliacao == null) return null;
  final sessao = Repositorios.sessao;
  // No modo de demonstração, o repositório em memória valida seu usuário.
  if (sessao == null) return null;
  try {
    validarPodeCorrigir(
      avaliacao,
      usuarioUid: sessao.uid,
      master: sessao.master,
      agora: agora ?? DateTime.now(),
    );
    return null;
  } on RepositorioException catch (e) {
    return e.mensagem;
  }
}

/// Atualiza a interface no fim do prazo e ao voltar do segundo plano.
/// O repositório e o servidor continuam validando cada gravação.
class AcessoCorrecao extends StatefulWidget {
  const AcessoCorrecao({
    super.key,
    required this.avaliacao,
    required this.builder,
    this.agora,
  });

  final Avaliacao? avaliacao;
  final Widget Function(BuildContext context, String? bloqueio) builder;
  final DateTime Function()? agora;

  @override
  State<AcessoCorrecao> createState() => _AcessoCorrecaoState();
}

class _AcessoCorrecaoState extends State<AcessoCorrecao>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime get _agora => (widget.agora ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _agendar();
  }

  @override
  void didUpdateWidget(AcessoCorrecao oldWidget) {
    super.didUpdateWidget(oldWidget);
    _agendar();
  }

  void _agendar() {
    _timer?.cancel();
    final criado = widget.avaliacao?.criadoEm;
    final sessao = Repositorios.sessao;
    if (criado == null || sessao == null || sessao.master) return;
    final restante = criado.add(janelaCorrecao).difference(_agora);
    if (restante <= Duration.zero) return;
    _timer = Timer(restante, () {
      if (mounted) setState(_agendar);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(_agendar);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    bloqueioCorrecao(widget.avaliacao, agora: _agora),
  );
}
