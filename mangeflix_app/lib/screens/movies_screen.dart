import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_exception.dart';
import '../services/favoritos_store.dart';
import '../services/filme_service.dart';
import '../theme.dart';
import '../utils/texto.dart';
import '../widgets/acoes_favorito.dart';
import '../widgets/destaque_filme.dart';
import '../widgets/estados.dart';
import '../widgets/filme_card.dart';
import '../widgets/filme_detalhes.dart';

/// Catálogo de filmes (itens K a O da atividade).
///
/// É um StatefulWidget que consulta GET /api/filmes/ toda vez que a tela é
/// criada (inclusive depois de reiniciar o app) e exibe os filmes com
/// ListView, Card, Image e Text.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.filmeService, required this.favoritos});

  final FilmeService filmeService;
  final FavoritosStore favoritos;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  final _buscaCtrl = TextEditingController();

  List<Filme> _filmes = [];
  bool _carregando = true;
  String? _erro;
  String _genero = 'Todos';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  /// [silencioso] = true no "puxar para atualizar": mantém a lista na tela.
  Future<void> _carregar({bool silencioso = false}) async {
    if (!silencioso) {
      setState(() {
        _carregando = true;
        _erro = null;
      });
    }
    try {
      final filmes = await widget.filmeService.listarFilmes();
      if (!mounted) return;
      setState(() {
        _filmes = filmes;
        _erro = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  List<String> get _generos => ['Todos', ...{for (final f in _filmes) if (f.genero.isNotEmpty) f.genero}];

  List<Filme> get _visiveis {
    final termo = normalizar(_buscaCtrl.text.trim());
    final lista = _filmes.where((f) {
      final noGenero = _genero == 'Todos' || f.genero == _genero;
      final naBusca = termo.isEmpty || normalizar('${f.titulo} ${f.sinopse}').contains(termo);
      return noGenero && naBusca;
    }).toList();
    lista.sort((a, b) => normalizar(a.titulo).compareTo(normalizar(b.titulo)));
    return lista;
  }

  /// Destaque: o lançamento mais recente.
  Filme? get _destaque {
    if (_filmes.isEmpty) return null;
    return _filmes.reduce((a, b) => b.anoLancamento > a.anoLancamento ? b : a);
  }

  void _abrir(Filme filme) =>
      mostrarDetalhesFilme(context, filme: filme, favoritos: widget.favoritos);

  @override
  Widget build(BuildContext context) {
    final generos = _generos;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _buscaCtrl,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar filme...',
                  hintStyle: const TextStyle(color: AppColors.textoFraco),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textoSuave),
                  suffixIcon: _buscaCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.close, color: AppColors.textoSuave),
                          onPressed: () => setState(() => _buscaCtrl.clear()),
                        ),
                  filled: true,
                  fillColor: AppColors.superficie2,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (generos.length > 2)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: generos.length,
                  separatorBuilder: (context, indice) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => ChoiceChip(
                    label: Text(generos[i]),
                    selected: generos[i] == _genero,
                    onSelected: (_) => setState(() => _genero = generos[i]),
                  ),
                ),
              ),
            Expanded(child: _corpo()),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando) {
      return Center(
        child: Semantics(
          label: 'Carregando filmes',
          child: const CircularProgressIndicator(),
        ),
      );
    }

    final visiveis = _visiveis;
    final mostrarDestaque =
        _destaque != null && _genero == 'Todos' && _buscaCtrl.text.trim().isEmpty;

    Widget conteudo;
    if (_erro != null && _filmes.isEmpty) {
      conteudo = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: EstadoMensagem(
              icone: Icons.wifi_off_rounded,
              titulo: _erro!,
              rotuloAcao: 'Tentar novamente',
              aoAcionar: () => _carregar(),
            ),
          ),
        ],
      );
    } else if (visiveis.isEmpty) {
      conteudo = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: EstadoMensagem(
              icone: Icons.movie_filter_outlined,
              titulo: _filmes.isEmpty ? 'O catálogo está vazio' : 'Nenhum filme encontrado',
              mensagem: _filmes.isEmpty
                  ? 'Importe os filmes no backend com: python manage.py importar_json'
                  : 'Tente outro nome ou limpe a busca.',
            ),
          ),
        ],
      );
    } else {
      // Reconstrói só os cards quando um favorito muda.
      conteudo = ListenableBuilder(
        listenable: widget.favoritos,
        builder: (context, _) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: visiveis.length + (mostrarDestaque ? 1 : 0),
          itemBuilder: (context, indice) {
            if (mostrarDestaque && indice == 0) {
              final destaque = _destaque!;
              return DestaqueFilme(filme: destaque, aoAbrir: () => _abrir(destaque));
            }
            final filme = visiveis[indice - (mostrarDestaque ? 1 : 0)];
            return FilmeCard(
              filme: filme,
              favorito: widget.favoritos.isFavorito(filme.id),
              ocupado: widget.favoritos.estaOcupado(filme.id),
              aoFavoritar: () => alternarFavoritoComAviso(context, widget.favoritos, filme),
              aoAbrir: () => _abrir(filme),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _carregar(silencioso: true),
      child: conteudo,
    );
  }
}