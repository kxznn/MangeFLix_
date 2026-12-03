<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { entrar } from '../services/auth'
import { mensagemDeErro } from '../services/api'
import AuthLayout from '../components/AuthLayout.vue'

const route = useRoute()
const router = useRouter()

const login = ref('')
const senha = ref('')
const erro = ref('')
const carregando = ref(false)

async function enviar() {
  erro.value = ''
  if (!login.value.trim() || !senha.value) {
    erro.value = 'Preencha o usuário (ou e-mail) e a senha.'
    return
  }
  carregando.value = true
  try {
    await entrar(login.value.trim(), senha.value)
    // Volta para a página de onde o usuário veio (apenas caminhos internos).
    const volta = route.query.redirect
    const seguro = typeof volta === 'string' && volta.startsWith('/') && !volta.startsWith('//')
    router.push(seguro ? volta : { name: 'filmes' })
  } catch (e) {
    erro.value = mensagemDeErro(e)
  } finally {
    carregando.value = false
  }
}
</script>

<template>
  <AuthLayout>
    <h1 class="auth-titulo">Bem-vindo de volta</h1>
    <p class="auth-subtitulo">Entre para ver o catálogo e montar sua lista de favoritos.</p>

    <p v-if="route.query.cadastro === 'ok'" class="aviso aviso-sucesso" role="status">
      Conta criada! Entre com seus dados.
    </p>
    <p v-if="route.query.redirect" class="aviso aviso-info" role="status">
      Entre na sua conta para continuar.
    </p>
    <p v-if="erro" class="aviso aviso-erro" role="alert">{{ erro }}</p>

    <form class="form" novalidate @submit.prevent="enviar">
      <label for="login">Usuário ou e-mail</label>
      <input id="login" v-model="login" type="text" autocomplete="username" />

      <label for="senha">Senha</label>
      <input id="senha" v-model="senha" type="password" autocomplete="current-password" />

      <button class="botao botao-principal" type="submit" :disabled="carregando">
        {{ carregando ? 'Entrando...' : 'Entrar' }}
      </button>
    </form>

    <p class="auth-rodape">Ainda não tem conta? <router-link to="/cadastro">Criar conta</router-link></p>
  </AuthLayout>
</template>
