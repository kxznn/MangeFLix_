from django.conf import settings
from django.db import models


class Filme(models.Model):
    titulo = models.CharField(max_length=150)
    sinopse = models.TextField()
    genero = models.CharField(max_length=50)
    ano_lancamento = models.PositiveSmallIntegerField()
    imagem = models.URLField(max_length=500, help_text="URL da imagem do pôster")
    duracao = models.CharField(max_length=30, blank=True, default="", help_text="Ex.: 2 horas")
    nota = models.FloatField(null=True, blank=True, help_text="Nota de avaliação (0 a 5)")

    class Meta:
        ordering = ["titulo"]

    def __str__(self):
        return f"{self.titulo} ({self.ano_lancamento})"


class Favorito(models.Model):
    usuario = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="favoritos"
    )
    filme = models.ForeignKey(Filme, on_delete=models.CASCADE, related_name="favoritado_por")
    data_favoritado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-data_favoritado"]
        constraints = [
            # Garante no banco que o mesmo par usuário-filme não se repete.
            models.UniqueConstraint(
                fields=["usuario", "filme"], name="favorito_unico_por_usuario_e_filme"
            )
        ]

    def __str__(self):
        return f"{self.usuario} ♥ {self.filme}"
