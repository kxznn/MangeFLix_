/// Erro de comunicação com a API, já com uma frase pronta para mostrar ao usuário.
class ApiException implements Exception {
  const ApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  @override
  String toString() => mensagem;
}
