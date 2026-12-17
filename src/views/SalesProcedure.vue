<script setup>
import { RouterLink } from 'vue-router'

const steps = [
  {
    number: '01',
    title: 'اختر الباقة المناسبة',
    description: 'اختر باقة الآيفون التي تناسب احتياجاتك: الأساسية أو برو أو إيليت.'
  },
  {
    number: '02',
    title: 'إنشاء حساب',
    description: 'أكمل عملية التسجيل وأدخل البيانات والمعلومات المطلوبة.'
  },
  {
    number: '03',
    title: 'دفع المبلغ الأولي',
    description: 'قم بدفع الدفعة الأولى المطلوبة حسب الباقة التي اخترتها.'
  },
  {
    number: '04',
    title: 'تفعيل العضوية',
    description: 'يتم تفعيل عضويتك بعد التحقق من استلام الدفعة الأولى.'
  },
  {
    number: '05',
    title: 'طلب الدعوات',
    description: 'بعد استيفاء شروط الأهلية، يمكنك طلب خمس دعوات من لوحة تحكم العضو.'
  },
  {
    number: '06',
    title: 'دعوة خمسة مشاركين',
    description: 'شارك الدعوات مع خمسة أشخاص مهتمين بالانضمام إلى البرنامج.'
  },
  {
    number: '07',
    title: 'استحقاق المكافأة',
    description: 'تُمنح مكافأة الآيفون بعد استيفاء جميع شروط البرنامج والتحقق منها.'
  },
  {
    number: '08',
    title: 'استكمال الأقساط',
    description: 'استمر في سداد المبلغ المتبقي وفق جدول الأقساط المتفق عليه.'
  }
]

const conditions = [
  'لا تُحتسب الدعوة كإحالة مكتملة إلا بعد إتمام عملية الشراء المطلوبة والتحقق من الدفع.',
  'تُمنح المكافأة وفق شروط البرنامج وبعد إتمام عملية التحقق.',
  'يجب سداد الرصيد المتبقي للمنتج وفق جدول الأقساط المتفق عليه.',
  'تخضع الأسعار والمبالغ المدفوعة وشروط الاستحقاق والأقساط للاتفاقية الرسمية المعتمدة.'
]
</script>

<template>
  <div class="sales-page" dir="rtl">
    <header class="sales-header">
      <div class="header-inner">
        <RouterLink to="/" class="brand">TRIVA</RouterLink>

        <nav>
          <RouterLink to="/">الرئيسية</RouterLink>
          <RouterLink to="/sales-procedure" class="active">آلية البيع</RouterLink>
          <RouterLink to="/#plans">الباقات</RouterLink>
          <RouterLink to="/request-invitation">طلب الدعوات</RouterLink>
        </nav>
      </div>
    </header>

    <main>
      <section class="hero">
        <span class="eyebrow">كيف يعمل برنامج TRIVA؟</span>
        <h1>تعرّف على آلية البيع</h1>
        <p>
          رحلة واضحة تبدأ باختيار الباقة والتسجيل، ثم الدعوات،
          واستحقاق المكافأة، واستكمال الأقساط.
        </p>
        <RouterLink to="/#plans" class="primary-button">
          استعرض الباقات
        </RouterLink>
      </section>

      <section class="process-section">
        <div class="section-heading">
          <span>رحلة العميل</span>
          <h2>ثماني خطوات لفهم البرنامج</h2>
          <p>تعرّف على مراحل برنامج TRIVA بالتسلسل.</p>
        </div>

        <div class="steps-grid">
          <article v-for="step in steps" :key="step.number" class="step-card">
            <span class="step-number">{{ step.number }}</span>
            <h3>{{ step.title }}</h3>
            <p>{{ step.description }}</p>
          </article>
        </div>
      </section>

      <section class="example-section">
        <div class="example-content">
          <span class="eyebrow">مثال توضيحي</span>
          <h2>كيف يتم سداد الأقساط؟</h2>
          <p>
            لا تُعرض أرقام تقديرية. يجب توضيح السعر والدفعة الأولى والرصيد المتبقي وجدول الأقساط للعميل قبل قبول أي دفعة.
          </p>
        </div>

        <div class="example-card">
          <div class="example-row">
            <span>قيمة الجهاز</span>
            <strong>حسب الموديل والسعة المختارة</strong>
          </div>
          <div class="example-row">
            <span>الدفعة الأولى</span>
            <strong>تُحدد وتُعرض قبل الدفع</strong>
          </div>
          <div class="example-row">
            <span>الرصيد المتبقي</span>
            <strong>قيمة الجهاز − الدفعة الأولى</strong>
          </div>
          <div class="example-row">
            <span>الأقساط</span>
            <strong>وفق جدول السداد في الاتفاقية</strong>
          </div>
        </div>
      </section>

      <section class="conditions-section">
        <div class="section-heading">
          <span>معلومات مهمة</span>
          <h2>شروط البرنامج</h2>
        </div>

        <ul>
          <li v-for="condition in conditions" :key="condition">
            {{ condition }}
          </li>
        </ul>
      </section>

      <section class="cta-section">
        <h2>هل أنت مستعد لاكتشاف TRIVA؟</h2>
        <p>استعرض الباقات المتاحة واختر الباقة المناسبة لك.</p>
        <RouterLink to="/#plans" class="primary-button">
          عرض الباقات
        </RouterLink>
      </section>
    </main>

    <footer class="sales-footer">
      <RouterLink to="/" class="brand">TRIVA</RouterLink>
      <p>© 2026 TRIVA. جميع الحقوق محفوظة.</p>
    </footer>
  </div>
