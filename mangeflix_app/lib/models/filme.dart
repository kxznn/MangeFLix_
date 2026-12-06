class Filme {
  const Filme({
    required this.id,
    required this.titulo,
    required this.imagem,
    required this.anoLancamento,
    this.sinopse = '',
    this.genero = '',
    this.duracao = '',
    this.nota,
  });

  final int id;
  final String titulo;
  final String imagem;
  final int anoLancamento;
  final String sinopse;
  final String genero;

  /// Texto vindo da API (ex.: "2 horas").
  final String duracao;

  /// Nota de avaliação (0 a 5); nula quando o filme não tem nota.
  final double? nota;

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: (json['id'] as num).toInt(),
      titulo: (json['titulo'] as String?) ?? '',
      imagem: (json['imagem'] as String?) ?? '',
      anoLancamento: (json['ano_lancamento'] as num?)?.toInt() ?? 0,
      sinopse: (json['sinopse'] as String?) ?? '',
      genero: (json['genero'] as String?) ?? '',
      duracao: (json['duracao'] as String?) ?? '',
      nota: (json['nota'] as num?)?.toDouble(),
    );
  }
}
