<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import api, { mensagemDeErro } from '../services/api'
import { estaLogado } from '../services/auth'
import FilmeCard from '../components/FilmeCard.vue'
import LinhaFilmes from '../components/LinhaFilmes.vue'
import DetalhesModal from '../components/DetalhesModal.vue'

const router = useRouter()

const filmes = ref([])
const favoritosPorFilme = ref({}) // { filmeId: favoritoId }
const generoAtivo = ref('Todos')
const carregando = ref(true)
const erro = ref('')
const aviso = ref('')
const ocupados = ref(new Set())
const busca = ref('')

const detalhe = ref(null)

// Destaque: o lançamento mais recente (em empate, o primeiro da lista).
const destaque = computed(() =>
  filmes.value.reduce((melhor, f) => (!melhor || f.ano_lancamento > melhor.ano_lancamento ? f : melhor), null),
)
const generos = computed(() => ['Todos', ...new Set(filmes.value.map((f) => f.genero))])

function normalizar(texto) {
  return texto.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
}

const filmesVisiveis = computed(() => {
  const termo = normalizar(busca.value.trim())
  const lista = filmes.value.filter(
    (f) =>
      (generoAtivo.value === 'Todos' || f.genero === generoAtivo.value) &&
      (!termo || normalizar(`${f.titulo} ${f.sinopse}`).includes(termo)),
  )
  return [...lista].sort((a, b) => a.titulo.localeCompare(b.titulo, 'pt-BR'))
})

// Sem filtro nem busca, o catálogo vira fileiras por gênero (como num serviço de streaming).
const modoLinhas = computed(() => generoAtivo.value === 'Todos' && !busca.value.trim())
const linhas = computed(() => {
  const porGenero = new Map()
  for (const f of filmesVisiveis.value) {
    if (!porGenero.has(f.genero)) porGenero.set(f.genero, [])
    porGenero.get(f.genero).push(f)
  }
  return [...porGenero].map(([genero, itens]) => ({ genero, itens }))
})

async function carregar() {
  erro.value = ''
  carregando.value = true
  try {
    // O catálogo é público; os favoritos só existem para quem está logado.
    const [resFilmes, resFavoritos] = await Promise.all([
      api.get('/filmes/'),
      estaLogado.value ? api.get('/favoritos/') : Promise.resolve({ data: [] }),
    ])
    filmes.value = resFilmes.data
    favoritosPorFilme.value = Object.fromEntries(resFavoritos.data.map((f) => [f.filme.id, f.id]))
  } catch (e) {
    erro.value = mensagemDeErro(e, 'Não foi possível carregar os filmes.')
  } finally {
    carregando.value = false
  }
}

function irParaCatalogo() {
  document.getElementById('catalogo')?.scrollIntoView({ behavior: 'smooth' })
}

async function alternarFavorito(filme) {
  if (!estaLogado.value) {
    router.push({ name: 'login', query: { redirect: '/' } })
    return
  }
  aviso.value = ''
  erro.value = ''
  ocupados.value = new Set(ocupados.value).add(filme.id)
  try {
    const favoritoId = favoritosPorFilme.value[filme.id]
    if (favoritoId) {
      await api.delete(`/favoritos/${favoritoId}/`)
      const { [filme.id]: _removido, ...resto } = favoritosPorFilme.value
      favoritosPorFilme.value = resto
      aviso.value = `"${filme.titulo}" saiu dos seus favoritos.`
    } else {
      const { data } = await api.post('/favoritos/', { filme_id: filme.id })
      favoritosPorFilme.value = { ...favoritosPorFilme.value, [filme.id]: data.id }
      aviso.value = `"${filme.titulo}" foi para os seus favoritos.`
    }
  } catch (e) {
    erro.value = mensagemDeErro(e)
  } finally {
    const novo = new Set(ocupados.value)
    novo.delete(filme.id)
    ocupados.value = novo
  }
}

onMounted(carregar)
</script>

