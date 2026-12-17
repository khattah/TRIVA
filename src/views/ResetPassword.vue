<script setup>
import { ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import { getCurrentUser, updatePassword } from '../lib/backend'

const router = useRouter()
const password = ref('')
const confirmation = ref('')
const loading = ref(false)
const error = ref('')
const message = ref('')

async function submit() {
  error.value = ''
  message.value = ''
  if (password.value.length < 8) {
    error.value = 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.'
    return
  }
  if (password.value !== confirmation.value) {
    error.value = 'كلمتا المرور غير متطابقتين.'
    return
  }
  loading.value = true
  try {
    const user = await getCurrentUser()
    if (!user) throw new Error('رابط الاستعادة غير صالح أو انتهت صلاحيته. اطلب رابطاً جديداً.')
    await updatePassword(password.value)
    message.value = 'تم تحديث كلمة المرور. يمكنك الآن تسجيل الدخول.'
    setTimeout(() => router.replace('/sign-in'), 900)
  } catch (err) {
    error.value = err.message || 'تعذر تحديث كلمة المرور.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main class="auth-page" dir="rtl">
    <header><RouterLink to="/" class="brand">TRIVA</RouterLink><RouterLink to="/sign-in">تسجيل الدخول</RouterLink></header>
    <section class="card">
      <span class="eyebrow">أمان الحساب</span>
      <h1>اختر كلمة مرور جديدة</h1>
      <p>استخدم كلمة مرور قوية لا تقل عن 8 أحرف.</p>
      <form @submit.prevent="submit">
        <label for="password">كلمة المرور الجديدة</label>
        <input id="password" v-model="password" type="password" autocomplete="new-password" minlength="8" required>
        <label for="confirmation">تأكيد كلمة المرور</label>
        <input id="confirmation" v-model="confirmation" type="password" autocomplete="new-password" minlength="8" required>
        <button type="submit" :disabled="loading">{{ loading ? 'جارٍ التحديث…' : 'تحديث كلمة المرور' }}</button>
      </form>
      <p v-if="error" class="message error" role="alert">{{ error }}</p>
      <p v-if="message" class="message success" role="status">{{ message }}</p>
      <RouterLink class="back" to="/sign-in">العودة إلى تسجيل الدخول</RouterLink>
    </section>
  </main>
</template>

<style scoped>
.auth-page{min-height:100vh;background:#f5f6fa;color:#17243b}
header{height:76px;padding:0 7%;display:flex;justify-content:space-between;align-items:center;background:#fff}
header a{color:#25334c;font-size:13px;font-weight:800}.brand{font-size:26px;letter-spacing:2px;color:#e87924}
.card{width:min(480px,92%);margin:70px auto;padding:32px;background:#fff;border:1px solid #e6eaf0;border-radius:16px}
.eyebrow{color:#e87924;font-size:12px;font-weight:900}.card h1{font-size:25px;margin:10px 0}.card>p{color:#718096;font-size:13px;line-height:1.9}
label{display:block;margin:20px 0 8px;font-size:13px;font-weight:800}
input{width:100%;padding:13px;border:1px solid #dce2eb;border-radius:8px;font:inherit}
button{width:100%;margin-top:17px;padding:13px;border:0;border-radius:8px;background:#17243b;color:#fff;font:inherit;font-weight:900;cursor:pointer}
button:disabled{opacity:.6}.message{margin-top:15px;padding:12px;border-radius:8px;font-size:12px;line-height:1.8}
.error{background:#fff0ef;color:#a12e27}.success{background:#edf8f1;color:#21613c}
.back{display:block;margin-top:22px;text-align:center;color:#a27335;font-size:12px;font-weight:800}
</style>
