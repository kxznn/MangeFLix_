from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from rest_framework import serializers

User = get_user_model()


class CadastroSerializer(serializers.Serializer):
    nome = serializers.CharField(max_length=150)
    email = serializers.EmailField()
    senha = serializers.CharField(write_only=True, trim_whitespace=False)
    confirmar_senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate_nome(self, valor):
        if User.objects.filter(username__iexact=valor).exists():
            raise serializers.ValidationError("Este nome de usuário já está em uso.")
        return valor

    def validate_email(self, valor):
        if User.objects.filter(email__iexact=valor).exists():
            raise serializers.ValidationError("Este e-mail já está cadastrado.")
        return valor

    def validate(self, dados):
        if dados["senha"] != dados["confirmar_senha"]:
            raise serializers.ValidationError({"confirmar_senha": "As senhas não coincidem."})
        try:
            validate_password(dados["senha"])
        except DjangoValidationError as erro:
            raise serializers.ValidationError({"senha": list(erro.messages)})
        return dados

    def create(self, dados):
        # create_user guarda a senha com hash (nunca em texto puro).
        return User.objects.create_user(
            username=dados["nome"],
            email=dados["email"],
            password=dados["senha"],
        )


class LoginSerializer(serializers.Serializer):
    login = serializers.CharField()  # nome de usuário ou e-mail
    senha = serializers.CharField(trim_whitespace=False)


class UsuarioSerializer(serializers.ModelSerializer):
    nome = serializers.CharField(source="username")

    class Meta:
        model = User
        fields = ["id", "nome", "email"]
