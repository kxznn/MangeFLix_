import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';
import 'info_filme.dart';
import 'poster_imagem.dart';

/// Card de um filme: pôster, título, duração, ano, nota e botão de favoritar.
class FilmeCard extends StatelessWidget {
  const FilmeCard({
    super.key,
    required this.filme,
    required this.favorito,
    required this.ocupado,
    required this.aoFavoritar,
    required this.aoAbrir,
    this.mostrarSinopse = true,
  });

  final Filme filme;
  final bool favorito;
  final bool ocupado;
  final VoidCallback aoFavoritar;
  final VoidCallback aoAbrir;
  final bool mostrarSinopse;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.superficie,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: aoAbrir,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PosterImagem(url: filme.imagem, largura: 96, altura: 144),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      filme.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    InfoFilme(filme: filme),
                    if (mostrarSinopse && filme.sinopse.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        filme.sinopse,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textoSuave),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            BotaoFavorito(favorito: favorito, ocupado: ocupado, aoPressionar: aoFavoritar),
          ],
        ),
      ),
    );
  }
}

/// Coração de favoritar; mostra um indicador enquanto a API responde.
class BotaoFavorito extends StatelessWidget {
  const BotaoFavorito({
    super.key,
    required this.favorito,
    required this.ocupado,
    required this.aoPressionar,
  });

  final bool favorito;
  final bool ocupado;
  final VoidCallback aoPressionar;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: favorito ? 'Remover dos favoritos' : 'Favoritar',
      onPressed: ocupado ? null : aoPressionar,
      icon: ocupado
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(
              favorito ? Icons.favorite : Icons.favorite_border,
              color: favorito ? AppColors.acento : Colors.white70,
            ),
    );
  }
}
