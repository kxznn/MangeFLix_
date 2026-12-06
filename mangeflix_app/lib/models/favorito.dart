import 'filme.dart';

/// Um filme favoritado pelo usuário. [id] é o id do favorito (usado no DELETE),
/// não o id do filme.
class Favorito {
  const Favorito({required this.id, required this.filme});

  final int id;
  final Filme filme;

  factory Favorito.fromJson(Map<String, dynamic> json) {
    return Favorito(
      id: (json['id'] as num).toInt(),
      filme: Filme.fromJson(json['filme'] as Map<String, dynamic>),
    );
  }
}
