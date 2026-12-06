#!/usr/bin/env bash
# Script de build usado no deploy (ex.: Render). Start command: gunicorn config.wsgi
set -o errexit
pip install -r requirements.txt
python manage.py collectstatic --no-input
python manage.py migrate
python manage.py importar_json
