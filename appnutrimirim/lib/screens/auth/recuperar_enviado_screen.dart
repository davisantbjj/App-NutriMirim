import 'package:flutter/material.dart';

import '../../routes.dart';
import '../../theme/app_palette.dart';
import 'recuperacao_layout.dart';

/// TELA 02B — Recuperação de senha: confirmação de envio.
class RecuperarEnviadoScreen extends StatelessWidget {
  const RecuperarEnviadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RecuperacaoLayout(
      children: [
        const SizedBox(height: 16),
        Text(
          // Não confirma se a conta existe (evita revelar quais e-mails
          // têm conta), então a frase vale para os dois casos.
          'Se houver uma conta com esse e-mail, enviamos um link para '
          'criar uma nova senha. Confira também a caixa de spam.',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.cores.textoSecundario, fontSize: 15),
        ),
        const SizedBox(height: 40),
        // Atalho do protótipo: simula o usuário abrindo o link recebido.
        TextButton(
          onPressed: () =>
              Navigator.pushNamed(context, Routes.recuperarNovaSenha),
          child: const Text('Já recebi o link'),
        ),
      ],
    );
  }
}
