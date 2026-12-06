import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_exception.dart';
import '../services/favoritos_store.dart';
import '../theme.dart';

/// Favorita/desfavorita e avisa o resultado em um SnackBar (sucesso ou erro).
Future<void> alternarFavoritoComAviso(
  BuildContext context,
  FavoritosStore store,
  Filme filme,
) async {
  final mensagens = ScaffoldMessenger.of(context);
  try {
    final texto = await store.alternar(filme);
    if (texto.isEmpty) return;
    mensagens
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  } on ApiException catch (e) {
    mensagens
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.erro,
          content: Text(e.mensagem, style: const TextStyle(color: Colors.black)),
        ),
      );
  }
}
