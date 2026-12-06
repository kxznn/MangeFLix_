import 'package:flutter/material.dart';

/// Paleta do MangeFlix: tema escuro estilo streaming com um único acento vermelho
/// (mesma identidade visual do frontend web).
class AppColors {
  static const fundo = Color(0xFF141414);
  static const superficie = Color(0xFF1F1F1F);
  static const superficie2 = Color(0xFF2A2A2A);
  static const borda = Color(0xFF333333);
  static const textoSuave = Color(0xFFB3B3B3);
  static const textoFraco = Color(0xFF808080);
  static const acento = Color(0xFFE50914);
  static const sucesso = Color(0xFF46D369);
  static const erro = Color(0xFFFF6B6B);
  static const estrela = Color(0xFFFFC107);

  // Fundos translúcidos dos avisos (alfa 10%).
  static const fundoErro = Color(0x1AFF6B6B);
  static const fundoSucesso = Color(0x1A46D369);
}

ThemeData buildTheme() {
  const esquema = ColorScheme.dark(
    primary: AppColors.acento,
    onPrimary: Colors.white,
    surface: AppColors.superficie,
    onSurface: Colors.white,
    error: AppColors.erro,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: AppColors.fundo,
  );
}
