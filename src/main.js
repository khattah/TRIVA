import { createApp } from 'vue'
import './style.css'
import App from './App.vue'
import router from './router'
import { completeAuthCallback } from './lib/backend'

async function startApp() {
  try {
    await completeAuthCallback()
  } catch {
    // The user can still load the app and request a fresh recovery link.
  }

  createApp(App)
    .use(router)
    .mount('#app')
}

startApp()
