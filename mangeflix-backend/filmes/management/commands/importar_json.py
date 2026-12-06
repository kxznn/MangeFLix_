import json
import urllib.error
import urllib.request

from django.core.management.base import BaseCommand, CommandError

from filmes.models import Filme

URL_PADRAO = "https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json"


def para_numero(valor):
    """Converte '5', '2,8' ou '2.3' em float; devolve None se não der."""
    try:
        return float(str(valor).replace(",", ".").strip())
    except ValueError:
        return None


class Command(BaseCommand):
    help = "Importa os filmes do JSON da atividade (nome, imagem, duração, ano de lançamento, nota)."

    def add_arguments(self, parser):
        parser.add_argument("--url", default=URL_PADRAO, help="URL do filmes.json.")
        parser.add_argument("--arquivo", help="Caminho de um filmes.json local (ignora a URL).")

    def handle(self, *args, url, arquivo, **opcoes):
        try:
            if arquivo:
                with open(arquivo, encoding="utf-8") as f:
                    itens = json.load(f)
            else:
                with urllib.request.urlopen(url, timeout=20) as resposta:
                    itens = json.loads(resposta.read().decode("utf-8"))
        except (OSError, urllib.error.URLError, json.JSONDecodeError) as erro:
            raise CommandError(f"Não foi possível ler o JSON de filmes: {erro}")

        criados = atualizados = 0
        for item in itens:
            titulo = (item.get("nome") or "").strip()
            ano = str(item.get("ano de lançamento") or "").strip()
            if not (titulo and item.get("imagem") and ano.isdigit()):
                continue  # ignora itens incompletos
            _, novo = Filme.objects.update_or_create(
                titulo=titulo[:150],
                defaults={
                    "imagem": item["imagem"][:500],
                    "ano_lancamento": int(ano),
                    "duracao": str(item.get("duração") or "").strip()[:30],
                    "nota": para_numero(item.get("nota")),
                    # O JSON não traz estes campos; valores padrão para o catálogo.
                    "genero": "Geral",
                    "sinopse": "Sinopse não informada.",
                },
            )
            criados += int(novo)
            atualizados += int(not novo)
        self.stdout.write(self.style.SUCCESS(f"{criados} filme(s) criado(s), {atualizados} atualizado(s)."))
