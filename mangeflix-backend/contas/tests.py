from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework.test import APITestCase

User = get_user_model()

DADOS_VALIDOS = {
    "nome": "ana",
    "email": "ana@exemplo.com",
    "senha": "SenhaForte#2026",
    "confirmar_senha": "SenhaForte#2026",
}


class CadastroTests(APITestCase):
    def test_cadastro_com_dados_validos_cria_usuario_com_senha_criptografada(self):
        resposta = self.client.post(reverse("cadastro"), DADOS_VALIDOS)
        self.assertEqual(resposta.status_code, 201)
        usuario = User.objects.get(username="ana")
        self.assertNotEqual(usuario.password, DADOS_VALIDOS["senha"])
        self.assertTrue(usuario.check_password(DADOS_VALIDOS["senha"]))

    def test_cadastro_rejeita_senhas_diferentes(self):
        dados = {**DADOS_VALIDOS, "confirmar_senha": "outra-senha"}
        resposta = self.client.post(reverse("cadastro"), dados)
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("confirmar_senha", resposta.data)

    def test_cadastro_rejeita_email_duplicado(self):
        self.client.post(reverse("cadastro"), DADOS_VALIDOS)
        dados = {**DADOS_VALIDOS, "nome": "outra"}
        resposta = self.client.post(reverse("cadastro"), dados)
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("email", resposta.data)

    def test_cadastro_exige_campos_obrigatorios(self):
        resposta = self.client.post(reverse("cadastro"), {})
        self.assertEqual(resposta.status_code, 400)


class LoginTests(APITestCase):
    def setUp(self):
        User.objects.create_user("ana", "ana@exemplo.com", "SenhaForte#2026")

    def test_login_por_nome_de_usuario(self):
        resposta = self.client.post(reverse("login"), {"login": "ana", "senha": "SenhaForte#2026"})
        self.assertEqual(resposta.status_code, 200)
        self.assertIn("access", resposta.data)

    def test_login_por_email(self):
        resposta = self.client.post(
            reverse("login"), {"login": "ana@exemplo.com", "senha": "SenhaForte#2026"}
        )
        self.assertEqual(resposta.status_code, 200)

    def test_login_com_senha_errada_retorna_401(self):
        resposta = self.client.post(reverse("login"), {"login": "ana", "senha": "errada"})
        self.assertEqual(resposta.status_code, 401)


class RotasDaAtividadeTests(APITestCase):
    """Rotas pedidas no PDF: /api/usuarios/cadastro/ e /api/token/."""

    def test_cadastro_pela_rota_da_atividade(self):
        resposta = self.client.post("/api/usuarios/cadastro/", DADOS_VALIDOS)
        self.assertEqual(resposta.status_code, 201)

    def test_token_aceita_username_e_password(self):
        User.objects.create_user("ana", "ana@exemplo.com", "SenhaForte#2026")
        resposta = self.client.post("/api/token/", {"username": "ana", "password": "SenhaForte#2026"})
        self.assertEqual(resposta.status_code, 200)
        self.assertIn("access", resposta.data)

    def test_token_rejeita_senha_errada(self):
        User.objects.create_user("ana", "ana@exemplo.com", "SenhaForte#2026")
        resposta = self.client.post("/api/token/", {"username": "ana", "password": "errada"})
        self.assertEqual(resposta.status_code, 401)
