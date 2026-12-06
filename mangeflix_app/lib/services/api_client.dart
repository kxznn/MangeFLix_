import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'api_exception.dart';

/// Cliente HTTP único do app: monta a URL, envia o token JWT (quando existe),
/// converte JSON e transforma qualquer falha em [ApiException].
class ApiClient {
  ApiClient({http.Client? client, this.tokenProvider, this.aoNaoAutorizado})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Devolve o token JWT atual (ou null se não há sessão).
  final String? Function()? tokenProvider;

  /// Chamado quando uma requisição autenticada volta 401 (token expirado/inválido).
  final void Function()? aoNaoAutorizado;

  static const _limiteDeTempo = Duration(seconds: 20);

  Uri _uri(String caminho) => Uri.parse('$kApiBaseUrl/api$caminho');

  Future<dynamic> get(String caminho) => _enviar('GET', caminho);

  Future<dynamic> post(String caminho, {Map<String, dynamic>? corpo}) =>
      _enviar('POST', caminho, corpo: corpo);

  Future<dynamic> delete(String caminho) => _enviar('DELETE', caminho);

  Future<dynamic> _enviar(String metodo, String caminho, {Map<String, dynamic>? corpo}) async {
    final token = tokenProvider?.call();
    final cabecalhos = <String, String>{
      'Accept': 'application/json',
      if (corpo != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = _uri(caminho);

    try {
      final http.Response resposta;
      switch (metodo) {
        case 'POST':
          resposta = await _client
              .post(uri, headers: cabecalhos, body: jsonEncode(corpo ?? {}))
              .timeout(_limiteDeTempo);
        case 'DELETE':
          resposta = await _client.delete(uri, headers: cabecalhos).timeout(_limiteDeTempo);
        default:
          resposta = await _client.get(uri, headers: cabecalhos).timeout(_limiteDeTempo);
      }
      return _tratar(resposta, enviouToken: token != null);
    } on TimeoutException {
      throw const ApiException('O servidor demorou para responder. Tente novamente.');
    } on SocketException {
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua internet.');
    } on http.ClientException {
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua internet.');
    }
  }

  dynamic _tratar(http.Response resposta, {required bool enviouToken}) {
    // O corpo é decodificado como UTF-8 para preservar acentos.
    final texto = utf8.decode(resposta.bodyBytes, allowMalformed: true);
    dynamic dados;
    if (texto.trim().isNotEmpty) {
      try {
        dados = jsonDecode(texto);
      } on FormatException {
        dados = null; // páginas de erro em HTML (ex.: 502 da hospedagem)
      }
    }

    final status = resposta.statusCode;
    if (status >= 200 && status < 300) return dados;

    if (status == 401 && enviouToken) {
      aoNaoAutorizado?.call();
      throw ApiException('Sua sessão expirou. Entre novamente.', statusCode: status);
    }
    throw ApiException(mensagemDeErro(dados, status), statusCode: status);
  }

  /// Equivale ao `mensagemDeErro` do frontend web: usa `detail` ou o primeiro
  /// erro de campo devolvido pelo Django REST Framework.
  static String mensagemDeErro(dynamic dados, int status) {
    if (dados is Map) {
      final detalhe = dados['detail'];
      if (detalhe is String) return detalhe;
      for (final valor in dados.values) {
        final primeiro = (valor is List && valor.isNotEmpty) ? valor.first : valor;
        if (primeiro is String) return primeiro;
      }
    }
    if (status == 404) return 'Recurso não encontrado no servidor.';
    if (status >= 500) return 'Erro no servidor. Tente novamente mais tarde.';
    return 'Algo deu errado. Tente novamente.';
  }
}
