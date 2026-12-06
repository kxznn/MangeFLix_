import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';
import 'info_filme.dart';
import 'poster_imagem.dart';

/// Banner "Em destaque" do topo do catálogo (equivalente ao hero do site).
class DestaqueFilme extends StatelessWidget {
  const DestaqueFilme({super.key, required this.filme, required this.aoAbrir});

  final Filme filme;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterImagem(url: filme.imagem),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0xE6000000)],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EM DESTAQUE',
                      style: TextStyle(
                        color: AppColors.acento,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      filme.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    InfoFilme(filme: filme),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: aoAbrir,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.info_outline, size: 18),
                      label: const Text('Mais informações'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
