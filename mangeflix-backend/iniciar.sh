#!/usr/bin/env bash
# Prepara e inicia o backend (Linux/macOS). Uso: ./iniciar.sh
set -o errexit
cd "$(dirname "$0")"

[ -d venv ] || python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

if [ ! -f .env ]; then
  cp .env.example .env
  chave=$(python -c "import secrets; print(secrets.token_urlsafe(50))")
  sed -i.bak "s|^DJANGO_SECRET_KEY=.*|DJANGO_SECRET_KEY=${chave}|" .env && rm -f .env.bak
  echo ">> Arquivo .env criado."
fi

python manage.py makemigrations filmes
python manage.py migrate
python manage.py importar_json

echo ">> API em http://localhost:8000/api/  (Ctrl+C para parar)"
python manage.py runserver
