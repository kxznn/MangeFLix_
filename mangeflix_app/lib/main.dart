import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/filme_service.dart';
import 'theme.dart';
import 'widgets/logo_marca.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MangeFlixApp());
}

class MangeFlixApp extends StatefulWidget {
  const MangeFlixApp({super.key});

  @override
  State<MangeFlixApp> createState() => _MangeFlixAppState();
}

class _MangeFlixAppState extends State<MangeFlixApp> {
  late final ApiClient _api;
  late final AuthService _auth;
  late final FilmeService _filmes;

  @override
  void initState() {
    super.initState();
    // O ApiClient lê o token do AuthService e, se a API responder 401 com token
    // (sessão expirada), encerra a sessão: o app volta sozinho para o login.
    _api = ApiClient(
      tokenProvider: () => _auth.token,
      aoNaoAutorizado: () => _auth.sair(),
    );
    _auth = AuthService(_api);
    _filmes = FilmeService(_api);
    _auth.carregarSessao();
  }

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MangeFlix',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: _auth,
        builder: (context, _) {
          if (_auth.iniciando) return const _Abertura();
          if (_auth.autenticado) {
            return HomeScreen(
              key: ValueKey(_auth.usuario?.id),
              auth: _auth,
              filmeService: _filmes,
            );
          }
          return LoginScreen(auth: _auth);
        },
      ),
    );
  }
}

class _Abertura extends StatelessWidget {
  const _Abertura();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: LogoMarca(tamanho: 36)));
  }
}
