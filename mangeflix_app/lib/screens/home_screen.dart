import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/favoritos_store.dart';
import '../services/filme_service.dart';
import '../widgets/logo_marca.dart';
import 'favoritos_screen.dart';
import 'movies_screen.dart';
import 'perfil_screen.dart';

/// Área logada: barra de navegação com Catálogo, Favoritos e Perfil.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.auth, required this.filmeService});

  final AuthService auth;
  final FilmeService filmeService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FavoritosStore _favoritos = FavoritosStore(widget.filmeService);
  int _aba = 0;

  @override
  void initState() {
    super.initState();
    _favoritos.carregar();
  }

  @override
  void dispose() {
    _favoritos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LogoMarca(tamanho: 20),
        backgroundColor: Colors.transparent,
      ),
      // IndexedStack mantém o catálogo na memória ao trocar de aba.
      body: IndexedStack(
        index: _aba,
        children: [
          MoviesScreen(filmeService: widget.filmeService, favoritos: _favoritos),
          FavoritosScreen(favoritos: _favoritos, aoVerCatalogo: () => setState(() => _aba = 0)),
          PerfilScreen(auth: widget.auth),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
