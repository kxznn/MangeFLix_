<template>
  <div class="auth-fundo">
    <div class="auth-mosaico" aria-hidden="true"><i v-for="n in 24" :key="n"></i></div>
    <section class="auth">
      <slot />
    </section>
  </div>
</template>
