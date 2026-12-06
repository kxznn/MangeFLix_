import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';

/// Dados da conta e botão de sair.
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    final usuario = auth.usuario;
    final nome = (usuario?.nome.isNotEmpty ?? false) ? usuario!.nome : 'Usuário';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.acento,
                child: Text(
                  nome.characters.first.toUpperCase(),
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),
              Text(nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              if (usuario != null && usuario.email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(usuario.email, style: const TextStyle(color: AppColors.textoSuave)),
              ],
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: auth.sair,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borda),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Sair da conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
