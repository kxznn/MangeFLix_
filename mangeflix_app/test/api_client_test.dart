import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangeflix_app/services/api_client.dart';
import 'package:mangeflix_app/services/api_exception.dart';

http.Response _json(Object corpo, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json'},
    );

void main() {
  test('GET devolve o JSON decodificado e envia o token JWT', () async {
    String? cabecalho;
    final api = ApiClient(
      tokenProvider: () => 'abc123',
      client: MockClient((req) async {
        cabecalho = req.headers['Authorization'];
        return _json([
          {'id': 1, 'titulo': 'Ação'}
        ], 200);
      }),
    );
    final dados = await api.get('/filmes/') as List<dynamic>;
    expect(dados.first['titulo'], 'Ação');
    expect(cabecalho, 'Bearer abc123');
  });

  test('erro 401 no login mostra a mensagem da API', () async {
    final api = ApiClient(
      client: MockClient((_) async => _json({'detail': 'Usuário ou senha inválidos.'}, 401)),
    );
    expect(
      () => api.post('/token/', corpo: {'username': 'a', 'password': 'b'}),
      throwsA(isA<ApiException>().having((e) => e.mensagem, 'mensagem', 'Usuário ou senha inválidos.')),
    );
  });

  test('401 com token chama aoNaoAutorizado (sessão expirada)', () async {
    var chamou = false;
    final api = ApiClient(
      tokenProvider: () => 'velho',
      aoNaoAutorizado: () => chamou = true,
      client: MockClient((_) async => _json({'detail': 'Token inválido'}, 401)),
    );
    await expectLater(api.get('/favoritos/'), throwsA(isA<ApiException>()));
    expect(chamou, isTrue);
  });

  test('erro de validação 400 usa o primeiro erro de campo', () async {
    final api = ApiClient(
      client: MockClient((_) async => _json({
            'email': ['Este e-mail já está cadastrado.']
          }, 400)),
    );
    expect(
      () => api.post('/usuarios/cadastro/', corpo: {}),
      throwsA(isA<ApiException>().having((e) => e.mensagem, 'mensagem', 'Este e-mail já está cadastrado.')),
    );
  });

  test('falha de conexão vira mensagem amigável', () async {
    final api = ApiClient(
      client: MockClient((_) async => throw http.ClientException('sem rede')),
    );
    expect(
      () => api.get('/filmes/'),
      throwsA(isA<ApiException>().having((e) => e.mensagem, 'mensagem', contains('conectar'))),
    );
  });
}
