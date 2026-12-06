from django.contrib.auth import get_user_model
from django.db.models import Q
from rest_framework import status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from .serializers import CadastroSerializer, LoginSerializer, UsuarioSerializer

User = get_user_model()


class CadastroView(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []

    def post(self, request):
        serializer = CadastroSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        usuario = serializer.save()
        return Response(UsuarioSerializer(usuario).data, status=status.HTTP_201_CREATED)


class LoginView(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []

    def post(self, request):
        # Aceita {"login", "senha"} (web) e {"username", "password"} (padrão /api/token/).
        dados = {
            "login": request.data.get("login", request.data.get("username")),
            "senha": request.data.get("senha", request.data.get("password")),
        }
        serializer = LoginSerializer(data=dados)
        serializer.is_valid(raise_exception=True)
        login = serializer.validated_data["login"].strip()
        senha = serializer.validated_data["senha"]

        usuario = User.objects.filter(Q(username__iexact=login) | Q(email__iexact=login)).first()
        if usuario is None or not usuario.is_active or not usuario.check_password(senha):
            return Response(
                {"detail": "Usuário ou senha inválidos."},
                status=status.HTTP_401_UNAUTHORIZED,
            )

        refresh = RefreshToken.for_user(usuario)
        return Response(
            {
                "access": str(refresh.access_token),
                "refresh": str(refresh),
                "usuario": UsuarioSerializer(usuario).data,
            }
        )
