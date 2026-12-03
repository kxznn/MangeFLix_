<script setup>
import { onMounted, ref } from 'vue'
import api, { mensagemDeErro } from '../services/api'
import FilmeCard from '../components/FilmeCard.vue'

const favoritos = ref([])
const carregando = ref(true)
const erro = ref('')
const aviso = ref('')

async function carregar() {
  try {
    const { data } = await api.get('/favoritos/')
    favoritos.value = data
  } catch (e) {
    erro.value = mensagemDeErro(e, 'Não foi possível carregar seus favoritos.')
  } finally {
    carregando.value = false
  }
}

async function remover(favorito) {
  aviso.value = ''
  erro.value = ''
  try {
    await api.delete(`/favoritos/${favorito.id}/`)
    favoritos.value = favoritos.value.filter((f) => f.id !== favorito.id)
    aviso.value = `"${favorito.filme.titulo}" saiu dos seus favoritos.`
  } catch (e) {
    erro.value = mensagemDeErro(e)
  }
}

onMounted(carregar)
</script>

<template>
  <section class="container pagina-favoritos">
    <div class="pagina-cab">
      <div>
        <h1 class="titulo-pagina">Meus favoritos</h1>
        <p class="pagina-sub">Os filmes que você guardou para assistir depois.</p>
      </div>
      <span v-if="!carregando && favoritos.length" class="contador">{{ favoritos.length }} {{ favoritos.length === 1 ? 'filme' : 'filmes' }}</span>
    </div>

    <p v-if="aviso" class="aviso aviso-sucesso" role="status">{{ aviso }}</p>
    <p v-if="erro" class="aviso aviso-erro" role="alert">{{ erro }}</p>

    <div v-if="carregando" class="grade" aria-busy="true" aria-label="Carregando favoritos">
      <div v-for="n in 4" :key="n" class="skeleton">
        <i class="sk-poster"></i><i class="sk-linha"></i><i class="sk-linha curta"></i>
      </div>
    </div>

    <div v-else-if="!favoritos.length && !erro" class="vazio">
      <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" aria-hidden="true"><path d="M20 33S6 25 6 14.5A7.5 7.5 0 0 1 20 11a7.5 7.5 0 0 1 14 3.5C34 25 20 33 20 33z" /></svg>
      <p class="vazio-titulo">Sua lista está vazia</p>
      <p>Você ainda não favoritou nenhum filme.</p>
      <router-link class="botao botao-principal" to="/filmes">Ver catálogo</router-link>
    </div>

    <div class="grade">
      <FilmeCard
        v-for="favorito in favoritos"
        :key="favorito.id"
        :filme="favorito.filme"
        :favorito="true"
        :mostrar-sinopse="false"
        @alternar="remover(favorito)"
      />
    </div>
  </section>
</template>
