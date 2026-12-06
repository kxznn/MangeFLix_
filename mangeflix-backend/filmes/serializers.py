from rest_framework import serializers

from .models import Favorito, Filme


class FilmeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Filme
        fields = ["id", "titulo", "sinopse", "genero", "ano_lancamento", "imagem", "duracao", "nota"]


class FavoritoSerializer(serializers.ModelSerializer):
    filme = FilmeSerializer(read_only=True)
    filme_id = serializers.PrimaryKeyRelatedField(
        source="filme", queryset=Filme.objects.all(), write_only=True
    )

    class Meta:
        model = Favorito
        fields = ["id", "filme", "filme_id", "data_favoritado"]
        read_only_fields = ["id", "data_favoritado"]
        validators = []  # a duplicidade é checada em validate_filme_id

    def validate_filme_id(self, filme):
        # O usuário vem do token, nunca do corpo da requisição.
        usuario = self.context["request"].user
        if Favorito.objects.filter(usuario=usuario, filme=filme).exists():
            raise serializers.ValidationError("Este filme já está nos seus favoritos.")
        return filme
