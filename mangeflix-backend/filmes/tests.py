from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework.test import APITestCase

from .models import Favorito, Filme

User = get_user_model()


class FilmesBaseTestCase(APITestCase):
    def setUp(self):
        self.ana = User.objects.create_user("ana", "ana@exemplo.com", "SenhaForte#2026")
        self.beto = User.objects.create_user("beto", "beto@exemplo.com", "SenhaForte#2026")
        self.filme = Filme.objects.create(
            titulo="Filme A", sinopse="...", genero="Ação", ano_lancamento=2024,
            imagem="https://exemplo.com/a.jpg",
        )
        self.outro_filme = Filme.objects.create(
            titulo="Filme B", sinopse="...", genero="Drama", ano_lancamento=2023,
            imagem="https://exemplo.com/b.jpg",
        )

    def autenticar(self, usuario):
        self.client.force_authenticate(user=usuario)


class FilmesTests(FilmesBaseTestCase):
    def test_catalogo_e_publico_para_a_pagina_inicial(self):
        self.assertEqual(self.client.get(reverse("filmes-lista")).status_code, 200)

    def test_lista_filmes_e_filtra_por_genero(self):
        self.assertEqual(len(self.client.get(reverse("filmes-lista")).data), 2)
        filtrado = self.client.get(reverse("filmes-lista"), {"genero": "drama"})
        self.assertEqual([f["titulo"] for f in filtrado.data], ["Filme B"])

    def test_consulta_filme_por_id(self):
        resposta = self.client.get(reverse("filmes-detalhe", args=[self.filme.id]))
        self.assertEqual(resposta.data["titulo"], "Filme A")


class FavoritosTests(FilmesBaseTestCase):
    def test_favoritos_exigem_autenticacao(self):
        self.assertEqual(self.client.get(reverse("favoritos-lista")).status_code, 401)
        resposta = self.client.post(reverse("favoritos-lista"), {"filme_id": self.filme.id})
        self.assertEqual(resposta.status_code, 401)

    def test_adiciona_favorito_para_usuario_autenticado(self):
        self.autenticar(self.ana)
        resposta = self.client.post(reverse("favoritos-lista"), {"filme_id": self.filme.id})
        self.assertEqual(resposta.status_code, 201)
        self.assertTrue(Favorito.objects.filter(usuario=self.ana, filme=self.filme).exists())

    def test_nao_permite_favoritar_o_mesmo_filme_duas_vezes(self):
        self.autenticar(self.ana)
        self.client.post(reverse("favoritos-lista"), {"filme_id": self.filme.id})
        resposta = self.client.post(reverse("favoritos-lista"), {"filme_id": self.filme.id})
        self.assertEqual(resposta.status_code, 400)
        self.assertEqual(Favorito.objects.filter(usuario=self.ana).count(), 1)

    def test_usuario_ve_apenas_os_proprios_favoritos(self):
        Favorito.objects.create(usuario=self.ana, filme=self.filme)
        Favorito.objects.create(usuario=self.beto, filme=self.outro_filme)
        self.autenticar(self.ana)
        resposta = self.client.get(reverse("favoritos-lista"))
        self.assertEqual([f["filme"]["titulo"] for f in resposta.data], ["Filme A"])

    def test_remove_favorito_proprio(self):
        favorito = Favorito.objects.create(usuario=self.ana, filme=self.filme)
        self.autenticar(self.ana)
        resposta = self.client.delete(reverse("favoritos-detalhe", args=[favorito.id]))
        self.assertEqual(resposta.status_code, 204)
        self.assertFalse(Favorito.objects.filter(id=favorito.id).exists())

    def test_nao_remove_favorito_de_outro_usuario(self):
        favorito = Favorito.objects.create(usuario=self.beto, filme=self.filme)
        self.autenticar(self.ana)
        resposta = self.client.delete(reverse("favoritos-detalhe", args=[favorito.id]))
        self.assertEqual(resposta.status_code, 404)
        self.assertTrue(Favorito.objects.filter(id=favorito.id).exists())
