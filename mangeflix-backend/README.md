# MangeFlix — Backend (Django REST Framework)

API REST da plataforma MangeFlix: cadastro, login (JWT), catálogo de filmes e favoritos por usuário.

## Requisitos
- Python 3.12+

## Início rápido

Execute `iniciar.bat` (Windows) ou `./iniciar.sh` (Linux/macOS). O script cria o ambiente virtual, instala as dependências, cria o `.env`, aplica as migrações, cadastra filmes de exemplo e sobe a API em `http://localhost:8000`.

## Como executar (manual)

```bash
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt

cp .env.example .env              # Windows: copy .env.example .env
# edite o .env e defina uma DJANGO_SECRET_KEY própria

python manage.py makemigrations filmes
python manage.py migrate
python manage.py seed_filmes      # cadastra 12 filmes de exemplo
python manage.py importar_filmes   # importa filmes reais de uma API pública, sem chave (--por-termo N)
python manage.py createsuperuser  # para acessar /admin/
python manage.py runserver
```

API em `http://localhost:8000/api/` · Admin em `http://localhost:8000/admin/`.

## Endpoints

| Método | Endpoint | Auth | Descrição |
|---|---|---|---|
| POST | `/api/cadastro/` | não | `nome`, `email`, `senha`, `confirmar_senha` |
| POST | `/api/login/` | não | `login` (usuário ou e-mail) e `senha` → `access`, `refresh`, `usuario` |
| GET | `/api/filmes/` | não (público) | Lista filmes (`?genero=Ação` filtra) |
| GET | `/api/filmes/{id}/` | não (público) | Detalhe do filme |
| GET | `/api/favoritos/` | sim | Favoritos do usuário logado |
| POST | `/api/favoritos/` | sim | Corpo: `{"filme_id": 1}` |
| DELETE | `/api/favoritos/{id}/` | sim | Remove um favorito (`id` do favorito) |

Rotas protegidas usam o cabeçalho `Authorization: Bearer <access>`. O usuário é identificado pelo token, nunca por um ID enviado pelo frontend.

## Estrutura
```
config/    settings, urls, wsgi
contas/    cadastro e login (serializers, views, urls, tests)
filmes/    models (Filme, Favorito), serializers, views, urls, admin, tests
```

## Testes
```bash
python manage.py test
```

## Fluxo de branches
`dev` para desenvolvimento e `master` para produção. O CI (GitHub Actions) roda os testes em push e pull request nas duas.

## Deploy (CD)
O workflow `.github/workflows/ci.yml` dispara o deploy quando há push na `master` e os testes passam.

Exemplo com [Render](https://render.com) (Web Service a partir do repositório):
- **Build command:** `./build.sh`
- **Start command:** `gunicorn config.wsgi`
- **Variáveis de ambiente:** `DJANGO_SECRET_KEY`, `DJANGO_DEBUG=False`, `DJANGO_ALLOWED_HOSTS` (domínio do Render), `CORS_ALLOWED_ORIGINS` (URL do frontend), `CSRF_TRUSTED_ORIGINS` (URL da API) e `DATABASE_URL` (banco PostgreSQL; o disco do SQLite é apagado a cada deploy).
- No Render, copie a URL de *Deploy Hook* e salve no GitHub em *Settings → Secrets → Actions* como `RENDER_DEPLOY_HOOK`.
