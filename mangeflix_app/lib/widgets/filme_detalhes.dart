import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/favoritos_store.dart';
import '../theme.dart';
import 'acoes_favorito.dart';
import 'info_filme.dart';
import 'poster_imagem.dart';

/// Abre a folha com os detalhes do filme (pôster, informações e sinopse).
Future<void> mostrarDetalhesFilme(
  BuildContext context, {
  required Filme filme,
  required FavoritosStore favoritos,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.superficie,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheetContext) => DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, rolagem) => ListenableBuilder(
        listenable: favoritos,
        builder: (_, __) {
          final favorito = favoritos.isFavorito(filme.id);
          return ListView(
            controller: rolagem,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borda,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: PosterImagem(url: filme.imagem, largura: 180, altura: 270),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                filme.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Center(child: InfoFilme(filme: filme)),
              if (filme.genero.isNotEmpty) ...[
                const SizedBox(height: 10),
                Center(child: Chip(label: Text(filme.genero))),
              ],
              if (filme.sinopse.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  filme.sinopse,
                  style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFFE0E0E0)),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: favoritos.estaOcupado(filme.id)
                    ? null
                    : () => alternarFavoritoComAviso(context, favoritos, filme),
                icon: Icon(favorito ? Icons.favorite : Icons.favorite_border),
                label: Text(favorito ? 'Remover da minha lista' : 'Adicionar à minha lista'),
              ),
            ],
          );
        },
      ),
    ),
  );
}
