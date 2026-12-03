import { test, expect } from '@playwright/test'

// Fluxo completo contra o backend de verdade (via proxy do Vite).
// Pré-requisito: backend rodando com `python manage.py seed_filmes` executado.
test('cadastro, login, favorito persistente e logout com backend real', async ({ page }) => {
  const sufixo = Date.now()
  const usuario = `aluno${sufixo}`
  const email = `${usuario}@teste.com`
  const senha = 'SenhaForte#2026'

  // Cadastro
  await page.goto('/cadastro')
  await page.getByLabel('Nome de usuário').fill(usuario)
  await page.getByLabel('E-mail').fill(email)
  await page.getByLabel('Senha', { exact: true }).fill(senha)
  await page.getByLabel('Confirmar senha').fill(senha)
  await page.getByRole('button', { name: 'Criar conta' }).click()
  await expect(page.getByText('Conta criada!')).toBeVisible()

  // Login (por e-mail)
  await page.getByLabel('Usuário ou e-mail').fill(email)
  await page.getByLabel('Senha').fill(senha)
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('heading', { name: 'Catálogo' })).toBeVisible()

  // Favoritar o primeiro filme do catálogo
  const botao = page.getByRole('button', { name: /^Favoritar / }).first()
  const rotulo = await botao.getAttribute('aria-label')
  const titulo = rotulo.replace('Favoritar ', '')
  await botao.click()
  await expect(page.getByRole('button', { name: `Remover ${titulo} dos favoritos` })).toBeVisible()

  // O favorito continua salvo após recarregar a página
  await page.reload()
  await expect(page.getByRole('button', { name: `Remover ${titulo} dos favoritos` })).toBeVisible()

  // Logout e novo login: o favorito continua no banco
  await page.getByRole('button', { name: 'Sair' }).click()
  await expect(page).toHaveURL(/\/login/)
  await page.getByLabel('Usuário ou e-mail').fill(usuario)
  await page.getByLabel('Senha').fill(senha)
  await page.getByRole('button', { name: 'Entrar' }).click()
  await page.getByRole('link', { name: 'Favoritos' }).click()
  await expect(page.getByRole('heading', { name: titulo })).toBeVisible()

  // Remoção
  await page.getByRole('button', { name: `Remover ${titulo} dos favoritos` }).click()
  await expect(page.getByText('Você ainda não favoritou nenhum filme.')).toBeVisible()
})

test('senha incorreta é recusada pelo backend real', async ({ page }) => {
  await page.goto('/login')
  await page.getByLabel('Usuário ou e-mail').fill('usuario-que-nao-existe')
  await page.getByLabel('Senha').fill('qualquer-senha')
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('alert')).toContainText('Usuário ou senha inválidos.')
})
