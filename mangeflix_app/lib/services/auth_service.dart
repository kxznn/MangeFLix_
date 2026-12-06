import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';
import 'api_client.dart';

/// Sessão do usuário: cadastro, login (POST /api/token/) e persistência do token
/// para manter o login depois que o app é reiniciado.
class AuthService extends ChangeNotifier {
  AuthService(this._api);

  final ApiClient _api;

  static const _chaveToken = 'access';
  static const _chaveUsuario = 'usuario';

  String? _token;
  Usuario? _usuario;
  bool _iniciando = true;

  String? get token => _token;
  Usuario? get usuario => _usuario;
  bool get iniciando => _iniciando;
  bool get autenticado => _token != null;

  /// Lê a sessão salva no aparelho (chamado uma vez na abertura do app).
  Future<void> carregarSessao() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_chaveToken);
      final bruto = prefs.getString(_chaveUsuario);
      if (bruto != null) {
        _usuario = Usuario.fromJson(jsonDecode(bruto) as Map<String, dynamic>);
      }
    } catch (_) {
      _token = null;
      _usuario = null;
    }
    _iniciando = false;
    notifyListeners();
  }

  /// POST /api/usuarios/cadastro/
  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
    required String confirmarSenha,
  }) async {
    await _api.post('/usuarios/cadastro/', corpo: {
      'nome': nome.trim(),
      'email': email.trim(),
      'senha': senha,
      'confirmar_senha': confirmarSenha,
    });
  }

  /// POST /api/token/ — devolve o JWT (access) e os dados do usuário.
  Future<void> entrar(String login, String senha) async {
    final dados = await _api.post('/token/', corpo: {
      'username': login.trim(),
      'password': senha,
    }) as Map<String, dynamic>;

    final token = dados['access'] as String;
    final usuario = dados['usuario'] is Map<String, dynamic>
        ? Usuario.fromJson(dados['usuario'] as Map<String, dynamic>)
        : Usuario(id: 0, nome: login.trim(), email: '');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveToken, token);
    await prefs.setString(_chaveUsuario, jsonEncode(usuario.toJson()));

    _token = token;
    _usuario = usuario;
    notifyListeners();
  }

  /// Encerra a sessão (botão Sair ou token expirado).
  Future<void> sair() async {
    _token = null;
    _usuario = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_chaveToken);
      await prefs.remove(_chaveUsuario);
    } catch (_) {
      // Sem acesso ao armazenamento: a sessão em memória já foi encerrada.
    }
  }
}
