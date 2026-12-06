import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/campo_texto.dart';
import '../widgets/estados.dart';
import '../widgets/logo_marca.dart';

/// Cadastro de novo usuário (POST /api/usuarios/cadastro/).
/// Fecha devolvendo `true` quando a conta é criada.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();

  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    setState(() => _erro = null);
    if (!_formulario.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      await widget.auth.cadastrar(
        nome: _nome.text,
        email: _email.text,
        senha: _senha.text,
        confirmarSenha: _confirmar.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fundo,
        title: const LogoMarca(tamanho: 20),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Crie sua conta',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Cadastre-se e comece a assistir!',
                      style: TextStyle(color: AppColors.textoSuave),
                    ),
                    const SizedBox(height: 20),
                    if (_erro != null) ...[
                      AvisoBanner(mensagem: _erro!),
                      const SizedBox(height: 16),
                    ],
                    CampoTexto(
                      controlador: _nome,
                      rotulo: 'Nome de usuário',
                      icone: Icons.person_outline,
                      autofill: const [AutofillHints.newUsername],
                      habilitado: !_carregando,
                      validador: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe um nome de usuário.' : null,
                    ),
                    const SizedBox(height: 14),
                    CampoTexto(
                      controlador: _email,
                      rotulo: 'E-mail',
                      icone: Icons.mail_outline,
                      teclado: TextInputType.emailAddress,
                      autofill: const [AutofillHints.email],
                      habilitado: !_carregando,
                      validador: (v) {
                        final valor = v?.trim() ?? '';
                        if (valor.isEmpty) return 'Informe seu e-mail.';
                        if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(valor)) return 'Informe um e-mail válido.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    CampoTexto(
                      controlador: _senha,
                      rotulo: 'Senha',
                      icone: Icons.lock_outline,
                      senha: true,
                      autofill: const [AutofillHints.newPassword],
                      habilitado: !_carregando,
                      validador: (v) {
                        if (v == null || v.isEmpty) return 'Crie uma senha.';
                        if (v.length < 8) return 'A senha precisa ter pelo menos 8 caracteres.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    CampoTexto(
                      controlador: _confirmar,
                      rotulo: 'Confirmar senha',
                      icone: Icons.lock_outline,
                      senha: true,
                      autofill: const [AutofillHints.newPassword],
                      acao: TextInputAction.done,
                      aoEnviar: _cadastrar,
                      habilitado: !_carregando,
                      validador: (v) => v != _senha.text ? 'As senhas não coincidem.' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _carregando ? null : _cadastrar,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Cadastrar', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Já possui uma conta?', style: TextStyle(color: AppColors.textoSuave)),
                        TextButton(
                          onPressed: _carregando ? null : () => Navigator.of(context).pop(false),
                          child: const Text('Entrar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
