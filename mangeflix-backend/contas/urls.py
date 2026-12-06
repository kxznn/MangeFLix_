from django.urls import path

from .views import CadastroView, LoginView

urlpatterns = [
    # Rotas da atividade (PDF): POST /api/usuarios/cadastro/ e POST /api/token/
    path("usuarios/cadastro/", CadastroView.as_view(), name="usuarios-cadastro"),
    path("token/", LoginView.as_view(), name="token"),
    # Rotas usadas pelo frontend web.
    path("cadastro/", CadastroView.as_view(), name="cadastro"),
    path("login/", LoginView.as_view(), name="login"),
]
