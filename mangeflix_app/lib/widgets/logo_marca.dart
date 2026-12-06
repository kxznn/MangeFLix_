import 'package:flutter/material.dart';

import '../theme.dart';

class LogoMarca extends StatelessWidget {
  const LogoMarca({super.key, this.tamanho = 24});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: tamanho * 1.3,
          height: tamanho * 1.3,
          decoration: BoxDecoration(
            color: AppColors.acento,
            borderRadius: BorderRadius.circular(tamanho * 0.3),
          ),
          child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: tamanho),
        ),
        SizedBox(width: tamanho * 0.4),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Mange', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'Flix', style: TextStyle(color: AppColors.acento)),
            ],
          ),
          style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
      ],
    );
  }
}