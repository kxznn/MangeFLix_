import 'package:flutter/material.dart';

import '../services/favoritos_store.dart';
import '../widgets/acoes_favorito.dart';
import '../widgets/estados.dart';
import '../widgets/filme_card.dart';
import '../widgets/filme_detalhes.dart';

/// Lista de filmes favoritados pelo usuário logado.
class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key, required this.favoritos, required this.aoVerCatalogo});

  final FavoritosStore favoritos;
  final VoidCallback aoVerCatalogo;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListenableBuilder(
          listenable: favoritos,
          builder: (context, _) {
            if (favoritos.carregando && favoritos.itens.isEmpty) {
              return Center(
                child: Semantics(
                  label: 'Carregando favoritos',
                  child: const CircularProgressIndicator(),
                ),
              );
            }
            if (favoritos.erro != null && favoritos.itens.isEmpty) {
              return EstadoMensagem(
                icone: Icons.wifi_off_rounded,
                titulo: favoritos.erro!,
                rotuloAcao: 'Tentar novamente',
                aoAcionar: favoritos.carregar,
              );
            }
            if (favoritos.itens.isEmpty) {
              return EstadoMensagem(
                icone: Icons.favorite_border,
                titulo: 'Sua lista está vazia',
                mensagem: 'Você ainda não favoritou nenhum filme.',
                rotuloAcao: 'Ver catálogo',
                aoAcionar: aoVerCatalogo,
              );
            }
            return RefreshIndicator(
              onRefresh: favoritos.carregar,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: favoritos.itens.length,
                itemBuilder: (context, i) {
                  final filme = favoritos.itens[i].filme;
                  return FilmeCard(
                    filme: filme,
                    favorito: true,
                    ocupado: favoritos.estaOcupado(filme.id),
                    mostrarSinopse: false,
                    aoFavoritar: () => alternarFavoritoComAviso(context, favoritos, filme),
                    aoAbrir: () =>
                        mostrarDetalhesFilme(context, filme: filme, favoritos: favoritos),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}