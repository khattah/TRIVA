
<script setup>
import { ref } from 'vue'
import { RouterLink } from 'vue-router'

const member = ref({
  name: 'اسم العضو بعد التسجيل',
  number: 'يصدر بعد تفعيل الحساب',
  plan: 'لم يتم اختيار باقة',
  phone: 'لم يتم اختيار جهاز',
  totalPrice: null,
  initialPayment: null,
  remainingBalance: null,
  annualInstallment: null,
})

const invitations = ref({
  requested: false,
  total: 5,
  sent: null,
})
</script>

<template>
  <div class="dashboard-page" dir="rtl">
    <header class="dashboard-header">
      <RouterLink to="/" class="logo">
        TRI<span>VA</span>
      </RouterLink>

      <nav>
        <RouterLink to="/">الرئيسية</RouterLink>
        <a href="#account">حسابي</a>
        <RouterLink to="/sign-in">تسجيل الخروج</RouterLink>
      </nav>
    </header>

    <main class="dashboard-container">
      <section class="welcome-section">
        <p>لوحة تحكم العضو</p>
        <h1>مرحباً، {{ member.name }}</h1>
        <span>رقم العضوية: {{ member.number }}</span>
      </section>

      <div class="notice">
        هذه لوحة معاينة فقط. ستظهر بيانات العضوية والمدفوعات والدعوات بعد ربط النظام بحسابات الأعضاء والتحقق من العمليات.
      </div>

      <section class="dashboard-grid">
        <article class="dashboard-card">
          <h2>الباقة الحالية</h2>
          <h3>{{ member.plan }}</h3>
          <p>الجهاز: {{ member.phone }}</p>
        </article>

        <article class="dashboard-card">
          <h2>قيمة الجهاز</h2>
          <p class="amount">{{ member.totalPrice === null ? '—' : member.totalPrice.toLocaleString() }}</p>
          <span>السعر الإجمالي</span>
        </article>

        <article class="dashboard-card">
          <h2>الدفعة الأولى</h2>
          <p class="amount">{{ member.initialPayment === null ? '—' : member.initialPayment.toLocaleString() }}</p>
          <span>مبلغ الدفعة الأولية</span>
        </article>

        <article class="dashboard-card">
          <h2>المبلغ المتبقي</h2>
          <p class="amount">{{ member.remainingBalance === null ? '—' : member.remainingBalance.toLocaleString() }}</p>
          <span>القسط السنوي: {{ member.annualInstallment === null ? '—' : member.annualInstallment.toLocaleString() }}</span>
        </article>
      </section>

      <section class="dashboard-card invitation-card">
        <h2>نظام الدعوات</h2>
        <p>يمكنك طلب خمس دعوات بعد تأكيد الدفعة الأولى.</p>

        <div class="invitation-progress">
          <span>الدعوات المرسلة</span>
          <strong>{{ invitations.sent === null ? '—' : invitations.sent }} / {{ invitations.total }}</strong>
        </div>

        <button
          v-if="!invitations.requested"
          class="dashboard-button"
          disabled
        >
          طلب الدعوات — بانتظار تأكيد الدفعة
        </button>

        <p class="notice">
          خدمة الدعوات غير مفعّلة في نسخة المعاينة الحالية.
        </p>
      </section>

      <section class="dashboard-card" id="account">
        <h2>معلومات الحساب</h2>
        <p>رقم العضوية: {{ member.number }}</p>
        <p>الباقة: {{ member.plan }}</p>
      </section>
    </main>
  </div>
</template>

<style scoped>
.dashboard-page {
  min-height: 100vh;
  background: #f5f6fa;
  color: #17243b;
  font-family: inherit;
}

.dashboard-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 22px 7%;
  background: #101d35;
}

.logo {
  color: white;
  font-size: 27px;
  font-weight: 800;
  text-decoration: none;
}

.logo span {
  color: #d8ad62;
}

.dashboard-header nav {
  display: flex;
  gap: 24px;
}

.dashboard-header nav a {
  color: white;
  text-decoration: none;
  font-size: 14px;
}

.dashboard-container {
  width: min(1100px, 90%);
  margin: 45px auto;
}

.welcome-section {
  margin-bottom: 30px;
}

.welcome-section p {
  color: #b38b48;
  font-weight: 700;
}

.welcome-section h1 {
  margin: 8px 0;
  font-size: 30px;
}

.welcome-section span,
.dashboard-card span {
  color: #788397;
  font-size: 14px;
}

.dashboard-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 20px;
  margin-bottom: 22px;
}

.dashboard-card {
  padding: 25px;
  margin-bottom: 20px;
  background: white;
  border: 1px solid #e7eaf0;
  border-radius: 14px;
  box-shadow: 0 5px 20px #15213a0a;
}

.dashboard-card h2 {
  margin-top: 0;
  font-size: 19px;
}

.dashboard-card h3 {
  color: #b38b48;
  font-size: 25px;
}

.amount {
  margin: 12px 0 5px;
  font-size: 28px;
  font-weight: 800;
}

.invitation-progress {
  display: flex;
  justify-content: space-between;
  margin: 25px 0;
}

.dashboard-button {
  width: 100%;
  padding: 15px;
  border: 0;
  border-radius: 8px;
  background: #aeb5c1;
  color: white;
  font-size: 15px;
  cursor: not-allowed;
}

.notice {
  color: #788397;
  font-size: 13px;
  line-height: 1.8;
}

@media (max-width: 650px) {
  .dashboard-header {
    flex-direction: column;
    gap: 18px;
  }

  .dashboard-header nav {
    flex-wrap: wrap;
    justify-content: center;
    gap: 15px;
  }

  .dashboard-grid {
    grid-template-columns: 1fr;
  }

  .welcome-section h1 {
    font-size: 24px;
  }
}
</style>
