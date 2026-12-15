<script setup>
import { ref } from 'vue'

const selectedPlan = ref('')

const plans = [
  {
    name: 'Essential',
    subtitle: 'آيفون بالفئة الأساسية',
    description: 'اختر من مجموعة هواتف iPhone القياسية.',
    icon: '📱',
    features: ['اختيار طراز آيفون مناسب', 'نظام إحالة واضح', 'دفعات سنوية'],
  },
  {
    name: 'Pro',
    subtitle: 'آيفون للفئة الاحترافية',
    description: 'استمتع بإمكانيات سلسلة iPhone Pro.',
    icon: '✨',
    features: ['اختيار طراز iPhone Pro', 'نظام إحالة واضح', 'دفعات سنوية'],
    popular: true,
  },
  {
    name: 'Elite',
    subtitle: 'آيفون للفئة المميزة',
    description: 'اختر من مجموعة iPhone Pro Max.',
    icon: '👑',
    features: ['اختيار طراز iPhone Pro Max', 'نظام إحالة واضح', 'دفعات سنوية'],
  },
]

const steps = [
  {
    number: '01',
    title: 'اختر هاتفك',
    description: 'حدد فئة الآيفون والطراز الذي ترغب في الحصول عليه.',
  },
  {
    number: '02',
    title: 'ابدأ اشتراكك',
    description: 'ابدأ بالاشتراك وفق شروط الخطة وجدول الدفعات السنوية.',
  },
  {
    number: '03',
    title: 'ادعُ خمسة مشتركين',
    description: 'شارك رابط الإحالة الخاص بك مع خمسة مشتركين جدد، واستوفِ شروط البرنامج.',
  },
  {
    number: '04',
    title: 'استلم هاتفك',
    description: 'بعد استيفاء شروط الإحالة، استلم هاتفك، وسدّد الرصيد المتبقي وفق جدول الأقساط السنوية.',
  },
]

const faqs = [
  {
    question: 'كيف أحصل على هاتف الآيفون؟',
    answer: 'تختار الهاتف والخطة، وتبدأ الاشتراك، ثم تدعو خمسة مشتركين جدد عبر رابط الإحالة الخاص بك. يجب استيفاء جميع شروط البرنامج قبل استلام الهاتف.',
  },
  {
    question: 'هل أدفع كامل قيمة الهاتف مقدماً؟',
    answer: 'يعتمد المبلغ المطلوب على الخطة والطراز وشروط الاشتراك. يتم توضيح المبلغ المدفوع والرصيد المتبقي وجدول السداد قبل تأكيد الاشتراك.',
  },
  {
    question: 'كيف يتم سداد المبلغ المتبقي؟',
    answer: 'يتم سداد الرصيد المتبقي على أقساط سنوية وفق جدول السداد المتفق عليه في شروط الاشتراك.',
  },
  {
    question: 'متى أستلم الهاتف؟',
    answer: 'بعد استيفاء شروط الإحالة والتحقق من أهلية الاشتراك وفق شروط وأحكام البرنامج.',
  },
]

const openFaq = ref(0)

function choosePlan(planName) {
  selectedPlan.value = planName
  document.querySelector('#contact')?.scrollIntoView({ behavior: 'smooth' })
}
</script>

<template>
  <div dir="rtl" class="site-wrapper">
    <header class="header">
      <div class="container nav">
        <a href="#" class="logo">TRI<span>VA</span></a>

        <nav class="nav-links">
          <a href="#plans">الخطط</a>
          <a href="#how-it-works">كيف تعمل</a>
          <a href="#faq">الأسئلة الشائعة</a>
        </nav>

        <div class="nav-actions">
  <a href="/sign-in" class="nav-button">تسجيل الدخول</a>
  <a href="/register" class="register-nav-button">إنشاء حساب</a>
