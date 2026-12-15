
<script setup>
import { ref } from 'vue'

const invitations = ref(
  Array.from({ length: 5 }, () => ({
    name: '',
    contact: '',
  }))
)

const submitted = ref(false)
const error = ref('')

function submitRequest() {
  error.value = ''

  const incomplete = invitations.value.some(
    person => !person.name.trim() || !person.contact.trim()
  )

  if (incomplete) {
    error.value = 'يرجى إدخال بيانات الأشخاص الخمسة.'
    return
  }

  submitted.value = true
}
</script>

<template>
  <main class="invitation-page" dir="rtl">
    <header class="topbar">
      <RouterLink to="/" class="logo">TRIVA</RouterLink>
      <RouterLink to="/dashboard" class="back-link">
        العودة إلى لوحة التحكم
      </RouterLink>
    </header>

    <section class="page-content">
      <div class="intro">
        <span class="eyebrow">برنامج TRIVA</span>
        <h1>طلب الدعوات</h1>
        <p>
          أنت على بُعد خطوة من مشاركة تجربة TRIVA مع خمسة أشخاص.
          أدخل بيانات المدعوين لإرسال طلبك.
        </p>
      </div>

      <div class="stats">
        <div class="stat-card">
          <span>الدعوات المتاحة</span>
          <strong>05</strong>
        </div>

        <div class="stat-card">
          <span>عدد المدعوين</span>
          <strong>05</strong>
        </div>
      </div>

      <div class="form-card" v-if="!submitted">
        <div class="card-heading">
          <h2>بيانات المدعوين</h2>
          <span>5 دعوات</span>
        </div>

        <div
          v-for="(person, index) in invitations"
          :key="index"
          class="person-card"
        >
          <div class="person-heading">
            <span class="number">{{ index + 1 }}</span>
            <h3>الشخص المدعو {{ index + 1 }}</h3>
          </div>

          <label :for="`name-${index}`">الاسم الكامل</label>
          <input
            :id="`name-${index}`"
            v-model="person.name"
            type="text"
            placeholder="أدخل الاسم الكامل"
          />

          <label :for="`contact-${index}`">
            رقم الهاتف أو البريد الإلكتروني
          </label>
          <input
            :id="`contact-${index}`"
            v-model="person.contact"
            type="text"
            placeholder="أدخل رقم الهاتف أو البريد الإلكتروني"
          />
        </div>

        <div v-if="error" class="error-message">
          {{ error }}
        </div>

        <div class="notice">
          <span>ⓘ</span>
          سيتم مراجعة طلبك والتحقق من أهليتك قبل إصدار الدعوات.
        </div>

        <button class="submit-button" @click="submitRequest">
          إرسال طلب الدعوات
        </button>

        <p class="disclaimer">
          هذه نسخة تجريبية. لن يتم إرسال البيانات إلى خادم حالياً.
        </p>
      </div>

      <div v-else class="success-card">
        <div class="success-icon">✓</div>
        <h2>تم تجهيز طلبك بنجاح</h2>
        <p>
          تم تسجيل بيانات المدعوين في هذه النسخة التجريبية.
          سيتم ربط الطلب بقاعدة البيانات لاحقاً.
        </p>
        <RouterLink to="/dashboard" class="submit-button">
          العودة إلى لوحة التحكم
        </RouterLink>
      </div>
    </section>

    <footer>
      © 2026 TRIVA. جميع الحقوق محفوظة.
    </footer>
  </main>
</template>

<style scoped>
* {
  box-sizing: border-box;
}

.invitation-page {
  min-height: 100vh;
  background: #f5f6f8;
  color: #17263e;
  font-family: 'Cairo', sans-serif;
}

.topbar {
  height: 78px;
  background: white;
  padding: 0 8%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-bottom: 1px solid #e9edf2;
}

.logo {
  font-size: 28px;
  font-weight: 900;
  color: #e87924;
  text-decoration: none;
  letter-spacing: 2px;
}

.back-link {
  color: #17263e;
  text-decoration: none;
  font-size: 14px;
}

.page-content {
  width: min(760px, 92%);
  margin: 55px auto;
}

.intro {
  margin-bottom: 28px;
}

.eyebrow {
  color: #e87924;
  font-weight: 700;
  font-size: 14px;
}

.intro h1 {
  font-size: 36px;
  margin: 8px 0;
  font-weight: 900;
}

.intro p {
  color: #687386;
  line-height: 1.9;
  margin: 0;
}

.stats {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
  margin-bottom: 25px;
}

.stat-card {
  background: white;
  border-radius: 14px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 8px;
  border: 1px solid #e9edf2;
}

.stat-card span {
  color: #687386;
  font-size: 13px;
}

.stat-card strong {
  color: #e87924;
  font-size: 30px;
}

.form-card,
.success-card {
  background: white;
  border-radius: 18px;
  padding: 28px;
  box-shadow: 0 8px 30px rgba(20, 36, 59, 0.05);
}

.card-heading {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 22px;
}

.card-heading h2 {
  font-size: 21px;
  margin: 0;
}

.card-heading span {
  color: #e87924;
  font-size: 13px;
  font-weight: 700;
}

.person-card {
  padding: 20px;
  border: 1px solid #e9edf2;
  border-radius: 13px;
  margin-bottom: 15px;
}

.person-heading {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 18px;
}

.person-heading h3 {
  font-size: 15px;
  margin: 0;
}

.number {
  width: 29px;
  height: 29px;
  border-radius: 50%;
  background: #fff0e5;
  color: #e87924;
  display: grid;
  place-items: center;
  font-weight: 800;
}

label {
  display: block;
  font-size: 13px;
  font-weight: 700;
  margin: 13px 0 7px;
}

input {
  width: 100%;
  padding: 13px;
  border: 1px solid #dfe4eb;
  border-radius: 9px;
  font-family: inherit;
  font-size: 14px;
  outline: none;
}

input:focus {
  border-color: #e87924;
  box-shadow: 0 0 0 3px rgba(232, 121, 36, 0.1);
}

.notice {
  background: #fff7ed;
  color: #92501e;
  padding: 14px;
  border-radius: 10px;
  font-size: 13px;
  line-height: 1.8;
  margin: 20px 0;
}

.submit-button {
  display: block;
  width: 100%;
  border: none;
  background: #e87924;
  color: white;
  padding: 15px;
  border-radius: 10px;
  font-family: inherit;
  font-size: 15px;
  font-weight: 800;
  text-align: center;
  text-decoration: none;
  cursor: pointer;
}

.submit-button:hover {
  background: #cf681b;
}

.error-message {
  color: #b42318;
  background: #fef3f2;
  padding: 12px;
  border-radius: 9px;
  font-size: 13px;
  margin-top: 15px;
}

.disclaimer {
  color: #98a2b3;
  text-align: center;
  font-size: 11px;
  margin: 14px 0 0;
}

.success-card {
  text-align: center;
  padding: 45px 28px;
}

.success-icon {
  background: #dcfce7;
  color: #16a34a;
  width: 60px;
  height: 60px;
  display: grid;
  place-items: center;
  border-radius: 50%;
  margin: 0 auto 20px;
  font-size: 30px;
}

.success-card p {
  color: #687386;
  line-height: 1.9;
  margin-bottom: 25px;
}

footer {
  text-align: center;
  padding: 25px;
  color: #98a2b3;
  font-size: 12px;
}

@media (max-width: 600px) {
  .topbar {
    padding: 0 5%;
  }

  .intro h1 {
    font-size: 29px;
  }

  .form-card {
    padding: 18px;
  }

  .person-card {
    padding: 15px;
  }
}
</style>
