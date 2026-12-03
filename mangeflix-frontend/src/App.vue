<script setup>
import Navbar from './components/Navbar.vue'
import Rodape from './components/Rodape.vue'
</script>

<template>
  <Navbar />
  <main class="conteudo">
    <router-view />
  </main>
  <Rodape />
</template>
