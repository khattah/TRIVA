<script setup>
import { ref } from 'vue'
import { RouterLink, useRouter, useRoute } from 'vue-router'
import { createPurchaseRequest } from '../lib/backend'

const router = useRouter()
const route = useRoute()
const validModels = ['iPhone 18', 'iPhone 18 Pro', 'iPhone 18 Pro Max']
const validStorage = ['256', '512', '1024', '2048']
const validColors = ['Light Blue', 'Black', 'Silver', 'Burgundy']
const requestedModel = typeof route.query.model === 'string' ? route.query.model : ''
const requestedStorage = typeof route.query.storage === 'string' ? route.query.storage : ''
const requestedColor = typeof route.query.color === 'string' ? route.query.color : ''
const model = ref(validModels.includes(requestedModel) ? requestedModel : 'iPhone 18 Pro Max')
const storageGb = ref(validStorage.includes(requestedStorage) ? requestedStorage : '256')
const color = ref(validColors.includes(requestedColor) ? requestedColor : 'Burgundy')
const phone = ref('')
const note = ref('')
const loading = ref(false)
const error = ref('')
const saved = ref(false)
const requestNumber = ref('')

const models = ['iPhone 18', 'iPhone 18 Pro', 'iPhone 18 Pro Max']
const storageOptions = [
  { value: '256', label: '256 جيجابايت' },
  { value: '512', label: '512 جيجابايت' },
  { value: '1024', label: '1 تيرابايت' },
  { value: '2048', label: '2 تيرابايت' },
]
const colors = [
  { value: 'Light Blue', label: 'أزرق فاتح' },
  { value: 'Black', label: 'أسود' },
  { value: 'Silver', label: 'فضي' },
  { value: 'Burgundy', label: 'عنابي' },
]

async function submitRequest() {
  error.value = ''
  loading.value = true
  try {
    const result = await createPurchaseRequest({
      model: model.value,
      storageGb: Number(storageGb.value),
      color: color.value,
      phone: phone.value.trim(),
      note: note.value.trim(),
    })
    requestNumber.value = result?.id || ''
    saved.value = true
  } catch (err) {
    error.value = err.message || 'تعذر إرسال الطلب. حاول مرة أخرى.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main class="request-page" dir="rtl">
    <header class="topbar">
      <RouterLink to="/" class="logo">TRIVA</RouterLink>
      <nav>
        <RouterLink to="/">الرئيسية</RouterLink>
        <RouterLink to="/dashboard">حسابي</RouterLink>
      </nav>
    </header>

    <section class="content">
      <div class="intro">
        <span class="eyebrow">طلب شراء جهاز</span>
        <h1>اطلب عرض سعر لهاتفك</h1>
        <p>اختر الموديل والسعة واللون. سيراجع فريق TRIVA طلبك ويرسل لك عرضاً واضحاً قبل أي التزام أو دفع.</p>
      </div>

      <section v-if="!saved" class="form-card">
        <form @submit.prevent="submitRequest">
          <label for="model">موديل الهاتف</label>
          <select id="model" v-model="model" required>
            <option v-for="item in models" :key="item" :value="item">{{ item }}</option>
          </select>

          <label for="storage">السعة التخزينية</label>
          <select id="storage" v-model="storageGb" required>
            <option v-for="item in storageOptions" :key="item.value" :value="item.value">{{ item.label }}</option>
          </select>

          <label for="color">اللون</label>
          <select id="color" v-model="color" required>
            <option v-for="item in colors" :key="item.value" :value="item.value">{{ item.label }}</option>
          </select>

          <label for="phone">رقم التواصل</label>
          <input id="phone" v-model="phone" type="tel" autocomplete="tel" required placeholder="أدخل رقم الهاتف">

          <label for="note">ملاحظات إضافية (اختياري)</label>
          <textarea id="note" v-model="note" rows="4" maxlength="1000" placeholder="مثلاً: وقت مناسب للتواصل أو استفسار عن توفر الجهاز"></textarea>

          <div class="notice">
            هذا طلب عرض سعر فقط، وليس عملية شراء أو عقد تمويل. ستُعرض قيمة الجهاز وأي دفعة أولى ورصيد متبقٍ وجدول سداد مقترح بوضوح لمراجعتها قبل توقيع أي اتفاقية.
          </div>

          <p v-if="error" class="error" role="alert">{{ error }}</p>

          <button class="primary-button" type="submit" :disabled="loading">
            {{ loading ? 'جارٍ إرسال الطلب…' : 'إرسال طلب عرض السعر' }}
          </button>
        </form>
      </section>

      <section v-else class="success-card" aria-live="polite">
        <div class="success-icon">✓</div>
        <h2>تم استلام طلبك</h2>
        <p>تم حفظ طلب عرض السعر في حسابك. لن يتم تحصيل أي مبلغ الآن.</p>
        <code v-if="requestNumber">{{ requestNumber }}</code>
        <RouterLink to="/dashboard" class="primary-button">متابعة الطلب في حسابي</RouterLink>
      </section>
    </section>
    <footer>© {{ new Date().getFullYear() }} TRIVA</footer>
  </main>
</template>

<style scoped>
.request-page{min-height:100vh;background:#f5f6fa;color:#17243b}
.topbar{height:76px;padding:0 7%;display:flex;align-items:center;justify-content:space-between;background:#fff;border-bottom:1px solid #e7eaf0}
.logo{font-size:27px;font-weight:900;letter-spacing:2px;color:#e87924}
.topbar nav{display:flex;gap:22px}
.topbar nav a{color:#28364f;font-size:14px;font-weight:700}
.content{width:min(760px,92%);margin:55px auto}
.intro{text-align:center;margin-bottom:28px}
.eyebrow{color:#e87924;font-weight:800;font-size:13px}
.intro h1{font-size:clamp(28px,4vw,38px);margin:10px 0}
.intro p{color:#687386;line-height:1.9}
.form-card,.success-card{padding:30px;background:white;border:1px solid #e8ebf1;border-radius:18px;box-shadow:0 8px 30px #14243b0c}
label{display:block;margin:16px 0 7px;font-size:13px;font-weight:800}
input,select,textarea{width:100%;padding:13px;border:1px solid #dce2eb;border-radius:9px;background:#fff;font:inherit;color:#17243b}
input:focus,select:focus,textarea:focus{outline:2px solid #e8792433;border-color:#e87924}
textarea{resize:vertical}
.notice{margin:22px 0;padding:14px;border-radius:10px;background:#fff7ed;color:#805126;font-size:12px;line-height:1.9}
.primary-button{display:block;width:100%;padding:14px;border:0;border-radius:9px;background:#e87924;color:#fff;text-align:center;font:inherit;font-weight:900;cursor:pointer}
.primary-button:disabled{opacity:.65;cursor:wait}
.error{margin:12px 0;padding:12px;border-radius:8px;background:#fff0ef;color:#a32620;font-size:13px}
.success-card{text-align:center;padding:44px 28px}
.success-icon{display:grid;place-items:center;width:58px;height:58px;margin:0 auto 18px;border-radius:50%;background:#e5f6eb;color:#16824b;font-size:29px}
.success-card p{margin:12px 0 20px;color:#687386;line-height:1.8}
.success-card code{display:block;margin:0 0 20px;overflow-wrap:anywhere;color:#7b5a24;font-size:12px}
footer{text-align:center;padding:25px;color:#8992a2;font-size:12px}
@media(max-width:560px){.topbar{padding:0 5%}.content{margin:35px auto}.form-card{padding:20px}}
</style>
