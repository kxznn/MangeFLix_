<script setup>
defineProps({
  filme: { type: Object, required: true },
  favorito: { type: Boolean, default: false },
  ocupado: { type: Boolean, default: false },
  mostrarSinopse: { type: Boolean, default: true },
})
defineEmits(['alternar', 'detalhes'])
</script>

<template>
  <article class="card" :class="{ 'card-favorito': favorito }">
    <button type="button" class="card-abrir" :aria-label="`Detalhes de ${filme.titulo}`" @click="$emit('detalhes', filme)">
      <img class="card-poster" :src="filme.imagem" :alt="`Pôster de ${filme.titulo}`" loading="lazy" />
    </button>

    <div class="card-sobre">
      <h3 class="card-titulo">{{ filme.titulo }}</h3>
      <div class="card-extra">
        <p class="card-meta"><span class="card-ano">{{ filme.ano_lancamento }}</span> {{ filme.genero }}</p>
        <p v-if="mostrarSinopse" class="card-sinopse">{{ filme.sinopse }}</p>
      </div>
    </div>

    <button
      type="button"
      class="card-coracao"
      :class="{ 'card-coracao-ativo': favorito }"
      :aria-pressed="favorito"
      :aria-label="favorito ? `Remover ${filme.titulo} dos favoritos` : `Favoritar ${filme.titulo}`"
      :title="favorito ? 'Remover dos favoritos' : 'Favoritar'"
      :disabled="ocupado"
      @click="$emit('alternar', filme)"
    >
      <span aria-hidden="true">{{ favorito ? '♥' : '♡' }}</span>
    </button>
  </article>
</template>
