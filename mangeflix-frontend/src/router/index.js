import { createRouter, createWebHistory } from 'vue-router'
import { estaLogado } from '../services/auth'
import LoginView from '../views/LoginView.vue'
import CadastroView from '../views/CadastroView.vue'
import FilmesView from '../views/FilmesView.vue'
import FavoritosView from '../views/FavoritosView.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    // Página inicial pública: destaque + catálogo.
    { path: '/', name: 'filmes', component: FilmesView, alias: '/filmes' },
    { path: '/login', name: 'login', component: LoginView, meta: { soVisitante: true } },
    { path: '/cadastro', name: 'cadastro', component: CadastroView, meta: { soVisitante: true } },
    { path: '/favoritos', name: 'favoritos', component: FavoritosView, meta: { requerLogin: true } },
    { path: '/:qualquer(.*)*', redirect: { name: 'filmes' } },
  ],
})

router.beforeEach((destino) => {
  if (destino.meta.requerLogin && !estaLogado.value) {
    return { name: 'login', query: { redirect: destino.fullPath } }
  }
  if (destino.meta.soVisitante && estaLogado.value) return { name: 'filmes' }
})

export default router
