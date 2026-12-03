from rest_framework import generics
from rest_framework.permissions import AllowAny

from .models import Favorito, Filme
from .serializers import FavoritoSerializer, FilmeSerializer


class FilmeListView(generics.ListAPIView):
    # Catálogo público: a página inicial mostra os filmes antes do login.
    permission_classes = [AllowAny]
    authentication_classes = []
    serializer_class = FilmeSerializer

    def get_queryset(self):
        filmes = Filme.objects.all()
        genero = self.request.query_params.get("genero")
        if genero:
            filmes = filmes.filter(genero__iexact=genero)
        return filmes


class FilmeDetailView(generics.RetrieveAPIView):
    permission_classes = [AllowAny]
    authentication_classes = []
    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer


class FavoritoQuerysetMixin:
    """Cada usuário enxerga e altera apenas os próprios favoritos."""

    def get_queryset(self):
        return Favorito.objects.filter(usuario=self.request.user).select_related("filme")


class FavoritoListCreateView(FavoritoQuerysetMixin, generics.ListCreateAPIView):
    serializer_class = FavoritoSerializer

    def perform_create(self, serializer):
        serializer.save(usuario=self.request.user)


class FavoritoDestroyView(FavoritoQuerysetMixin, generics.DestroyAPIView):
    serializer_class = FavoritoSerializer
