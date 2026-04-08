<template>
  <router-view />
</template>

<script setup>
</script>

<style>
:root {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --bg: #f5f6fb;
  --text: #0f172a;
  --muted: #6b7280;
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

#app {
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Helvetica Neue', Arial, sans-serif;
  background: radial-gradient(circle at 15% 20%, rgba(79, 70, 229, 0.08), transparent 30%),
    radial-gradient(circle at 85% 10%, rgba(124, 58, 237, 0.08), transparent 26%),
    linear-gradient(180deg, #f8fafc 0%, #eef2f7 100%);
  color: var(--text);
  min-height: 100vh;
}

/* 全局滚动条美化 */
::-webkit-scrollbar {
  width: 10px;
  height: 10px;
}
::-webkit-scrollbar-thumb {
  background: linear-gradient(180deg, rgba(79, 70, 229, 0.5), rgba(124, 58, 237, 0.5));
  border-radius: 999px;
}
::-webkit-scrollbar-track {
  background: transparent;
}
</style>
