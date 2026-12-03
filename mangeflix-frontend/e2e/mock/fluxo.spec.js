import { test, expect } from '@playwright/test'

// Testes de ponta a ponta no navegador. A API é simulada (mock), então
// não é preciso subir o backend para rodá-los.
const IMAGEM = 'data:image/gif;base64,R0lGODlhAQABAAAAACw='
const filmes = [
  { id: 1, titulo: 'Além das Estrelas', sinopse: 'Uma jornada épica.', genero: 'Ficção', ano_lancamento: 2025, imagem: IMAGEM },
  { id: 2, titulo: 'Velocidade Máxima', sinopse: 'Uma última corrida.', genero: 'Ação', ano_lancamento: 2024, imagem: IMAGEM },
]

async function simularApi(page, { loginValido = true } = {}) {
  const favoritos = []
  let proximoId = 1

  await page.route('**/api/**', async (route) => {
    const req = route.request()
    const { pathname } = new URL(req.url())
    const metodo = req.method()
    const responder = (corpo, status = 200) =>
      route.fulfill({ status, contentType: 'application/json', body: JSON.stringify(corpo) })

    if (pathname === '/api/cadastro/') return responder({ nome: 'ana' }, 201)
    if (pathname === '/api/login/') {
      if (!loginValido) return responder({ detail: 'Usuário ou senha inválidos.' }, 401)
      return responder({ access: 'token-falso', refresh: 'x', usuario: { id: 1, nome: 'ana', email: 'ana@teste.com' } })
    }
    if (pathname === '/api/filmes/') return responder(filmes)
    if (pathname === '/api/favoritos/' && metodo === 'GET') return responder(favoritos)
    if (pathname === '/api/favoritos/' && metodo === 'POST') {
      const { filme_id } = req.postDataJSON()
      const favorito = { id: proximoId++, filme: filmes.find((f) => f.id === filme_id) }
      favoritos.push(favorito)
      return responder(favorito, 201)
    }
    if (pathname.startsWith('/api/favoritos/') && metodo === 'DELETE') {
      const id = Number(pathname.split('/')[3])
      favoritos.splice(favoritos.findIndex((f) => f.id === id), 1)
      return route.fulfill({ status: 204 })
    }
    return responder({ detail: 'Não encontrado.' }, 404)
  })
}

test('cadastro, login, favoritar, remover e logout', async ({ page }) => {
  await simularApi(page)

  // A página inicial é pública e mostra o catálogo.
  await page.goto('/')
  await expect(page.getByRole('heading', { name: 'Catálogo' })).toBeVisible()

  await page.getByRole('link', { name: 'Criar conta' }).click()
  await page.getByLabel('Nome de usuário').fill('ana')
  await page.getByLabel('E-mail').fill('ana@teste.com')
  await page.getByLabel('Senha', { exact: true }).fill('SenhaForte#2026')
  await page.getByLabel('Confirmar senha').fill('SenhaForte#2026')
  await page.getByRole('button', { name: 'Criar conta' }).click()
  await expect(page.getByText('Conta criada!')).toBeVisible()

  await page.getByLabel('Usuário ou e-mail').fill('ana')
  await page.getByLabel('Senha').fill('SenhaForte#2026')
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('heading', { name: 'Catálogo' })).toBeVisible()

  await page.getByRole('button', { name: 'Favoritar Além das Estrelas' }).click()
  await expect(page.getByRole('button', { name: 'Remover Além das Estrelas dos favoritos' })).toBeVisible()

  await page.getByRole('link', { name: 'Favoritos' }).click()
  await expect(page.getByRole('heading', { name: 'Além das Estrelas' })).toBeVisible()

  await page.getByRole('button', { name: 'Remover Além das Estrelas dos favoritos' }).click()
  await expect(page.getByText('Você ainda não favoritou nenhum filme.')).toBeVisible()

  await page.getByRole('button', { name: 'Sair' }).click()
  await expect(page).toHaveURL(/\/login/)
})

test('login com credenciais inválidas mostra mensagem de erro', async ({ page }) => {
  await simularApi(page, { loginValido: false })
  await page.goto('/login')
  await page.getByLabel('Usuário ou e-mail').fill('ana')
  await page.getByLabel('Senha').fill('errada')
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('alert')).toContainText('Usuário ou senha inválidos.')
})

test('rotas protegidas redirecionam visitantes para o login', async ({ page }) => {
  await page.goto('/favoritos')
  await expect(page).toHaveURL(/\/login/)
})

test('visitante que tenta favoritar é levado ao login', async ({ page }) => {
  await simularApi(page)
  await page.goto('/')
  await page.getByRole('button', { name: 'Favoritar Além das Estrelas' }).click()
  await expect(page).toHaveURL(/\/login/)
})
