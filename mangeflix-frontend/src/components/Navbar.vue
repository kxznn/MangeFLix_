<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { estaLogado, sair, usuarioAtual } from '../services/auth'

const router = useRouter()
const inicial = computed(() => (usuarioAtual.value?.nome ?? '?').charAt(0))
const rolou = ref(false)

function aoRolar() {
  rolou.value = window.scrollY > 20
}

onMounted(() => {
  aoRolar()
  window.addEventListener('scroll', aoRolar, { passive: true })
})
onUnmounted(() => window.removeEventListener('scroll', aoRolar))

function fazerLogout() {
  sair()
  router.push({ name: 'login' })
}
</script>

<template>
  <header class="navbar" :class="{ 'navbar-solida': rolou }">
    <div class="navbar-interno">
      <router-link to="/" class="logo">Mange<span>Flix</span></router-link>
      <nav class="navbar-links" aria-label="Principal">
        <router-link to="/">Catálogo</router-link>
        <router-link v-if="estaLogado" to="/favoritos">Favoritos</router-link>
      </nav>
      <div class="navbar-usuario">
        <template v-if="estaLogado">
          <span v-if="usuarioAtual" class="navbar-nome">{{ usuarioAtual.nome }}</span>
          <span v-if="usuarioAtual" class="avatar" aria-hidden="true">{{ inicial }}</span>
          <button class="botao botao-translucido" type="button" @click="fazerLogout">Sair</button>
        </template>
        <template v-else>
          <router-link class="botao botao-translucido" to="/login">Entrar</router-link>
          <router-link class="botao botao-principal" to="/cadastro">Criar conta</router-link>
        </template>
      </div>
    </div>
  </header>
</template>
