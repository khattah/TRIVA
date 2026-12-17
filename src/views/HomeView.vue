
<script setup>
import { ref } from 'vue'
import { RouterLink } from 'vue-router'
import IphoneCatalog from '../components/IphoneCatalog.vue'

const plans = [
  {
    name: 'Essential',
    title: 'الباقة الأساسية',
    model: 'آيفون 18',
    image: '/images/iphone-18.jpg',
    priceText: 'حسب الموديل والسعة',
    color: 'blue',
    description: 'الخيار الأساسي من سلسلة iPhone 18.',
    popular: true,
  },
  {
    name: 'Pro',
    title: 'الباقة الاحترافية',
    model: 'آيفون 18 برو',
    image: '/images/iphone-18-pro.png',
    priceText: 'السعر قيد الاعتماد',
    color: 'bronze',
    description: 'خيارات Pro لمن يريد إمكانيات أكثر.',
  },
  {
    name: 'Elite',
    title: 'الباقة الفاخرة',
    model: 'آيفون 18 برو ماكس',
    image: '/images/iphone-18-pro-max.png',
    priceText: 'حسب السعة المختارة',
    color: 'silver',
    description: 'الخيار الأعلى ضمن سلسلة iPhone 18.',
  },
]

const steps = [
  {
    number: '1',
    icon: '▦',
    title: 'اختر جهازك',
    description: 'اختر موديل iPhone 18 والسعة واللون المناسب لك.',
  },
  {
    number: '2',
    icon: '✉',
    title: 'اطلب عرض سعر',
    description: 'أرسل طلبك ليؤكد فريق TRIVA السعر والتوفر.',
  },
  {
    number: '3',
    icon: '✓',
    title: 'راجع الاتفاقية',
    description: 'راجع السعر والدفعة الأولى والرصيد وجدول السداد قبل الموافقة.',
  },
]

const faqs = [
  {
    question: 'كيف أطلب الهاتف؟',
    answer: 'اختر موديل الهاتف والسعة واللون، ثم أرسل طلب عرض السعر من حسابك. سيقوم الفريق بمراجعة التوفر وإرسال التفاصيل.',
  },
  {
    question: 'كيف أعرف السعر النهائي؟',
    answer: 'يعتمد السعر على الموديل والسعة والتوفر. سيصلك عرض مكتوب يوضح السعر والدفعة الأولى والرصيد وأي أقساط مقترحة قبل توقيع الاتفاقية.',
  },
  {
    question: 'هل يجب أن أدفع عند إرسال طلب السعر؟',
    answer: 'لا. طلب عرض السعر لا ينشئ عقداً ولا يجيز تحصيل أي مبلغ. تتم مراجعة الاتفاقية والموافقة عليها قبل الدفع.',
  },
  {
    question: 'كيف أتابع طلبي؟',
    answer: 'سجّل الدخول إلى لوحة حسابك لمراجعة حالة طلب السعر وأي عرض أو سجل بيع تم إعداده.',
  },
]

const openFaq = ref(0)
</script>

