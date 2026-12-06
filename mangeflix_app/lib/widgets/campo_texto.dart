import 'package:flutter/material.dart';

import '../theme.dart';

/// Campo de formulário padrão do app (com botão de mostrar/ocultar para senhas).
class CampoTexto extends StatefulWidget {
  const CampoTexto({
    super.key,
    required this.controlador,
    required this.rotulo,
    required this.icone,
    this.senha = false,
    this.teclado,
    this.autofill,
    this.validador,
    this.acao = TextInputAction.next,
    this.aoEnviar,
    this.habilitado = true,
  });

  final TextEditingController controlador;
  final String rotulo;
  final IconData icone;
  final bool senha;
  final TextInputType? teclado;
  final Iterable<String>? autofill;
  final String? Function(String?)? validador;
  final TextInputAction acao;
  final VoidCallback? aoEnviar;
  final bool habilitado;

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool _oculto = true;

  OutlineInputBorder _borda(Color cor, {double largura = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: cor, width: largura),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      enabled: widget.habilitado,
      obscureText: widget.senha && _oculto,
      keyboardType: widget.teclado,
      autofillHints: widget.autofill,
      textInputAction: widget.acao,
      validator: widget.validador,
      onFieldSubmitted: (_) => widget.aoEnviar?.call(),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: widget.rotulo,
        labelStyle: const TextStyle(color: AppColors.textoSuave),
        prefixIcon: Icon(widget.icone, color: AppColors.textoSuave),
        suffixIcon: widget.senha
            ? IconButton(
                tooltip: _oculto ? 'Mostrar senha' : 'Ocultar senha',
                icon: Icon(
                  _oculto ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppColors.textoSuave,
                ),
                onPressed: () => setState(() => _oculto = !_oculto),
              )
            : null,
        filled: true,
        fillColor: AppColors.superficie2,
        border: _borda(Colors.transparent),
        enabledBorder: _borda(Colors.transparent),
        focusedBorder: _borda(Colors.white, largura: 1.5),
        errorBorder: _borda(AppColors.erro),
        focusedErrorBorder: _borda(AppColors.erro, largura: 1.5),
      ),
    );
  }
}
