
<script setup>
import { ref } from 'vue'
import { RouterLink } from 'vue-router'

const fullName = ref('')
const email = ref('')
const phone = ref('')
const password = ref('')
const confirmPassword = ref('')
const agreeTerms = ref(false)
const showPassword = ref(false)

function register() {
  if (password.value !== confirmPassword.value) {
    alert('كلمتا المرور غير متطابقتين.')
    return
  }

  alert('سيتم ربط إنشاء الحساب بنظام التسجيل في المرحلة القادمة.')
}
</script>

<template>
  <main class="register-page" dir="rtl">
    <header class="register-header">
      <RouterLink to="/" class="logo">TRI<span>VA</span></RouterLink>
      <RouterLink to="/" class="home-link">العودة إلى الرئيسية</RouterLink>
    </header>

    <section class="register-container">
      <div class="register-intro">
        <span class="intro-label">انضم إلى TRIVA</span>
        <h1>ابدأ رحلتك مع <span>TRIVA</span></h1>
        <p>
          أنشئ حسابك لمتابعة اشتراكك واختيار هاتفك
          ومراجعة تفاصيل الدفعات والدعوات.
        </p>
      </div>

      <div class="register-card">
        <div class="card-heading">
          <h2>إنشاء حساب جديد</h2>
          <p>أدخل بياناتك لإنشاء حساب TRIVA</p>
        </div>

        <form @submit.prevent="register">
          <div class="form-group">
            <label for="fullName">الاسم الكامل</label>
            <input
              id="fullName"
              v-model="fullName"
              type="text"
              placeholder="أدخل اسمك الكامل"
              autocomplete="name"
              required
            />
          </div>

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
            <label for="phone">رقم الهاتف</label>
            <input
              id="phone"
              v-model="phone"
              type="tel"
              placeholder="أدخل رقم هاتفك"
              autocomplete="tel"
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
                placeholder="أنشئ كلمة مرور"
                autocomplete="new-password"
                minlength="8"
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

          <div class="form-group">
            <label for="confirmPassword">تأكيد كلمة المرور</label>
            <input
              id="confirmPassword"
              v-model="confirmPassword"
              type="password"
              placeholder="أعد إدخال كلمة المرور"
              autocomplete="new-password"
              minlength="8"
              required
            />
          </div>

          <label class="terms">
            <input v-model="agreeTerms" type="checkbox" required />
            <span>أوافق على شروط وأحكام TRIVA وسياسة الخصوصية.</span>
          </label>

          <button type="submit" class="register-button">
            إنشاء الحساب
          </button>
        </form>

        <p class="login-prompt">
          لديك حساب بالفعل؟
          <RouterLink to="/sign-in">تسجيل الدخول</RouterLink>
        </p>
      </div>
    </section>

    <footer class="register-footer">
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

.register-header {
  height: 80px;
  padding: 0 7%;
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: white;
  border-bottom: 1px solid #eceef3;
}

.logo {
  font-size: 29px;
  font-weight: 900;
  color: #14213b;
  text-decoration: none;
}

.logo span,
.register-intro h1 span {
  color: #c4a05a;
}

.home-link {
  color: #14213b;
  text-decoration: none;
  font-size: 14px;
}

.register-container {
  width: min(850px, 92%);
  margin: 45px auto;
}

.register-intro {
  text-align: center;
  margin-bottom: 30px;
}

.intro-label {
  display: inline-block;
  padding: 9px 17px;
  border-radius: 30px;
  background: #f0e9da;
  color: #a88645;
  font-size: 13px;
  font-weight: 700;
}

.register-intro h1 {
  margin: 17px 0 10px;
  font-size: 34px;
}

.register-intro p {
  color: #788397;
  line-height: 1.9;
}

.register-card {
  max-width: 570px;
  margin: auto;
  padding: 38px;
  background: white;
  border: 1px solid #eceef3;
  border-radius: 16px;
  box-shadow: 0 15px 45px #17243b10;
}

.card-heading {
  text-align: center;
  margin-bottom: 28px;
}

.card-heading h2 {
  font-size: 24px;
  margin-bottom: 9px;
}

.card-heading p {
  color: #8991a0;
  font-size: 14px;
}

.form-group {
  margin-bottom: 19px;
}

.form-group label {
  display: block;
  margin-bottom: 9px;
  font-size: 14px;
  font-weight: 700;
}

.form-group input {
  width: 100%;
  height: 51px;
  padding: 0 14px;
  border: 1px solid #e0e4eb;
  border-radius: 8px;
  background: #fafbfc;
  color: #14213b;
  font-family: inherit;
  font-size: 14px;
  outline: none;
  box-sizing: border-box;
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
  left: 12px;
  top: 50%;
  transform: translateY(-50%);
  border: none;
  background: transparent;
  color: #a4864d;
  cursor: pointer;
  font-family: inherit;
  font-size: 12px;
  font-weight: 700;
}

.terms {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  margin: 23px 0;
  color: #687387;
  font-size: 13px;
  line-height: 1.8;
  cursor: pointer;
}

.terms input {
  margin-top: 5px;
  accent-color: #c4a05a;
}

.register-button {
  width: 100%;
  height: 54px;
  border: none;
  border-radius: 8px;
  background: #14213b;
  color: white;
  font-family: inherit;
  font-size: 15px;
  font-weight: 700;
  cursor: pointer;
  transition: 0.2s;
}

.register-button:hover {
  background: #c09b53;
}

.login-prompt {
  margin-top: 25px;
  text-align: center;
  color: #788397;
  font-size: 14px;
}

.login-prompt a {
  color: #a88645;
  font-weight: 700;
  text-decoration: none;
}

.register-footer {
  padding: 20px;
  text-align: center;
  color: #9299a7;
  font-size: 12px;
}

@media (max-width: 600px) {
  .register-header {
    padding: 0 5%;
  }

  .register-container {
    margin: 30px auto;
  }

  .register-card {
    padding: 25px 20px;
  }

  .register-intro h1 {
    font-size: 27px;
  }
}
</style>
