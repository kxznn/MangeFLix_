import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || '/api',
})

// Envia o token JWT em toda requisição autenticada.
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('access')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

// Token expirado ou inválido: limpa a sessão e volta para o login.
api.interceptors.response.use(
  (resposta) => resposta,
  (erro) => {
    const url = erro.config?.url ?? ''
    const rotaPublica = url.includes('/login/') || url.includes('/cadastro/')
    if (erro.response?.status === 401 && !rotaPublica) {
      localStorage.clear()
      window.location.href = '/login'
    }
    return Promise.reject(erro)
  },
)

// Transforma a resposta de erro da API em uma frase para o usuário.
export function mensagemDeErro(erro, padrao = 'Algo deu errado. Tente novamente.') {
  const dados = erro.response?.data
  if (!erro.response) return 'Não foi possível conectar ao servidor.'
  if (dados?.detail) return dados.detail
  if (dados && typeof dados === 'object') {
    const primeiro = Object.values(dados).flat()[0]
    if (typeof primeiro === 'string') return primeiro
  }
  return padrao
}

export default api
