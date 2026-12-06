import 'package:flutter_test/flutter_test.dart';
import 'package:mangeflix_app/models/favorito.dart';
import 'package:mangeflix_app/models/filme.dart';
import 'package:mangeflix_app/utils/texto.dart';

void main() {
  group('Filme.fromJson', () {
    test('lê todos os campos exibidos no catálogo', () {
      final filme = Filme.fromJson({
        'id': 1,
        'titulo': 'A Viagem de Chihiro',
        'imagem': 'https://exemplo.com/chihiro.jpg',
        'duracao': '2 horas',
        'ano_lancamento': 2004,
        'nota': 5,
        'sinopse': 'Sinopse',
        'genero': 'Animação',
      });
      expect(filme.titulo, 'A Viagem de Chihiro');
      expect(filme.duracao, '2 horas');
      expect(filme.anoLancamento, 2004);
      expect(filme.nota, 5.0);
    });

    test('aceita filme sem duração e sem nota', () {
      final filme = Filme.fromJson({
        'id': 2,
        'titulo': 'Ponyo',
        'imagem': 'x',
        'ano_lancamento': 2006,
        'nota': null,
      });
      expect(filme.duracao, '');
      expect(filme.nota, isNull);
    });
  });

  test('Favorito.fromJson separa o id do favorito do id do filme', () {
    final favorito = Favorito.fromJson({
      'id': 10,
      'filme': {'id': 3, 'titulo': 'Vingadores', 'imagem': 'x', 'ano_lancamento': 2012},
    });
    expect(favorito.id, 10);
    expect(favorito.filme.id, 3);
  });

  test('normalizar remove acentos e ignora maiúsculas', () {
    expect(normalizar('AÇÃO'), 'acao');
    expect(normalizar('Animação'), 'animacao');
  });
}
