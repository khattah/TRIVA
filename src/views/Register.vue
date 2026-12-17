
<script setup>
import { ref } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { isBackendConfigured, isLegalApproved, signUp } from '../lib/backend'

const route = useRoute()
const router = useRouter()
const selectedPlan = typeof route.query.plan === 'string' ? route.query.plan : ''
const selectedModel = typeof route.query.model === 'string' ? route.query.model : ''

const fullName = ref('')
const email = ref('')
const phone = ref('')
const password = ref('')
const confirmPassword = ref('')
const agreeTerms = ref(false)
const registrationOpen = isLegalApproved()
const loading = ref(false)
const error = ref('')
const message = ref('')

async function register() {
  error.value = ''
  message.value = ''
  if (!isLegalApproved()) {
    error.value = 'التسجيل العام مغلق مؤقتاً حتى اعتماد الشروط وسياسة الخصوصية والموافقة القانونية.'
    return
  }
  if (!isBackendConfigured()) {
    error.value = 'خدمة الحسابات غير مهيأة بعد. لم يتم إرسال أو حفظ بياناتك.'
    return
  }
  if (password.value !== confirmPassword.value) {
    error.value = 'كلمتا المرور غير متطابقتين.'
    return
  }
  if (!agreeTerms.value) {
    error.value = 'يرجى الموافقة على الشروط قبل المتابعة.'
    return
  }

  loading.value = true
  try {
    const result = await signUp({
      email: email.value.trim(),
      password: password.value,
      fullName: fullName.value.trim(),
      phone: phone.value.trim(),
    })
    if (result?.access_token) {
      await router.replace('/purchase-request')
    } else {
      message.value = 'تم إرسال طلب إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيد الحساب قبل تسجيل الدخول.'
    }
  } catch (err) {
    error.value = err.message || 'تعذر إنشاء الحساب. تحقق من البيانات وحاول مجدداً.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main class="register-page" dir="rtl">
    <header class="header">
      <RouterLink to="/" class="logo">TRI<span>VA</span></RouterLink>
      <RouterLink to="/" class="home-link">الرئيسية</RouterLink>
    </header>

    <section class="register-container">
      <div class="intro">
        <span class="eyebrow">انضم إلى TRIVA</span>
        <h1>ابدأ رحلتك <span>مع TRIVA</span></h1>
        <p>أنشئ حساباً آمناً لمتابعة طلبات شراء الأجهزة وعروض الأسعار والطلبات.</p>
      </div>

      <div class="register-card">
        <h2>إنشاء حساب جديد</h2>
        <div v-if="selectedPlan && selectedModel" class="selected-plan-note">
          الباقة المختارة: {{ selectedPlan }} — {{ selectedModel }}
        </div>
        <p class="subtitle">أدخل بياناتك لإنشاء حسابك</p>
        <p class="preview-note">
          سيُنشأ حسابك باستخدام خدمة المصادقة الآمنة. قد يُطلب منك تأكيد بريدك الإلكتروني قبل تسجيل الدخول.
        </p>
        <p v-if="!registrationOpen" class="preview-note closed-note" role="status">
          التسجيل العام غير مفتوح حالياً. يجب اعتماد الشروط وسياسة الخصوصية وإعداد قاعدة البيانات أولاً.
        </p>

        <form @submit.prevent="register">
          <label for="name">الاسم الكامل</label>
          <input
            id="name"
            v-model="fullName"
            type="text"
            placeholder="أدخل اسمك الكامل"
            autocomplete="name"
            required
          />

          <label for="email">البريد الإلكتروني</label>
          <input
            id="email"
            v-model="email"
            type="email"
            placeholder="example@email.com"
            autocomplete="email"
            required
          />

          <label for="phone">رقم الهاتف</label>
          <input
            id="phone"
            v-model="phone"
            type="tel"
            placeholder="أدخل رقم هاتفك"
            autocomplete="tel"
            required
          />

          <label for="password">كلمة المرور</label>
          <input
            id="password"
            v-model="password"
            type="password"
            placeholder="ثمانية أحرف على الأقل"
            minlength="8"
            autocomplete="new-password"
            required
          />

          <label for="confirm">تأكيد كلمة المرور</label>
          <input
            id="confirm"
            v-model="confirmPassword"
            type="password"
            placeholder="أعد إدخال كلمة المرور"
            minlength="8"
            autocomplete="new-password"
            required
          />

          <label class="terms">
            <input v-model="agreeTerms" type="checkbox" required />
            أوافق بعد الاطلاع على <RouterLink to="/terms-privacy" target="_blank">مسودة الشروط وسياسة الخصوصية</RouterLink>.
          </label>

          <button type="submit" class="register-button" :disabled="loading || !registrationOpen">
            {{ loading ? 'جارٍ إنشاء الحساب…' : registrationOpen ? 'إنشاء حساب' : 'التسجيل غير متاح حالياً' }}
          </button>
          <p v-if="error" class="form-message error" role="alert">{{ error }}</p>
          <p v-if="message" class="form-message success" role="status">{{ message }}</p>
        </form>

        <p class="login-link">
          لديك حساب بالفعل؟
          <RouterLink to="/sign-in">تسجيل الدخول</RouterLink>
        </p>
      </div>
    </section>

    <footer>
      © {{ new Date().getFullYear() }} TRIVA. جميع الحقوق محفوظة.
    </footer>
  </main>
</template>

<style scoped>
.register-page {
  min-height: 100vh;
  background: #f5f6fa;
  color: #14213b;
  font-family: inherit;
}

.header {
  height: 80px;
  padding: 0 7%;
  background: white;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.logo {
  color: #14213b;
  font-size: 30px;
  font-weight: 900;
  text-decoration: none;
}

.logo span,
.intro h1 span {
  color: #c4a05a;
}

.home-link {
  color: #14213b;
  text-decoration: none;
}

.register-container {
  width: min(570px, 92%);
  margin: 45px auto;
}

.intro {
  text-align: center;
  margin-bottom: 28px;
}

.eyebrow {
  color: #a88645;
  font-weight: 700;
}

.intro h1 {
  font-size: 32px;
  margin: 15px 0 8px;
}

.intro p,
.subtitle {
  color: #8991a0;
  line-height: 1.8;
}

.selected-plan-note {
  margin: 15px 0;
  padding: 12px 14px;
  border-radius: 9px;
  background: #fff5e9;
  color: #9a531f;
  font-size: 13px;
  font-weight: 800;
}
.preview-note {
  margin: 12px 0 18px;
  padding: 11px 13px;
  border-right: 3px solid #e87924;
  background: #fffaf4;
  color: #765633;
  font-size: 12px;
  line-height: 1.8;
}
.closed-note { border-right-color: #b7791f; background: #fff4dd; color: #80551a; }
.register-card {
  background: white;
  padding: 35px;
  border-radius: 16px;
  border: 1px solid #e8eaf0;
  box-shadow: 0 12px 40px #17243b10;
}

.register-card h2 {
  text-align: center;
  margin-bottom: 8px;
}

.subtitle {
  text-align: center;
  margin-bottom: 25px;
  font-size: 14px;
}

form > label:not(.terms) {
  display: block;
  margin: 17px 0 8px;
  font-size: 14px;
  font-weight: 700;
}

form > input {
  width: 100%;
  height: 49px;
  padding: 0 13px;
  border: 1px solid #e0e4eb;
  border-radius: 8px;
  background: #fafbfc;
  font-family: inherit;
  box-sizing: border-box;
}

form > input:focus {
  outline: 2px solid #c4a05a55;
  border-color: #c4a05a;
}

.terms {
  display: flex;
  align-items: center;
  gap: 9px;
  margin: 22px 0;
  color: #687387;
  font-size: 13px;
}

.terms input {
  accent-color: #c4a05a;
}

.register-button {
  width: 100%;
  height: 53px;
  border: none;
  border-radius: 8px;
  background: #14213b;
  color: white;
  font-family: inherit;
  font-size: 15px;
  font-weight: 700;
  cursor: pointer;
}

.register-button:hover {
  background: #c09b53;
}
.register-button:disabled { opacity: .65; cursor: wait; }
.form-message { margin-top: 14px; padding: 11px 12px; border-radius: 8px; font-size: 12px; line-height: 1.7; }
.form-message.error { background: #fff0ef; color: #a12e27; }
.form-message.success { background: #edf8f1; color: #21613c; }

.login-link {
  text-align: center;
  margin-top: 24px;
  color: #788397;
  font-size: 14px;
}

.login-link a {
  color: #a88645;
  font-weight: 700;
  text-decoration: none;
}

footer {
  text-align: center;
  padding: 20px;
  color: #9299a7;
  font-size: 12px;
}

@media (max-width: 500px) {
  .register-card {
    padding: 25px 20px;
  }
}
</style>
