import 'package:flutter/material.dart';

import '../repositories/repositorios.dart';
import '../services/conexao.dart';
import '../theme/app_colors.dart';

/// Faixa no topo de todas as telas (RF08/RF16): avisa quando o aparelho está
/// sem rede e quantos registros ainda esperam o envio. Sem rede e sem
/// pendência, não aparece. Usada no `MaterialApp.builder` (`main.dart`).
class AvisoConexao extends StatelessWidget {
  const AvisoConexao({super.key, required this.child});

  final Widget child;

  /// Texto da faixa, ou nulo quando não há nada a avisar.
  static String? texto({required bool semRede, required int pendentes}) {
    final registros = pendentes == 1
        ? '1 registro aguardando envio'
        : '$pendentes registros aguardando envio';
    if (semRede) {
      return pendentes == 0
          ? 'Sem internet. O que você salvar fica no aparelho e é enviado '
                'quando a rede voltar.'
          : 'Sem internet: $registros.';
    }
    return pendentes == 0 ? null : 'Enviando: $registros.';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: semConexao,
      builder: (context, semRede, _) => ValueListenableBuilder<int>(
        valueListenable: Repositorios.gravacoesPendentes,
        builder: (context, pendentes, _) {
          final aviso = texto(semRede: semRede, pendentes: pendentes);
          if (aviso == null) return child;
          return Column(
            children: [
              Material(
                color: AppColors.lightYellow,
                child: SafeArea(
                  bottom: false,
                  child: Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            semRede
                                ? Icons.cloud_off_outlined
                                : Icons.cloud_upload_outlined,
                            size: 20,
                            color: AppColors.statusAttentionText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              aviso,
                              style: const TextStyle(
                                color: AppColors.statusAttentionText,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // A faixa já ocupa a área do topo (barra de status).
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: child,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
