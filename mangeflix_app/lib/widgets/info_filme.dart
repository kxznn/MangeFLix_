import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';

/// Linha com duração, ano de lançamento e nota (itens L da atividade).
class InfoFilme extends StatelessWidget {
  const InfoFilme({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        if (filme.duracao.isNotEmpty) _Item(icone: Icons.schedule, texto: filme.duracao),
        if (filme.anoLancamento > 0)
          _Item(icone: Icons.calendar_today_outlined, texto: '${filme.anoLancamento}'),
        if (filme.nota != null)
          _Item(
            icone: Icons.star_rounded,
            texto: filme.nota!.toStringAsFixed(1),
            cor: AppColors.estrela,
          ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icone, required this.texto, this.cor = AppColors.textoSuave});

  final IconData icone;
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 15, color: cor),
        const SizedBox(width: 4),
        Text(texto, style: TextStyle(fontSize: 13, color: cor, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
