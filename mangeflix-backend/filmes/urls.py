from django.urls import path

from .views import FavoritoDestroyView, FavoritoListCreateView, FilmeDetailView, FilmeListView

urlpatterns = [
    path("filmes/", FilmeListView.as_view(), name="filmes-lista"),
    path("filmes/<int:pk>/", FilmeDetailView.as_view(), name="filmes-detalhe"),
    path("favoritos/", FavoritoListCreateView.as_view(), name="favoritos-lista"),
    path("favoritos/<int:pk>/", FavoritoDestroyView.as_view(), name="favoritos-detalhe"),
]