<template>
  <div class="triva-home" dir="rtl">

    <!-- Navigation -->
    <header class="top-header">
      <div class="top-inner">
        <RouterLink to="/" class="brand">
          <span class="brand-symbol">T</span>
          <span>TRIVA</span>
        </RouterLink>

        <nav class="main-nav">
          <a href="#home" class="active">الرئيسية</a>
          <a href="#how-it-works">كيف تعمل؟</a>
          <RouterLink to="/sales-procedure" class="invitation-nav-link">آلية البيع</RouterLink>
          <a href="#plans">الباقات</a>
          <a href="#faq">الأسئلة الشائعة</a>
          <RouterLink to="/purchase-request" class="invitation-nav-link">
            طلب عرض سعر
          </RouterLink>
          <RouterLink to="/dashboard" class="invitation-nav-link">لوحة التحكم</RouterLink>
          <a href="#contact">اتصل بنا</a>
        </nav>

        <div class="account-actions">
          <RouterLink to="/sign-in" class="login-link">
            <span>♟</span> تسجيل الدخول
          </RouterLink>
          <RouterLink to="/register" class="register-link">
            إنشاء حساب
          </RouterLink>
        </div>
      </div>
    </header>

    <main>
      <!-- Hero -->
      <section id="home" class="hero-section">
        <div class="hero-inner">

          <div class="hero-copy">
            <div class="hero-brand">TRIVA</div>

            <h1>
              اختيارات ذكية ..
              <span>عروض أفضل</span>
            </h1>

            <p>
              اختر جهاز iPhone 18 المناسب لك، وراجع الدفعة الأولى والأقساط،
              ثم أرسل طلب الشراء وراجع عرض السعر قبل الموافقة.
            </p>

            <div class="hero-buttons">
              <RouterLink to="/register" class="orange-button">
                ابدأ الآن <span>←</span>
              </RouterLink>

              <a href="#how-it-works" class="outline-button">
                اعرف المزيد <span>▶</span>
              </a>
            </div>
          </div>

          <div class="hero-art">
            <div class="orange-orbit orbit-one"></div>
            <div class="orange-orbit orbit-two"></div>

            <div class="hero-phone phone-back">
              <div class="camera-set">
                <i></i><i></i><i></i>
              </div>
            </div>

            <div class="hero-phone phone-front">
              <div class="dynamic-island"></div>
              <div class="screen-glow"></div>
            </div>

            <div class="hero-message">
              <strong>اختر جهازك ..</strong>
              <strong>راجع عرض السعر ..</strong>
              <strong>وأكمل طلب الشراء!</strong>
              <span></span>
            </div>
          </div>

        </div>
      </section>

      <IphoneCatalog />

      <!-- Plans -->
      <section id="plans" class="plans-section">
        <div class="section-title">
          <h2>باقات الاشتراك لدينا</h2>
          <p>اختر فئة الجهاز المناسبة لك، ثم راجع السعر وشروط السداد قبل التأكيد</p>
        </div>

        <div class="plans-container">
          <article
            v-for="plan in plans"
            :key="plan.name"
            class="subscription-card"
            :class="{ 'popular-plan': plan.popular }"
          >
            <div v-if="plan.popular" class="popular-badge">
              ★ الأكثر طلباً
            </div>

            <div class="plan-heading">
              <span class="plan-name">{{ plan.title }}</span>
            </div>

            <div class="product-area">
              <div class="plan-product-image">
                <img
                  :src="plan.image"
                  :alt="plan.model"
                  loading="lazy"
                />
              </div>

              <div class="product-details">
                <h3>{{ plan.model }}</h3>
                <p>{{ plan.description }}</p>

                <div class="annual-price">
                  <strong>{{ plan.priceText }}</strong>
                  <span>يؤكد السعر والدفعة الأولى قبل السداد</span>
                </div>

                <ul>
                  <li>✓ أحدث {{ plan.model }}</li>
                  <li>✓ راجع عرض السعر</li>
                  <li>✓ اتفق على شروط الشراء</li>
                </ul>
              </div>
            </div>

            <RouterLink
              :to="{ name: 'Register', query: { plan: plan.name, model: plan.model } }"
              class="plan-select"
            >
              اختر هذه الباقة
            </RouterLink>
          </article>
        </div>

        <p class="pricing-note">
          لا نعرض أسعاراً تقديرية للباقات. يعتمد السعر النهائي على الموديل والسعة،
          وتظهر الدفعة الأولى والرصيد المتبقي وجدول الأقساط قبل أي عملية دفع.
        </p>
      </section>

      <!-- How it works -->
      <section id="how-it-works" class="steps-section">
        <div class="section-title">
          <h2>كيف تعمل؟</h2>
          <p>خطوات واضحة لشراء هاتفك</p>
        </div>

        <div class="steps-container">
          <article v-for="step in steps" :key="step.number" class="step-item">
            <span class="step-number">{{ step.number }}</span>
            <div class="step-icon">{{ step.icon }}</div>
            <h3>{{ step.title }}</h3>
            <p>{{ step.description }}</p>
          </article>
        </div>
      </section>

      <!-- Promotional banner -->
      <section class="promotion-section">
        <div class="promotion-content">
          <div class="gift-icon">🎁</div>

          <div class="promotion-copy">
            <h2>هاتفك القادم من TRIVA</h2>
            <p>
              اختر جهاز iPhone 18 المناسب لك، واطلب عرض سعر واضحاً
              قبل إتمام عملية الشراء.
            </p>
            <RouterLink to="/register" class="promotion-button">
              ابدأ الآن ←
            </RouterLink>
          </div>

          <div class="promotion-phone">
            <div class="promo-phone-shape"></div>
          </div>

          <div class="promotion-slogan">
            <h2>حقق حلمك</h2>
            <h2>مع تريفيا</h2>
          </div>
        </div>
      </section>

      <!-- FAQ -->
      <section id="faq" class="faq-section">
        <div class="faq-intro">
          <h2>الأسئلة الشائعة</h2>
          <p>اعثر على إجابات للأسئلة الأكثر شيوعاً.</p>
          <RouterLink to="/sign-in" class="faq-more">
            ابدأ الآن ←
          </RouterLink>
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
              <span>{{ openFaq === index ? '−' : '⌄' }}</span>
            </button>

            <p v-if="openFaq === index" class="faq-answer">
              {{ faq.answer }}
            </p>
          </article>
        </div>
      </section>
    </main>

    <!-- Footer -->
    <footer id="contact" class="site-footer">
      <div class="footer-top">
        <RouterLink to="/" class="brand footer-brand">
          <span class="brand-symbol">T</span>
          <span>TRIVA</span>
        </RouterLink>

        <nav>
          <a href="#home">الرئيسية</a>
          <a href="#how-it-works">كيف تعمل؟</a>
          <RouterLink to="/sales-procedure" class="invitation-nav-link">آلية البيع</RouterLink>
          <a href="#plans">الباقات</a>
          <a href="#faq">الأسئلة الشائعة</a>
          <RouterLink to="/purchase-request">طلب عرض سعر</RouterLink>
          <RouterLink to="/terms-privacy">الشروط والخصوصية</RouterLink>
          <a href="#contact">قنوات التواصل</a>
        </nav>

        <div class="social-links" aria-label="قنوات التواصل">
          <span>سيتم الإعلان عن قنوات التواصل الرسمية قريباً</span>
        </div>
      </div>

      <div class="footer-bottom">
        <span>© {{ new Date().getFullYear() }} TRIVA. جميع الحقوق محفوظة.</span>
        <strong>اختيارات ذكية .. عروض أفضل</strong>
      </div>
    </footer>

  </div>
