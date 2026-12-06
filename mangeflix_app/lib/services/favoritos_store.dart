import 'package:flutter/foundation.dart';

import '../models/favorito.dart';
import '../models/filme.dart';
import 'api_exception.dart';
import 'filme_service.dart';

/// Estado compartilhado dos favoritos: o catálogo e a aba Favoritos escutam o
/// mesmo objeto, então o coração fica sincronizado nas duas telas.
class FavoritosStore extends ChangeNotifier {
  FavoritosStore(this._service);

  final FilmeService _service;

  List<Favorito> _itens = [];
  bool _carregando = false;
  String? _erro;
  bool _descartado = false;
  final Set<int> _ocupados = {};

  List<Favorito> get itens => List.unmodifiable(_itens);
  bool get carregando => _carregando;
  String? get erro => _erro;

  bool isFavorito(int filmeId) => _itens.any((f) => f.filme.id == filmeId);
  bool estaOcupado(int filmeId) => _ocupados.contains(filmeId);

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    _notificar();
    try {
      _itens = await _service.listarFavoritos();
    } on ApiException catch (e) {
      _erro = e.mensagem;
    }
    _carregando = false;
    _notificar();
  }

  /// Favorita ou desfavorita e devolve a frase de confirmação.
  /// Lança [ApiException] se a API recusar.
  Future<String> alternar(Filme filme) async {
    if (_ocupados.contains(filme.id)) return '';
    _ocupados.add(filme.id);
    _notificar();
    try {
      final existente = _itens.where((f) => f.filme.id == filme.id).firstOrNull;
      if (existente != null) {
        await _service.desfavoritar(existente.id);
        _itens = _itens.where((f) => f.id != existente.id).toList();
        return '"${filme.titulo}" saiu dos seus favoritos.';
      }
      final novo = await _service.favoritar(filme.id);
      _itens = [novo, ..._itens];
      return '"${filme.titulo}" foi para os seus favoritos.';
    } finally {
      _ocupados.remove(filme.id);
      _notificar();
    }
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
