from django.core.management.base import BaseCommand

from filmes.models import Filme

FILMES = [
    ("Além das Estrelas", "Ficção", 2025, "Uma jornada épica de coragem, exploração e descobertas além do sistema solar."),
    ("Velocidade Máxima", "Ação", 2024, "Um piloto aposentado volta às pistas para uma última corrida contra o tempo."),
    ("Entre Mundos", "Drama", 2023, "Duas irmãs separadas pela distância tentam reconstruir a família."),
    ("A Última Expedição", "Aventura", 2022, "Uma equipe de exploradores busca uma cidade perdida na selva."),
    ("Riso em Cadeia", "Comédia", 2024, "Uma confusão de agenda faz três amigos disputarem o mesmo casamento."),
    ("Noite Sem Fim", "Suspense", 2021, "Um vigia noturno percebe que o prédio onde trabalha esconde um segredo."),
    ("Horizonte Azul", "Aventura", 2023, "Uma velejadora tenta atravessar o oceano sozinha em quarenta dias."),
    ("Código Vermelho", "Ação", 2025, "Uma analista descobre uma ameaça digital e precisa agir em horas."),
    ("O Jardim de Lia", "Drama", 2022, "Uma jardineira reencontra a própria história ao restaurar um velho jardim."),
    ("Planeta Cinza", "Ficção", 2026, "Sobreviventes de um planeta sem cor procuram a última fonte de luz."),
    ("Domingo em Família", "Comédia", 2021, "Um almoço de domingo sai do controle quando todos os parentes chegam juntos."),
    ("Sombras do Passado", "Suspense", 2024, "Uma jornalista investiga um desaparecimento ocorrido trinta anos atrás."),
    ("Rota de Fuga", "Ação", 2023, "Um grupo de especialistas tem uma noite para escapar de uma cidade sitiada."),
    ("Contra o Vento", "Ação", 2022, "Uma ex-campeã de motocross aceita uma missão arriscada pelo deserto."),
    ("Operação Aurora", "Ação", 2026, "Uma equipe de elite precisa impedir um sequestro aéreo a dez mil metros de altura."),
    ("Mapa das Ilhas", "Aventura", 2025, "Dois irmãos seguem o mapa do avô em busca de um tesouro esquecido no Pacífico."),
    ("Vale dos Gigantes", "Aventura", 2024, "Uma bióloga descobre um vale intocado onde tudo é grande demais."),
    ("Trilha do Fim do Mundo", "Aventura", 2021, "Um grupo de amigos atravessa a Patagônia a pé e descobre os próprios limites."),
    ("Casamento Improvável", "Comédia", 2023, "Um noivo esquece a data da cerimônia e tenta recuperar o tempo perdido."),
    ("Vizinhos de Plantão", "Comédia", 2025, "Dois vizinhos que se odeiam são obrigados a dividir o mesmo apartamento."),
    ("Chefe por Acidente", "Comédia", 2022, "Um estagiário assume a empresa por engano e ninguém percebe."),
    ("Cartas de Inverno", "Drama", 2024, "Uma viúva descobre cartas antigas que mudam a história da sua família."),
    ("O Peso do Silêncio", "Drama", 2021, "Um pai e um filho aprendem a conversar durante uma longa viagem de carro."),
    ("Entre Ondas", "Drama", 2026, "Uma nadadora tenta voltar às competições depois de um acidente."),
    ("Órbita Final", "Ficção", 2024, "Uma tripulação presa em uma estação espacial tem 48 horas de oxigênio."),
    ("Memória Artificial", "Ficção", 2023, "Um engenheiro descobre que as lembranças do seu assistente virtual não são dele."),
    ("Cidade Submersa", "Ficção", 2025, "Em um futuro alagado, uma mergulhadora busca o último arquivo da humanidade."),
    ("Última Ligação", "Suspense", 2023, "Uma telefonista recebe um pedido de socorro que ninguém mais ouviu."),
    ("Janela Fechada", "Suspense", 2025, "Um escritor jura ter visto um crime no prédio em frente, mas não há provas."),
    ("Dentro da Névoa", "Suspense", 2022, "Uma viagem de ônibus numa estrada deserta termina em um vilarejo que não existe no mapa."),
    ("Pequenos Heróis", "Animação", 2024, "Um grupo de insetos enfrenta a tempestade para salvar o jardim da vizinhança."),
    ("A Lua de Miguel", "Animação", 2025, "Um menino promete devolver a lua ao céu depois que ela cai no quintal."),
    ("Reino das Cores", "Animação", 2023, "Uma pintora encolhe e entra em um mundo onde cada cor é um habitante."),
    ("Primavera em Lisboa", "Romance", 2024, "Dois desconhecidos se encontram por acaso e passam três dias explorando a cidade."),
    ("Cartas para Helena", "Romance", 2022, "Um tradutor se apaixona pela autora dos livros que traduz sem nunca tê-la visto."),
    ("A Casa da Colina", "Terror", 2023, "Uma família descobre que a casa nova guarda um morador que ninguém convidou."),
    ("Sussurros", "Terror", 2025, "Uma enfermeira ouve vozes vindas de um quarto vazio durante o plantão noturno."),
]


class Command(BaseCommand):
    help = "Cadastra filmes de exemplo (pode ser executado mais de uma vez)."

    def handle(self, *args, **opcoes):
        criados = 0
        for titulo, genero, ano, sinopse in FILMES:
            slug = titulo.lower().replace(" ", "-")
            _, novo = Filme.objects.get_or_create(
                titulo=titulo,
                defaults={
                    "genero": genero,
                    "ano_lancamento": ano,
                    "sinopse": sinopse,
                    # Imagem de exemplo; troque pelos pôsteres reais pelo Django Admin.
                    "imagem": f"https://picsum.photos/seed/{slug}/400/600",
                },
            )
            criados += int(novo)
        self.stdout.write(self.style.SUCCESS(f"{criados} filme(s) criado(s)."))