</template>

<style scoped>
.triva-home {
  --orange: #f36b0b;
  --orange-dark: #df5600;
  --navy: #101d38;
  --muted: #626b7b;
  color: var(--navy);
  background: white;
  font-family: inherit;
  overflow: hidden;
}

.top-header {
  height: 70px;
  background: white;
  border-bottom: 1px solid #f1f1f1;
  position: sticky;
  top: 0;
  z-index: 20;
}

.top-inner {
  width: 94%;
  max-width: 1450px;
  height: 100%;
  margin: auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20px;
}

.brand {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  direction: ltr;
  color: var(--navy);
  font-size: 27px;
  font-weight: 900;
  text-decoration: none;
  letter-spacing: 1px;
}

.brand-symbol {
  color: var(--orange);
  font-size: 36px;
  font-style: italic;
}

.main-nav {
  display: flex;
  align-items: center;
  gap: 28px;
}

.main-nav a,
.main-nav .invitation-nav-link {
  color: var(--navy);
  font-size: 13px;
  font-weight: 800;
  padding: 23px 0;
  text-decoration: none;
}

.main-nav .invitation-nav-link:hover {
  color: var(--orange);
  border-bottom: 3px solid var(--orange);
}

.main-nav a:hover,
.main-nav a.active {
  color: var(--orange);
  border-bottom: 3px solid var(--orange);
}