<template>
  <div>
    <section v-if="destaque" class="hero" aria-label="Filme em destaque">
      <div class="hero-fundo" :style="{ backgroundImage: `url('${destaque.imagem}')` }" aria-hidden="true"></div>
      <div class="container hero-grade">
        <div class="hero-texto">
          <span class="hero-rotulo">Em destaque</span>
          <h2 class="hero-titulo">{{ destaque.titulo }}</h2>
          <p class="hero-meta">
            <span class="hero-ano">{{ destaque.ano_lancamento }}</span>
            <span class="tag">{{ destaque.genero }}</span>
          </p>
          <p class="hero-sinopse">{{ destaque.sinopse }}</p>
          <div class="hero-acoes">
            <button type="button" class="botao botao-claro botao-grande" @click="irParaCatalogo">Ver catálogo</button>
            <button type="button" class="botao botao-translucido botao-grande" @click="detalhe = destaque">
              <span aria-hidden="true">ⓘ</span> Mais informações
            </button>
          </div>
        </div>
        <img class="hero-poster" :src="destaque.imagem" :alt="`Pôster de ${destaque.titulo}`" />
      </div>
    </section>

    <section id="catalogo" class="container catalogo" :class="{ 'catalogo-sobre-hero': destaque }">
      <div class="catalogo-cab">
        <h1 class="titulo-pagina">Catálogo</h1>
        <div class="busca">
          <svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" aria-hidden="true"><circle cx="7" cy="7" r="4.5" /><path d="M10.5 10.5L14 14" /></svg>
          <input v-model="busca" type="search" placeholder="Títulos, descrições..." aria-label="Buscar filme" />
        </div>
      </div>

      <div v-if="filmes.length" class="filtros" role="group" aria-label="Filtrar por gênero">
        <button
          v-for="genero in generos"
          :key="genero"
          type="button"
          class="chip"
          :class="{ 'chip-ativo': genero === generoAtivo }"
          :aria-pressed="genero === generoAtivo"
          @click="generoAtivo = genero"
        >
          {{ genero }}
        </button>
      </div>

      <p v-if="!estaLogado" class="aviso aviso-info">Faça login para favoritar filmes.</p>
      <p v-if="aviso" class="aviso aviso-sucesso" role="status">{{ aviso }}</p>
      <p v-if="erro && filmes.length" class="aviso aviso-erro" role="alert">{{ erro }}</p>

      <div v-if="erro && !filmes.length && !carregando" class="vazio">
        <p class="vazio-titulo" role="alert">{{ erro }}</p>
        <button type="button" class="botao botao-claro" @click="carregar">Tentar novamente</button>
      </div>

      <div v-if="carregando" class="linha" aria-busy="true" aria-label="Carregando filmes">
        <div class="linha-lista">
          <div v-for="n in 8" :key="n" class="skeleton"><i class="sk-poster"></i></div>
        </div>
      </div>
      <div v-else-if="!filmesVisiveis.length && !erro" class="vazio">
        <p class="vazio-titulo">{{ filmes.length ? 'Nenhum filme encontrado' : 'O catálogo está vazio' }}</p>
        <p v-if="!filmes.length">Cadastre filmes pelo Django Admin ou rode <code>python manage.py importar_filmes</code>.</p>
        <p v-else>{{ busca ? 'Tente outro nome ou limpe a busca.' : 'Nenhum filme neste gênero.' }}</p>
      </div>
    </section>

    <template v-if="!carregando && filmesVisiveis.length">
      <div v-if="modoLinhas" class="linhas">
        <LinhaFilmes v-for="linha in linhas" :key="linha.genero" :titulo="linha.genero">
          <FilmeCard
            v-for="filme in linha.itens"
            :key="filme.id"
            :filme="filme"
            :favorito="Boolean(favoritosPorFilme[filme.id])"
            :ocupado="ocupados.has(filme.id)"
            @alternar="alternarFavorito"
            @detalhes="detalhe = $event"
          />
        </LinhaFilmes>
      </div>

      <div v-else class="container">
        <div class="grade">
          <FilmeCard
            v-for="filme in filmesVisiveis"
            :key="filme.id"
            :filme="filme"
            :favorito="Boolean(favoritosPorFilme[filme.id])"
            :ocupado="ocupados.has(filme.id)"
            @alternar="alternarFavorito"
            @detalhes="detalhe = $event"
          />
        </div>
      </div>
    </template>

    <DetalhesModal
      v-if="detalhe"
      :filme="detalhe"
      :favorito="Boolean(favoritosPorFilme[detalhe.id])"
      :ocupado="ocupados.has(detalhe.id)"
      @fechar="detalhe = null"
      @alternar="alternarFavorito"
    />
  </div>
</template>
