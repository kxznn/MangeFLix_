import 'package:flutter/material.dart';

import '../theme.dart';

/// Tela de estado (erro, lista vazia...) com ícone, texto e botão opcional.
class EstadoMensagem extends StatelessWidget {
  const EstadoMensagem({
    super.key,
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.rotuloAcao,
    this.aoAcionar,
  });

  final IconData icone;
  final String titulo;
  final String? mensagem;
  final String? rotuloAcao;
  final VoidCallback? aoAcionar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: AppColors.textoFraco),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (mensagem != null) ...[
              const SizedBox(height: 8),
              Text(
                mensagem!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textoSuave),
              ),
            ],
            if (rotuloAcao != null && aoAcionar != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: aoAcionar, child: Text(rotuloAcao!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Faixa de aviso (erro ou sucesso) usada nos formulários.
class AvisoBanner extends StatelessWidget {
  const AvisoBanner({super.key, required this.mensagem, this.erro = true});

  final String mensagem;
  final bool erro;

  @override
  Widget build(BuildContext context) {
    final cor = erro ? AppColors.erro : AppColors.sucesso;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: erro ? AppColors.fundoErro : AppColors.fundoSucesso,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(erro ? Icons.error_outline : Icons.check_circle_outline, color: cor, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(mensagem, style: TextStyle(color: cor))),
          ],
        ),
      ),
    );
  }
}
