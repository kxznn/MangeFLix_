@echo off
REM Prepara e inicia o backend (Windows). Uso: de dois cliques ou rode iniciar.bat
cd /d "%~dp0"

if not exist venv (
  py -3 -m venv venv || python -m venv venv
)
call venv\Scripts\activate
pip install -r requirements.txt || goto erro

if not exist .env (
  copy .env.example .env >nul
  echo ^>^> Arquivo .env criado.
)

python manage.py makemigrations filmes || goto erro
python manage.py migrate || goto erro
python manage.py importar_json || goto erro

echo ^>^> API em http://localhost:8000/api/  (Ctrl+C para parar)
python manage.py runserver
goto fim

:erro
echo.
echo Algo deu errado. Leia a mensagem acima.
pause
:fim
