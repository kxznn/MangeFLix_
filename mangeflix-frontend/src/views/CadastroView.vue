<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { cadastrar } from '../services/auth'
import { mensagemDeErro } from '../services/api'
import AuthLayout from '../components/AuthLayout.vue'

const router = useRouter()

const form = reactive({ nome: '', email: '', senha: '', confirmar_senha: '' })
const erro = ref('')
const carregando = ref(false)

function validar() {
  if (!form.nome.trim() || !form.email.trim() || !form.senha || !form.confirmar_senha) {
    return 'Preencha todos os campos.'
  }
  if (!/^\S+@\S+\.\S+$/.test(form.email)) return 'Informe um e-mail válido.'
  if (form.senha.length < 8) return 'A senha precisa ter pelo menos 8 caracteres.'
  if (form.senha !== form.confirmar_senha) return 'As senhas não coincidem.'
  return ''
}

async function enviar() {
  erro.value = validar()
  if (erro.value) return
  carregando.value = true
  try {
    await cadastrar({ ...form, nome: form.nome.trim(), email: form.email.trim() })
    router.push({ name: 'login', query: { cadastro: 'ok' } })
  } catch (e) {
    erro.value = mensagemDeErro(e)
  } finally {
    carregando.value = false
  }
}
</script>

<template>
  <AuthLayout>
    <h1 class="auth-titulo">Crie sua conta</h1>
    <p class="auth-subtitulo">Leva menos de um minuto para guardar seus filmes favoritos.</p>

    <p v-if="erro" class="aviso aviso-erro" role="alert">{{ erro }}</p>

    <form class="form" novalidate @submit.prevent="enviar">
      <label for="nome">Nome de usuário</label>
      <input id="nome" v-model="form.nome" type="text" autocomplete="username" />

      <label for="email">E-mail</label>
      <input id="email" v-model="form.email" type="email" autocomplete="email" />

      <label for="senha">Senha</label>
      <input id="senha" v-model="form.senha" type="password" autocomplete="new-password" />

      <label for="confirmar">Confirmar senha</label>
      <input id="confirmar" v-model="form.confirmar_senha" type="password" autocomplete="new-password" />

      <button class="botao botao-principal" type="submit" :disabled="carregando">
        {{ carregando ? 'Criando conta...' : 'Criar conta' }}
      </button>
    </form>

    <p class="auth-rodape">Já tem conta? <router-link to="/login">Entrar</router-link></p>
  </AuthLayout>
</template>