</div>
      </div>
    </header>

    <main>
      <section class="hero">
        <div class="container hero-grid">
          <div class="hero-content">
            <span class="eyebrow">تجربة اشتراك ومكافآت جديدة</span>
            <h1>
              الآيفون الذي تريده،
              <span>قد يكون أقرب مما تتوقع.</span>
            </h1>
            <p>
              اختر هاتفك، ابدأ اشتراكك، وادعُ خمسة مشتركين جدد.
              بعد استيفاء شروط البرنامج، احصل على هاتفك وسدّد
              المبلغ المتبقي على أقساط سنوية.
            </p>

            <div class="hero-actions">
              <a href="#plans" class="primary-button">اكتشف الخطط</a>
              <a href="#how-it-works" class="secondary-button">كيف يعمل البرنامج؟</a>
            </div>

            <div class="hero-note">
              <span>✓</span>
              تفاصيل الاشتراك والرصيد وجدول السداد موضحة قبل التأكيد.
            </div>
          </div>

          <div class="hero-visual">
            <div class="hero-circle"></div>
            <div class="phone-card">
              <div class="phone-camera"></div>
              <div class="phone-screen">
                <span class="phone-brand">TRIVA</span>
                <span class="phone-caption">اختيارك يبدأ هنا</span>
                <div class="phone-glow"></div>
              </div>
            </div>
            <div class="floating-card">
              <span class="floating-icon">🎁</span>
              <div>
                <strong>مكافأتك القادمة</strong>
                <small>هاتف الآيفون الذي تختاره</small>
              </div>
            </div>
            <span class="decor-dot dot-one"></span>
            <span class="decor-dot dot-two"></span>
          </div>
        </div>
      </section>

      <section id="plans" class="section plans-section">
        <div class="container">
          <div class="section-heading">
            <span class="eyebrow">خطط TRIVA</span>
            <h2>اختر الخطة المناسبة لك</h2>
            <p>ثلاث فئات مختلفة لتختار هاتف الآيفون الذي يناسبك.</p>
          </div>

          <div class="plans-grid">
            <article
              v-for="plan in plans"
              :key="plan.name"
              class="plan-card"
              :class="{ featured: plan.popular }"
            >
              <span v-if="plan.popular" class="popular-label">الخيار المميز</span>
              <div class="plan-icon">{{ plan.icon }}</div>
              <h3>{{ plan.name }}</h3>
              <h4>{{ plan.subtitle }}</h4>
              <p class="plan-description">{{ plan.description }}</p>

              <div class="plan-price">
                <strong>حسب الطراز المختار</strong>
                <span>التفاصيل المالية قبل الاشتراك</span>
              </div>

              <ul>
                <li v-for="feature in plan.features" :key="feature">
                  <span>✓</span>{{ feature }}
                </li>
              </ul>

              <button class="plan-button" @click="choosePlan(plan.name)">
                اختر هذه الخطة
              </button>
            </article>
          </div>
          <p class="plans-note">
            الأسعار والمبالغ النهائية تُعرض بعملة الريال العُماني (ر.ع.)
            بعد تحديد طراز الهاتف وشروط الخطة.
          </p>
        </div>
      </section>

      <section id="how-it-works" class="section process-section">
        <div class="container">
          <div class="section-heading">
            <span class="eyebrow">خطوات بسيطة وواضحة</span>
            <h2>كيف يعمل برنامج TRIVA؟</h2>
            <p>من اختيار الهاتف إلى استلامه، تعرف على خطوات البرنامج.</p>
          </div>

          <div class="steps-grid">
            <article v-for="step in steps" :key="step.number" class="step-card">
              <span class="step-number">{{ step.number }}</span>
              <h3>{{ step.title }}</h3>
              <p>{{ step.description }}</p>
            </article>
          </div>
        </div>
      </section>

      <section class="balance-section">
        <div class="container balance-content">
          <div>
            <span class="eyebrow light-eyebrow">وضوح وشفافية</span>
            <h2>اعرف التزاماتك المالية بوضوح</h2>
            <p>
              قبل الاشتراك، ستتعرف على قيمة الهاتف، والمبلغ المطلوب في البداية،
              والرصيد المتبقي، وجدول الأقساط السنوية.
            </p>
          </div>
          <div class="balance-points">
            <div><span>01</span> قيمة الهاتف المختار</div>
            <div><span>02</span> تفاصيل المبلغ المدفوع</div>
            <div><span>03</span> الرصيد المتبقي والأقساط السنوية</div>
          </div>
        </div>
      </section>

      <section id="faq" class="section faq-section">
        <div class="container faq-container">
          <div class="section-heading">
            <span class="eyebrow">هل لديك سؤال؟</span>
            <h2>الأسئلة الشائعة</h2>
          </div>

          <div class="faq-list">
            <article
              v-for="(faq, index) in faqs"
              :key="faq.question"
              class="faq-item"
            >
              <button
                class="faq-question"
                @click="openFaq = openFaq === index ? -1 : index"
                :aria-expanded="openFaq === index"
              >
                {{ faq.question }}
                <span>{{ openFaq === index ? '−' : '+' }}</span>
              </button>
              <p v-if="openFaq === index" class="faq-answer">{{ faq.answer }}</p>
            </article>
          </div>
        </div>
      </section>

      <section id="contact" class="section contact-section">
        <div class="container contact-box">
          <span class="eyebrow">ابدأ رحلتك مع TRIVA</span>
          <h2>اختيارك يبدأ بخطوة</h2>
          <p>
            {{ selectedPlan
              ? `لقد اخترت خطة ${selectedPlan}.`
              : 'اكتشف الخطط واختر فئة الآيفون التي تناسبك.' }}
          </p>
          <a href="#plans" class="primary-button">العودة إلى الخطط</a>
        </div>
      </section>
    </main>

    <footer class="footer">
      <div class="container footer-content">
        <a href="#" class="logo footer-logo">TRI<span>VA</span></a>
        <p>Smart Choices. Better Rewards.</p>
        <small>© {{ new Date().getFullYear() }} TRIVA. جميع الحقوق محفوظة.</small>
      </div>
    </footer>
  </div>
</template>
