# MangeFlix — Frontend (Vue 3 + Vite)

Interface web responsiva da MangeFlix: página inicial pública com destaque e catálogo, cadastro, login e favoritos (favoritar exige login).
Consome a API do repositório **mangeflix-backend**.

## Requisitos
- Node.js 20+
- Backend rodando em `http://localhost:8000` (veja o README do backend)

## Como executar
```bash
npm install
npm run dev          # http://localhost:5173
```
Em desenvolvimento, o Vite encaminha `/api` para `http://localhost:8000` (ver `vite.config.js`).
Em produção, defina `VITE_API_URL` com a URL pública da API (veja `.env.example`) e rode `npm run build`.

## Estrutura
```
src/
  views/        LoginView, CadastroView, FilmesView, FavoritosView
  components/   Navbar, FilmeCard
  services/     api.js (Axios + token JWT), auth.js (sessão)
  router/       Vue Router com guardas de rota
  styles.css    tokens de cor, tipografia e layout responsivo
e2e/            testes ponta a ponta (Playwright): mock/ e real/
```

## Testes end-to-end
```bash
npx playwright install chromium   # apenas na primeira vez
npm run test:e2e                  # API simulada (mock): não precisa do backend
npm run test:e2e:real             # API real: backend em localhost:8000 com `seed_filmes` executado
```
Os testes ficam em `e2e/mock/` e `e2e/real/`.

## Fluxo de branches
`dev` para desenvolvimento e `master` para produção. O CI (GitHub Actions) faz build e roda os testes em push e pull request.

## Deploy (CD)
O workflow `.github/workflows/ci.yml` publica no [Netlify](https://netlify.com) quando há push na `master` e os testes passam.
1. Crie um site no Netlify (pode ser vazio) e copie o *Site ID*.
2. Gere um *Personal access token* no Netlify.
3. No GitHub, em *Settings → Secrets and variables → Actions*, crie os secrets `NETLIFY_AUTH_TOKEN` e `NETLIFY_SITE_ID` e a variável `VITE_API_URL` (ex.: `https://sua-api.onrender.com/api`).
4. No backend, inclua a URL do site do Netlify em `CORS_ALLOWED_ORIGINS`.

O arquivo `netlify.toml` já configura o redirecionamento das rotas do Vue Router.

O job `e2e-real` do CI baixa o repositório `mangeflix-backend` (mesmo dono) para testar o fluxo completo; ele precisa ter esse nome.
