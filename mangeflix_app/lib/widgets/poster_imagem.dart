import 'package:flutter/material.dart';

import '../theme.dart';

/// Pôster carregado da internet, com indicador de carregamento e plano B se a
/// imagem não abrir (alguns links do JSON podem estar quebrados).
class PosterImagem extends StatelessWidget {
  const PosterImagem({
    super.key,
    required this.url,
    this.largura,
    this.altura,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? largura;
  final double? altura;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      height: altura,
      child: url.isEmpty
          ? const _Placeholder(icone: Icons.movie_outlined)
          : Image.network(
              url,
              fit: fit,
              loadingBuilder: (context, child, progresso) =>
                  progresso == null ? child : const _Placeholder(carregando: true),
              errorBuilder: (context, erro, pilha) =>
                  const _Placeholder(icone: Icons.broken_image_outlined),
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.icone = Icons.movie_outlined, this.carregando = false});

  final IconData icone;
  final bool carregando;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.superficie2,
      child: Center(
        child: carregando
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icone, color: AppColors.textoFraco, size: 32),
      ),
    );
  }
}
