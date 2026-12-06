import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/campo_texto.dart';
import '../widgets/estados.dart';
import '../widgets/logo_marca.dart';
import 'cadastro_screen.dart';

/// Tela inicial: usuário e senha. Ao entrar com sucesso o AuthService avisa o app,
/// que troca esta tela pelo catálogo.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formulario = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _senha = TextEditingController();

  bool _carregando = false;
  String? _erro;
  bool _contaCriada = false;

  @override
  void dispose() {
    _login.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _erro = null;
      _contaCriada = false;
    });
    if (!_formulario.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      await widget.auth.entrar(_login.text, _senha.text);
      // Sucesso: o app troca de tela sozinho; nada mais a fazer aqui.
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirCadastro() async {
    final criou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CadastroScreen(auth: widget.auth)),
    );
    if (criou == true && mounted) {
      setState(() {
        _contaCriada = true;
        _erro = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    const Center(child: LogoMarca(tamanho: 34)),
                    const SizedBox(height: 8),
                    const Text(
                      'Assista seus filmes favoritos',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textoSuave),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Bem-vindo de volta',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Faça login para continuar.',
                      style: TextStyle(color: AppColors.textoSuave),
                    ),
                    const SizedBox(height: 20),
                    if (_contaCriada) ...[
                      const AvisoBanner(mensagem: 'Conta criada! Entre com seus dados.', erro: false),
                      const SizedBox(height: 16),
                    ],
                    if (_erro != null) ...[
                      AvisoBanner(mensagem: _erro!),
                      const SizedBox(height: 16),
                    ],
                    CampoTexto(
                      controlador: _login,
                      rotulo: 'Usuário ou e-mail',
                      icone: Icons.person_outline,
                      autofill: const [AutofillHints.username],
                      habilitado: !_carregando,
                      validador: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe seu usuário ou e-mail.' : null,
                    ),
                    const SizedBox(height: 14),
                    CampoTexto(
                      controlador: _senha,
                      rotulo: 'Senha',
                      icone: Icons.lock_outline,
                      senha: true,
                      autofill: const [AutofillHints.password],
                      acao: TextInputAction.done,
                      aoEnviar: _entrar,
                      habilitado: !_carregando,
                      validador: (v) => (v == null || v.isEmpty) ? 'Informe sua senha.' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _carregando ? null : _entrar,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Entrar', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Não tem uma conta?', style: TextStyle(color: AppColors.textoSuave)),
                        TextButton(
                          onPressed: _carregando ? null : _abrirCadastro,
                          child: const Text('Cadastre-se'),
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