.account-actions {
  display: flex;
  gap: 8px;
  align-items: center;
}

.login-link,
.register-link {
  border-radius: 30px;
  padding: 10px 17px;
  font-size: 12px;
  font-weight: 800;
}

.login-link {
  background: var(--orange);
  color: white;
}

.register-link {
  border: 1px solid var(--orange);
  color: var(--orange);
}

.hero-section {
  background:
    radial-gradient(ellipse at 85% 50%, #ffb65d 0%, transparent 38%),
    linear-gradient(110deg, #fff 15%, #fff8ed 65%, #ffead1);
  min-height: 420px;
  position: relative;
}

.hero-inner {
  width: 92%;
  max-width: 1400px;
  min-height: 420px;
  margin: auto;
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  gap: 30px;
}

.hero-copy {
  padding: 30px 0;
}

.hero-brand {
  direction: ltr;
  text-align: right;
  font-size: clamp(65px, 8vw, 105px);
  font-weight: 900;
  letter-spacing: -5px;
  line-height: 1;
}

.hero-copy h1 {
  font-size: clamp(27px, 3.3vw, 43px);
  font-weight: 900;
  line-height: 1.5;
  margin: 5px 0 12px;
}

.hero-copy h1 span {
  color: var(--orange);
}

.hero-copy > p {
  font-size: 16px;
  line-height: 1.9;
  font-weight: 700;
  max-width: 560px;
}

.hero-buttons {
  display: flex;
  gap: 12px;
  margin-top: 22px;
  flex-wrap: wrap;
}

.orange-button,
.outline-button {
  display: inline-flex;
  justify-content: center;
  align-items: center;
  gap: 10px;
  padding: 12px 25px;
  border-radius: 30px;
  font-size: 14px;
  font-weight: 800;
}

.orange-button {
  background: var(--orange);
  color: white;
}

.outline-button {
  color: var(--navy);
  border: 2px solid var(--navy);
  background: white;
}

.hero-art {
  position: relative;
  height: 390px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.orange-orbit {
  position: absolute;
  border-radius: 50%;
  background: linear-gradient(140deg, #ffca77, #f36b0b);
  transform: rotate(-25deg);
}

.orbit-one {
  width: 390px;
  height: 230px;
  opacity: .75;
}

.orbit-two {
  width: 450px;
  height: 150px;
  opacity: .35;
  transform: rotate(25deg);
}

.hero-phone {
  position: absolute;
  width: 150px;
  height: 300px;
  border: 7px solid #292d39;
  border-radius: 30px;
  background: linear-gradient(145deg, #f4b8d9, #22234d 65%, #050a19);
  box-shadow: 0 20px 35px #14213b35;
}

.phone-back {
  transform: translate(-65px, 5px) rotate(-12deg);
  background: linear-gradient(145deg, #b9b4c3, #6b6c79);
}

.phone-front {
  transform: translate(55px, -10px) rotate(9deg);
  background: linear-gradient(145deg, #f8a5d6, #5c3ca5 48%, #050916);
  overflow: hidden;
}

.dynamic-island {
  width: 55px;
  height: 14px;
  border-radius: 20px;
  background: #080b15;
  margin: 8px auto;
  position: relative;
  z-index: 2;
}

.screen-glow {
  position: absolute;
  width: 180px;
  height: 180px;
  border-radius: 50%;
  background: #eeb5fb;
  filter: blur(45px);
  top: 75px;
  right: -65px;
}

.camera-set {
  position: absolute;
  top: 15px;
  right: 12px;
  display: grid;
  grid-template-columns: 22px 22px;
  gap: 8px;
}

.camera-set i {
  width: 21px;
  height: 21px;
  border-radius: 50%;
  background: #171b28;
  border: 3px solid #85858b;
}

.hero-message {
  position: absolute;
  right: 0;
  top: 75px;
  display: flex;
  flex-direction: column;
  gap: 7px;
  font-size: 21px;
  transform: translateX(20%);
}

.hero-message span {
  width: 100px;
  height: 8px;
  background: var(--orange);
  border-radius: 50%;
  transform: rotate(-10deg);
}

.plans-section {
  padding: 28px 3% 38px;
  background: #fff;
}

.section-title {
  text-align: center;
  margin-bottom: 24px;
}

.section-title h2 {
  font-size: 29px;
  font-weight: 900;
}

.section-title p {
  font-size: 14px;
  font-weight: 700;
}

.plans-container {
  width: 100%;
  max-width: 1400px;
  margin: auto;
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 22px;
  align-items: stretch;
}

.subscription-card {
  position: relative;
  border: 2px solid #e6e8ed;
  border-radius: 22px;
  padding: 20px 18px 15px;
  background: white;
  box-shadow: 0 6px 17px #17243b0d;
  display: flex;
  flex-direction: column;
}

.popular-plan {
  border: 2px solid var(--orange);
  background: #fffaf4;
}

.popular-badge {
  position: absolute;
  top: -35px;
  right: 25%;
  padding: 7px 22px;
  border-radius: 25px;
  color: white;
  background: var(--orange);
  font-size: 12px;
  font-weight: 800;
}

.plan-heading {
  text-align: center;
  margin-bottom: 12px;
}

.plan-name {
  display: inline-block;
  background: var(--navy);
  color: white;
  padding: 7px 28px;
  border-radius: 30px;
  font-size: 15px;
  font-weight: 900;
}

.popular-plan .plan-name {
  background: var(--orange);
}

.product-area {
  display: grid;
  grid-template-columns: 40% 60%;
  align-items: center;
  gap: 6px;
  min-height: 190px;
}

.product-phone {
  width: 105px;
  height: 170px;
  border: 5px solid #252a37;
  border-radius: 19px;
  margin: auto;
  position: relative;
  overflow: hidden;
  box-shadow: 0 8px 14px #17243b25;
}

.product-phone.blue {
  background: linear-gradient(145deg, #d9eaff, #2468b8 55%, #111c53);
}

.product-phone.bronze {
  background: linear-gradient(145deg, #c8a58b, #49312b 55%, #0e1018);
}

.product-phone.silver {
  background: linear-gradient(145deg, #dce1e8, #263b5d 55%, #050b1b);
}

.product-camera {
  position: absolute;
  top: 9px;
  right: 8px;
  display: grid;
  grid-template-columns: 17px 17px;
  gap: 5px;
  z-index: 2;
}

.product-camera i {
  width: 16px;
  height: 16px;
  border-radius: 50%;
  border: 3px solid #888b92;
  background: #111827;
}

.product-screen {
  position: absolute;
  bottom: 0;
  width: 100%;
  height: 70%;
  background: radial-gradient(ellipse at 60% 20%, #b7baff, transparent 60%);
}

.product-details h3 {
  font-size: 18px;
  font-weight: 900;
}

.product-details p {
  font-size: 12px;
  line-height: 1.7;
  min-height: 38px;
}

.annual-price {
  display: flex;
  align-items: baseline;
  gap: 5px;
  color: var(--orange-dark);
  margin: 8px 0;
}

.annual-price small,
.annual-price span {
  font-size: 11px;
  font-weight: 800;
}

.annual-price strong {
  font-size: 29px;
  font-weight: 900;
}

.product-details ul {
  list-style: none;
  font-size: 11px;
  font-weight: 700;
  line-height: 2;
}

.product-details li {
  color: var(--navy);
}

.product-details li::first-letter {
  color: var(--orange);
}

.plan-select {
  display: block;
  width: 100%;
  text-align: center;
  margin-top: auto;
  padding: 10px;
  border: 2px solid var(--navy);
  border-radius: 25px;
  color: var(--navy);
  font-size: 13px;
  font-weight: 900;
}

.plan-select:hover,
.popular-plan .plan-select {
  color: white;
  background: var(--orange);
  border-color: var(--orange);
}

.pricing-note {
  text-align: center;
  color: var(--muted);
  font-size: 11px;
  margin: 22px 0 0;
}

.steps-section {
  padding: 25px 5% 35px;
  background: white;
}

.steps-container {
  max-width: 1100px;
  margin: auto;
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 25px;
  text-align: center;
}

.step-item {
  position: relative;
  padding: 10px 15px;
}

.step-number {
  display: grid;
  place-items: center;
  margin: auto;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: var(--orange);
  color: white;
  font-size: 16px;
  font-weight: 900;
}

.step-icon {
  font-size: 42px;
  color: var(--navy);
  margin: 8px 0;
}

.step-item h3 {
  font-size: 17px;
  font-weight: 900;
}

.step-item p {
  color: var(--muted);
  font-size: 12px;
  line-height: 1.8;
}

.promotion-section {
  padding: 0 2% 25px;
}

.promotion-content {
  max-width: 1450px;
  min-height: 145px;
  margin: auto;
  padding: 20px 35px;
  border-radius: 22px;
  background:
    radial-gradient(ellipse at 60% 50%, #f36b0b 0%, transparent 40%),
    linear-gradient(110deg, #101d38, #071126);
  color: white;
  display: grid;
  grid-template-columns: 100px 1fr 180px 180px;
  align-items: center;
  gap: 20px;
  overflow: hidden;
}

.gift-icon {
  font-size: 65px;
  color: var(--orange);
}

.promotion-copy h2 {
  color: var(--orange);
  font-size: 28px;
  font-weight: 900;
}

.promotion-copy p {
  font-size: 12px;
  line-height: 1.8;
}

.promotion-button {
  display: inline-block;
  margin-top: 8px;
  padding: 6px 25px;
  border-radius: 25px;
  background: var(--orange);
  color: white;
  font-size: 12px;
  font-weight: 900;
}

.promo-phone-shape {
  width: 80px;
  height: 125px;
  border: 5px solid #292d39;
  border-radius: 17px;
  transform: rotate(12deg);
  background: linear-gradient(150deg, #f6b4e5, #4935a0, #080b18);
  box-shadow: 0 8px 25px #0008;
}

.promotion-slogan {
  text-align: center;
}

.promotion-slogan h2 {
  font-size: 25px;
  font-weight: 900;
}

.promotion-slogan h2:last-child {
  color: var(--orange);
}

.faq-section {
  max-width: 1450px;
  margin: auto;
  padding: 0 3% 30px;
  display: grid;
  grid-template-columns: 32% 68%;
  gap: 25px;
}

.faq-intro h2 {
  font-size: 26px;
  font-weight: 900;
}

.faq-intro p {
  font-size: 13px;
}

.faq-more {
  display: inline-block;
  margin-top: 12px;
  border: 1px solid var(--navy);
  border-radius: 25px;
  padding: 8px 20px;
  color: var(--navy);
  font-size: 12px;
  font-weight: 800;
}

.faq-list {
  display: grid;
  gap: 5px;
}

.faq-item {
  border: 1px solid #e4e7ec;
  border-radius: 12px;
  padding: 8px 15px;
}

.faq-question {
  width: 100%;
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: transparent;
  border: 0;
  text-align: right;
  color: var(--navy);
  font-size: 13px;
  font-weight: 800;
  padding: 4px;
}

.faq-question span {
  color: var(--orange);
  font-size: 22px;
}

.faq-answer {
  color: var(--muted);
  font-size: 12px;
  line-height: 1.9;
  padding: 8px 4px;
}

.site-footer {
  background: #0b1730;
  color: white;
  padding: 20px 4% 12px;
}

.footer-top {
  max-width: 1450px;
  margin: auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20px;
  padding-bottom: 15px;
}

.footer-brand {
  color: white;
}

.footer-top nav {
  display: flex;
  flex-wrap: wrap;
  gap: 17px;
}

.footer-top nav a {
  color: white;
  font-size: 12px;
}

.social-links {
  display: flex;
  gap: 8px;
}

.social-links a {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: white;
  color: var(--navy);
  font-weight: 900;
}

.footer-bottom {
  border-top: 1px solid #ffffff30;
  padding-top: 12px;
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: #d7dce7;
}

.footer-bottom strong {
  color: var(--orange);
}

@media (max-width: 950px) {
  .main-nav {
    gap: 12px;
  }

  .main-nav a,
  .main-nav .invitation-nav-link {
    font-size: 11px;
  }

  .plans-container {
    gap: 12px;
  }

  .product-area {
    grid-template-columns: 35% 65%;
  }

  .product-phone {
    width: 85px;
    height: 145px;
  }

  .promotion-content {
    grid-template-columns: 70px 1fr 100px;
  }

  .promotion-slogan {
    display: none;
  }
}

@media (max-width: 650px) {
  .top-header {
    height: auto;
  }

  .top-inner {
    padding: 10px 0;
    flex-wrap: wrap;
  }

  .brand {
    font-size: 23px;
  }

  .brand-symbol {
    font-size: 30px;
  }

  .main-nav {
    order: 3;
    width: 100%;
    justify-content: center;
    overflow-x: auto;
    gap: 20px;
  }

  .main-nav a,
  .main-nav .invitation-nav-link {
    padding: 8px 0;
    white-space: nowrap;
  }

  .account-actions {
    gap: 5px;
  }

  .login-link,
  .register-link {
    padding: 8px 11px;
    font-size: 10px;
  }

  .hero-inner {
    grid-template-columns: 1fr;
    text-align: center;
    padding: 35px 0 15px;
  }

  .hero-brand {
    font-size: 65px;
    text-align: center;
  }

  .hero-copy h1 {
    font-size: 29px;
  }

  .hero-copy > p {
    font-size: 13px;
  }

  .hero-buttons {
    justify-content: center;
  }

  .hero-art {
    height: 300px;
  }

  .hero-phone {
    width: 120px;
    height: 240px;
  }

  .hero-message {
    font-size: 14px;
    top: 45px;
  }

  .orbit-one {
    width: 260px;
    height: 180px;
  }

  .plans-section {
    padding: 30px 5%;
  }

  .section-title h2 {
    font-size: 23px;
  }

  .plans-container {
    grid-template-columns: 1fr;
    gap: 35px;
  }

  .subscription-card {
    padding: 25px 18px 17px;
  }

  .product-area {
    grid-template-columns: 40% 60%;
  }

  .product-phone {
    width: 110px;
    height: 175px;
  }

  .steps-container {
    grid-template-columns: 1fr;
    gap: 15px;
  }

  .step-item {
    padding: 8px;
  }

  .promotion-content {
    grid-template-columns: 55px 1fr;
    padding: 20px;
    gap: 10px;
  }

  .gift-icon {
    font-size: 42px;
  }

  .promotion-copy h2 {
    font-size: 21px;
  }

  .promo-phone-shape {
    display: none;
  }

  .faq-section {
    grid-template-columns: 1fr;
    padding: 20px 5%;
  }

  .footer-top {
    flex-direction: column;
    text-align: center;
  }

  .footer-top nav {
    justify-content: center;
  }

  .footer-bottom {
    flex-direction: column;
    gap: 8px;
    text-align: center;
  }
}

.plan-product-image {
  width: 100%;
  height: 230px;
  margin: 10px auto 20px;
  display: flex;
  justify-content: center;
  align-items: center;
  overflow: hidden;
  background: #f6f7fa;
  border-radius: 14px;
}

.plan-product-image img {
  display: block;
  width: 100%;
  height: 100%;
  padding: 10px;
  object-fit: contain;
}

</style>
