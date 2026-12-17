
<script setup>
import { ref } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { isBackendConfigured, signIn as authenticate } from '../lib/backend'

const email = ref('')
const password = ref('')
const showPassword = ref(false)
const route = useRoute()
const router = useRouter()
const loading = ref(false)
const error = ref('')
const message = ref('')

async function signIn() {
  error.value = ''
  message.value = ''
  if (!isBackendConfigured()) {
    error.value = 'خدمة الحسابات غير مهيأة بعد. يرجى التواصل مع إدارة TRIVA.'
    return
  }

  loading.value = true
  try {
    await authenticate(email.value.trim(), password.value)
    const redirect = typeof route.query.redirect === 'string' && route.query.redirect.startsWith('/')
      ? route.query.redirect
      : '/dashboard'
    await router.replace(redirect)
  } catch (err) {
    error.value = err.message || 'تعذر تسجيل الدخول. تحقق من البيانات وحاول مجدداً.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main class="login-page" dir="rtl">

    <!-- Header -->
    <header class="login-header">
      <RouterLink to="/" class="logo">
        TRI<span>VA</span>
      </RouterLink>

      <RouterLink to="/" class="home-link">
        العودة إلى الرئيسية
      </RouterLink>
    </header>

    <!-- Login Content -->
    <section class="login-container">

      <!-- Welcome Side -->
      <div class="login-intro">
        <span class="intro-label">مرحباً بك في TRIVA</span>

        <h1>
          اختياراتك الذكية،
          <span>تبدأ من هنا.</span>
        </h1>

        <p>
          سجّل الدخول إلى حسابك لمراجعة طلبات شراء هاتفك،
          وعروض الأسعار وسجلات الطلبات والمدفوعات.
        </p>

        <div class="intro-benefits">
          <div>
            <span class="benefit-icon">✓</span>
            <span>متابعة تفاصيل اشتراكك</span>
          </div>

          <div>
            <span class="benefit-icon">✓</span>
            <span>مراجعة المدفوعات والأقساط</span>
          </div>

          <div>
            <span class="benefit-icon">✓</span>
            <span>متابعة طلبات الشراء وعروض الأسعار</span>
          </div>
        </div>

        <div class="intro-decoration">
          <span>TRIVA</span>
          <small>Smart Choices. Clear Offers.</small>
        </div>
      </div>

      <!-- Login Form -->
      <div class="login-form-side">
        <div class="login-card">

          <div class="card-logo">
            <span>TRI</span><strong>VA</strong>
          </div>

          <div class="form-heading">
            <h2>مرحباً بعودتك</h2>
            <p>أدخل بيانات حسابك لتسجيل الدخول</p>
          </div>

          <form @submit.prevent="signIn">

            <div class="form-group">
              <label for="email">البريد الإلكتروني</label>

              <input
                id="email"
                v-model="email"
                type="email"
                placeholder="example@email.com"
                autocomplete="email"
                required
              />
            </div>

            <div class="form-group">
              <label for="password">كلمة المرور</label>

              <div class="password-wrapper">
                <input
                  id="password"
                  v-model="password"
                  :type="showPassword ? 'text' : 'password'"
                  placeholder="أدخل كلمة المرور"
                  autocomplete="current-password"
                  required
                />

                <button
                  type="button"
                  class="show-password"
                  @click="showPassword = !showPassword"
                >
                  {{ showPassword ? 'إخفاء' : 'إظهار' }}
                </button>
              </div>
            </div>

            <RouterLink to="/forgot-password" class="forgot-link">
              نسيت كلمة المرور؟
            </RouterLink>

            <button type="submit" class="login-button" :disabled="loading">
              {{ loading ? 'جارٍ تسجيل الدخول…' : 'تسجيل الدخول' }}
              <span>←</span>
            </button>
            <p v-if="error" class="form-message error" role="alert">{{ error }}</p>
            <p v-if="message" class="form-message success" role="status">{{ message }}</p>

          </form>

          <div class="login-divider">
            <span></span>
            <small>TRIVA MEMBERS</small>
            <span></span>
          </div>

          <p class="security-note">
            <span>🔒</span>
            تتم إدارة تسجيل الدخول عبر خدمة حسابات آمنة، وتُحمى بيانات العضو بسياسات صلاحيات قاعدة البيانات.
          </p>
          <p class="signup-prompt">
            ليس لديك حساب؟ <RouterLink to="/register">إنشاء حساب جديد</RouterLink>
          </p>

          <RouterLink to="/" class="back-link">
            العودة إلى الصفحة الرئيسية
          </RouterLink>

        </div>
      </div>

    </section>

    <footer class="login-footer">
      © {{ new Date().getFullYear() }} TRIVA. جميع الحقوق محفوظة.
    </footer>

  </main>
</template>

<style scoped>
.login-page {
  min-height: 100vh;
  background: #f5f6fa;
  color: #14213b;
  font-family: inherit;
  display: flex;
  flex-direction: column;
}

.login-header {
  height: 85px;
  padding: 0 7%;
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: white;
  border-bottom: 1px solid #eceef3;
}

.logo {
  font-size: 30px;
  font-weight: 900;
  color: #14213b;
  text-decoration: none;
  letter-spacing: 1px;
}

.logo span {
  color: #c4a05a;
}

.home-link {
  color: #14213b;
  text-decoration: none;
  font-size: 14px;
  font-weight: 600;
}

.home-link:hover,
.back-link:hover {
  color: #c4a05a;
}

.login-container {
  width: min(1150px, 90%);
  margin: auto;
  padding: 55px 0;
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  gap: 65px;
}

.login-intro {
  padding: 30px 0;
}

.intro-label {
  display: inline-block;
  padding: 10px 18px;
  border-radius: 30px;
  background: #f0e9da;
  color: #a88645;
  font-size: 13px;
  font-weight: 700;
}

.login-intro h1 {
  margin: 25px 0 18px;
  font-size: clamp(32px, 4vw, 48px);
  line-height: 1.5;
  font-weight: 900;
}

.login-intro h1 span {
  display: block;
  color: #bd9a54;
}

.login-intro > p {
  color: #778195;
  font-size: 16px;
  line-height: 2;
  max-width: 470px;
}

.intro-benefits {
  display: grid;
  gap: 20px;
  margin-top: 35px;
}

.intro-benefits div {
  display: flex;
  align-items: center;
  gap: 13px;
  font-size: 14px;
  font-weight: 600;
}

.benefit-icon {
  width: 27px;
  height: 27px;
  display: grid;
  place-items: center;
  border-radius: 50%;
  background: #eee5d3;
  color: #a88645;
  font-weight: 900;
}

.intro-decoration {
  margin-top: 55px;
  padding-top: 25px;
  border-top: 1px solid #e3e6ed;
  display: flex;
  flex-direction: column;
  gap: 7px;
}

.intro-decoration span {
  color: #c1a05f;
  font-size: 23px;
  font-weight: 900;
  letter-spacing: 5px;
}

.intro-decoration small {
  color: #9299a7;
  font-size: 12px;
  direction: ltr;
  text-align: right;
}

.login-form-side {
  display: flex;
  justify-content: center;
}

.login-card {
  width: 100%;
  max-width: 460px;
  padding: 42px;
  background: white;
  border: 1px solid #eceef3;
  border-radius: 18px;
  box-shadow: 0 15px 50px #17243b12;
}

.card-logo {
  text-align: center;
  font-size: 27px;
  font-weight: 900;
  letter-spacing: 2px;
  color: #14213b;
}

.card-logo strong {
  color: #c4a05a;
}

.form-heading {
  text-align: center;
  margin: 28px 0 32px;
}

.form-heading h2 {
  font-size: 25px;
  margin-bottom: 10px;
}

.form-heading p {
  color: #8991a0;
  font-size: 14px;
}

.form-group {
  margin-bottom: 23px;
}

.form-group label {
  display: block;
  margin-bottom: 10px;
  font-size: 14px;
  font-weight: 700;
}

.form-group input {
  width: 100%;
  height: 53px;
  padding: 0 15px;
  border: 1px solid #e0e4eb;
  border-radius: 9px;
  background: #fafbfc;
  color: #14213b;
  font-family: inherit;
  font-size: 14px;
  outline: none;
  transition: border-color 0.2s, box-shadow 0.2s;
}

.form-group input:focus {
  border-color: #c4a05a;
  box-shadow: 0 0 0 3px #c4a05a20;
}

.password-wrapper {
  position: relative;
}

.password-wrapper input {
  padding-left: 65px;
}

.show-password {
  position: absolute;
  left: 13px;
  top: 50%;
  transform: translateY(-50%);
  border: none;
  background: transparent;
  color: #a4864d;
  font-family: inherit;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
}

.login-button {
  width: 100%;
  height: 55px;
  margin-top: 10px;
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 12px;
  border: none;
  border-radius: 9px;
  background: #14213b;
  color: white;
  font-family: inherit;
  font-size: 15px;
  font-weight: 700;
  cursor: pointer;
  transition: background 0.2s, transform 0.2s;
}

.login-button:hover {
  background: #c09b53;
  transform: translateY(-2px);
}
.login-button:disabled { opacity: .65; cursor: wait; transform: none; }
.form-message { margin-top: 14px; padding: 11px 12px; border-radius: 8px; font-size: 12px; line-height: 1.7; }
.form-message.error { background: #fff0ef; color: #a12e27; }
.form-message.success { background: #edf8f1; color: #21613c; }
.signup-prompt { margin-top: 15px; text-align: center; color: #768196; font-size: 12px; }
.signup-prompt a { color: #a4864d; font-weight: 800; }
.forgot-link { display: block; margin: -10px 0 15px; text-align: left; color: #a4864d; font-size: 12px; font-weight: 800; }

.login-divider {
  display: flex;
  align-items: center;
  gap: 13px;
  margin: 30px 0 20px;
}

.login-divider span {
  flex: 1;
  height: 1px;
  background: #eceef3;
}

.login-divider small {
  color: #a3aab6;
  font-size: 10px;
  letter-spacing: 2px;
  direction: ltr;
}

.security-note {
  text-align: center;
  color: #8991a0;
  font-size: 12px;
}

.back-link {
  display: block;
  margin-top: 25px;
  text-align: center;
  color: #14213b;
  font-size: 13px;
  font-weight: 600;
  text-decoration: none;
}

.login-footer {
  padding: 20px;
  text-align: center;
  color: #9299a7;
  font-size: 12px;
}

@media (max-width: 800px) {
  .login-container {
    grid-template-columns: 1fr;
    gap: 25px;
    padding: 35px 0;
  }

  .login-intro {
    text-align: center;
  }

  .login-intro > p {
    margin: auto;
  }

  .intro-benefits {
    width: fit-content;
    margin: 30px auto;
    text-align: right;
  }

  .intro-decoration {
    display: none;
  }
}

@media (max-width: 480px) {
  .login-header {
    height: 70px;
    padding: 0 5%;
  }

  .login-card {
    padding: 28px 22px;
  }

  .login-intro h1 {
    font-size: 30px;
  }

  .login-container {
    width: 92%;
  }
}
</style>