</template>

<style scoped>
.sales-page {
  min-height: 100vh;
  background: #f8f9fc;
  color: #17233c;
  font-family: inherit;
}

.sales-header {
  background: #fff;
  border-bottom: 1px solid #e8ebf1;
}

.header-inner {
  max-width: 1160px;
  margin: auto;
  padding: 20px 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
}

.brand {
  color: #f07832;
  font-size: 28px;
  font-weight: 900;
  text-decoration: none;
  letter-spacing: 1px;
}

.sales-header nav {
  display: flex;
  flex-wrap: wrap;
  gap: 22px;
}

.sales-header nav a {
  color: #45516a;
  text-decoration: none;
  font-size: 14px;
  font-weight: 600;
}

.sales-header nav a:hover,
.sales-header nav a.active {
  color: #f07832;
}

.hero {
  text-align: center;
  padding: 90px 24px 100px;
  background: linear-gradient(135deg, #17233c, #263b60);
  color: white;
}

.eyebrow,
.section-heading > span {
  color: #f07832;
  font-size: 12px;
  font-weight: 800;
  letter-spacing: 1px;
}

.hero h1 {
  margin: 18px 0;
  font-size: clamp(32px, 5vw, 52px);
}

.hero p {
  max-width: 650px;
  margin: 0 auto 28px;
  color: #d8deeb;
  line-height: 1.9;
}

.primary-button {
  display: inline-block;
  padding: 14px 28px;
  border-radius: 9px;
  background: #f07832;
  color: white;
  text-decoration: none;
  font-weight: 800;
}

.primary-button:hover {
  background: #db6423;
}

.process-section,
.conditions-section {
  max-width: 1160px;
  margin: auto;
  padding: 80px 24px;
}

.section-heading {
  text-align: center;
  margin-bottom: 38px;
}

.section-heading h2,
.example-content h2 {
  margin: 12px 0;
  font-size: 32px;
}

.section-heading p {
  color: #788197;
}

.steps-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
}

.step-card {
  padding: 26px;
  background: white;
  border: 1px solid #e9edf3;
  border-radius: 14px;
  box-shadow: 0 8px 25px rgba(20, 35, 60, 0.04);
}

.step-number {
  display: inline-grid;
  place-items: center;
  width: 42px;
  height: 42px;
  border-radius: 12px;
  background: #fff0e7;
  color: #ed762f;
  font-weight: 900;
}

.step-card h3 {
  margin: 20px 0 10px;
  font-size: 18px;
}

.step-card p,
.example-content p {
  color: #737e92;
  line-height: 1.8;
  font-size: 14px;
}

.example-section {
  padding: 70px 24px;
  background: #fff;
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  gap: 50px;
}

.example-content,
.example-card {
  width: 100%;
  max-width: 540px;
  margin: auto;
}

.example-card {
  padding: 28px;
  border: 1px solid #e9edf3;
  border-radius: 14px;
  box-shadow: 0 8px 25px rgba(20, 35, 60, 0.05);
}

.example-row {
  display: flex;
  justify-content: space-between;
  gap: 15px;
  padding: 17px 0;
  border-bottom: 1px solid #edf0f4;
  font-size: 14px;
}

.example-row:last-child {
  border-bottom: 0;
}

.example-row strong {
  color: #ed762f;
  text-align: left;
}

.conditions-section ul {
  max-width: 850px;
  margin: auto;
  padding: 0 24px 0 0;
}

.conditions-section li {
  padding: 12px 0;
  color: #59657b;
  line-height: 1.8;
}

.cta-section {
  padding: 70px 24px;
  text-align: center;
  background: #17233c;
  color: white;
}

.cta-section h2 {
  font-size: 30px;
}

.cta-section p {
  margin-bottom: 25px;
  color: #d8deeb;
}

.sales-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 20px;
  padding: 25px max(24px, calc((100% - 1112px) / 2));
  background: white;
}

.sales-footer p {
  color: #788197;
  font-size: 13px;
}

@media (max-width: 850px) {
  .steps-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .example-section {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 560px) {
  .header-inner,
  .sales-footer {
    flex-direction: column;
  }

  .sales-header nav {
    justify-content: center;
    gap: 14px;
  }

  .steps-grid {
    grid-template-columns: 1fr;
  }

  .hero {
    padding: 65px 20px;
  }

  .example-row {
    flex-direction: column;
    gap: 7px;
  }

  .example-row strong {
    text-align: right;
  }
}
</style>
