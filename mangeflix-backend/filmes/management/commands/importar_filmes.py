import json
import urllib.error
import urllib.parse
import urllib.request

from django.core.management.base import BaseCommand, CommandError

from filmes.models import Filme

# API pública e gratuita da iTunes Store: não exige chave nem cadastro.
API = "https://itunes.apple.com/search"
TERMOS = ["ação", "aventura", "comédia", "drama", "ficção científica", "suspense", "animação", "romance", "terror"]


def buscar(termo, limite):
    params = urllib.parse.urlencode(
        {"term": termo, "media": "movie", "entity": "movie", "country": "br", "lang": "pt_br", "limit": limite}
    )
    try:
        with urllib.request.urlopen(f"{API}?{params}", timeout=15) as resposta:
            return json.load(resposta).get("results", [])
    except (urllib.error.URLError, json.JSONDecodeError) as erro:
        raise CommandError(f"Não foi possível consultar a API de filmes: {erro}")


class Command(BaseCommand):
    help = "Importa filmes de uma API pública (sem chave) para o catálogo. Pode ser executado várias vezes."

    def add_arguments(self, parser):
        parser.add_argument("--por-termo", type=int, default=8, help="Filmes por busca de gênero (padrão: 8).")

    def handle(self, *args, por_termo, **opcoes):
        criados = 0
        for termo in TERMOS:
            for item in buscar(termo, por_termo):
                ano = (item.get("releaseDate") or "")[:4]
                sinopse = item.get("longDescription") or item.get("shortDescription")
                capa = item.get("artworkUrl100")
                if not (item.get("trackName") and sinopse and capa and ano.isdigit()):
                    continue  # ignora itens incompletos
                _, novo = Filme.objects.get_or_create(
                    titulo=item["trackName"][:150],
                    ano_lancamento=int(ano),
                    defaults={
                        "genero": item.get("primaryGenreName") or "Outros",
                        "sinopse": sinopse,
                        # Pede a imagem em tamanho de pôster em vez da miniatura de 100px.
                        "imagem": capa.replace("100x100bb", "600x900bb"),
                    },
                )
                criados += int(novo)
        self.stdout.write(self.style.SUCCESS(f"{criados} filme(s) importado(s)."))
