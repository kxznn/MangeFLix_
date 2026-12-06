import '../models/favorito.dart';
import '../models/filme.dart';
import 'api_client.dart';

/// Chamadas da API relacionadas a filmes e favoritos.
class FilmeService {
  FilmeService(this._api);

  final ApiClient _api;

  /// GET /api/filmes/
  Future<List<Filme>> listarFilmes() async {
    final dados = await _api.get('/filmes/') as List<dynamic>;
    return dados.map((e) => Filme.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/favoritos/ (exige login)
  Future<List<Favorito>> listarFavoritos() async {
    final dados = await _api.get('/favoritos/') as List<dynamic>;
    return dados.map((e) => Favorito.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /api/favoritos/ com {"filme_id": id}
  Future<Favorito> favoritar(int filmeId) async {
    final dados = await _api.post('/favoritos/', corpo: {'filme_id': filmeId});
    return Favorito.fromJson(dados as Map<String, dynamic>);
  }

  /// DELETE /api/favoritos/{id}/ — o id é o do favorito, não o do filme.
  Future<void> desfavoritar(int favoritoId) async {
    await _api.delete('/favoritos/$favoritoId/');
  }
}
