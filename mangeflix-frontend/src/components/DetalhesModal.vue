<script setup>
import { onMounted, onUnmounted, ref } from 'vue'

defineProps({
  filme: { type: Object, required: true },
  favorito: { type: Boolean, default: false },
  ocupado: { type: Boolean, default: false },
})
const emit = defineEmits(['fechar', 'alternar'])
const fechar = ref(null)

function aoTeclar(e) {
  if (e.key === 'Escape') emit('fechar')
}

onMounted(() => {
  window.addEventListener('keydown', aoTeclar)
  document.body.style.overflow = 'hidden'
  fechar.value?.focus()
})
onUnmounted(() => {
  window.removeEventListener('keydown', aoTeclar)
  document.body.style.overflow = ''
})
</script>

<template>
  <div class="modal-fundo" @click.self="emit('fechar')">
    <div class="modal" role="dialog" aria-modal="true" :aria-label="`Detalhes de ${filme.titulo}`">
      <button ref="fechar" type="button" class="modal-fechar" aria-label="Fechar detalhes" @click="emit('fechar')">✕</button>
      <div class="modal-capa" :style="{ backgroundImage: `url('${filme.imagem}')` }">
        <div class="modal-capa-sombra"></div>
        <div class="modal-capa-texto">
          <h2 class="modal-titulo">{{ filme.titulo }}</h2>
          <button
            type="button"
            class="botao"
            :class="favorito ? 'botao-translucido' : 'botao-claro'"
            :disabled="ocupado"
            @click="emit('alternar', filme)"
          >
            <span aria-hidden="true">{{ favorito ? '♥' : '♡' }}</span>
            {{ favorito ? 'Remover da lista' : 'Minha lista' }}
          </button>
        </div>
      </div>
      <div class="modal-corpo">
        <p class="modal-meta"><span class="modal-ano">{{ filme.ano_lancamento }}</span> <span class="tag">{{ filme.genero }}</span></p>
        <p class="modal-sinopse">{{ filme.sinopse }}</p>
      </div>
    </div>
  </div>
</template>
