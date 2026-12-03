<script setup>
import { ref } from 'vue'

defineProps({ titulo: { type: String, required: true } })
const lista = ref(null)

function rolar(direcao) {
  const el = lista.value
  if (el) el.scrollBy({ left: direcao * el.clientWidth * 0.85, behavior: 'smooth' })
}
</script>

<template>
  <section class="linha">
    <h2 class="linha-titulo">{{ titulo }}</h2>
    <div class="linha-corpo">
      <button type="button" class="linha-seta linha-seta-esq" :aria-label="`Rolar ${titulo} para a esquerda`" @click="rolar(-1)">‹</button>
      <div ref="lista" class="linha-lista"><slot /></div>
      <button type="button" class="linha-seta linha-seta-dir" :aria-label="`Rolar ${titulo} para a direita`" @click="rolar(1)">›</button>
    </div>
  </section>
</template>
