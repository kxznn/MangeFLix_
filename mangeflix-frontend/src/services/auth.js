import { computed, reactive } from 'vue'
import api from './api'

const sessao = reactive({
  access: localStorage.getItem('access'),
  usuario: JSON.parse(localStorage.getItem('usuario') || 'null'),
})

export const estaLogado = computed(() => Boolean(sessao.access))
export const usuarioAtual = computed(() => sessao.usuario)

export async function cadastrar(dados) {
  await api.post('/cadastro/', dados)
}

export async function entrar(login, senha) {
  const { data } = await api.post('/login/', { login, senha })
  sessao.access = data.access
  sessao.usuario = data.usuario
  localStorage.setItem('access', data.access)
  localStorage.setItem('usuario', JSON.stringify(data.usuario))
}

export function sair() {
  sessao.access = null
  sessao.usuario = null
  localStorage.clear()
}
