<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import {
  createSalesOrderFromAcceptedRequest,
  listAllPurchaseRequests,
  updatePurchaseQuote,
  updatePurchaseRequestStatus,
} from '../lib/backend'

const requests = ref([])
const quotes = ref({})
const loading = ref(true)
const savingId = ref('')
const error = ref('')
const notice = ref('')

function setQuoteForms(rows) {
  const next = {}
  for (const item of rows) {
    next[item.id] = {
      price: item.quoted_price_omr ?? '',
      deposit: item.down_payment_omr ?? '',
      installmentCount: item.installment_count ?? 3,
      installmentFrequency: item.installment_frequency || 'annually',
      adminNote: item.admin_note || '',
    }
  }
  quotes.value = next
}

async function loadRequests() {
  loading.value = true
  error.value = ''
  try {
    requests.value = await listAllPurchaseRequests()
    setQuoteForms(requests.value)
  } catch (err) {
    error.value = err.message || 'تعذر تحميل الطلبات.'
  } finally {
    loading.value = false
  }
}

async function saveQuote(item) {
  const form = quotes.value[item.id]
  error.value = ''
  notice.value = ''
  if (!form || Number(form.price) <= 0 || Number(form.deposit) < 0 || Number(form.deposit) > Number(form.price)) {
    error.value = 'تحقق من السعر والدفعة الأولى.'
    return
  }
  const balance = Number((Number(form.price) - Number(form.deposit)).toFixed(3))
  if (balance > 0 && (!Number.isInteger(Number(form.installmentCount)) || Number(form.installmentCount) < 1)) {
    error.value = 'أدخل عدد أقساط صحيحاً للرصيد المتبقي.'
    return
  }

  savingId.value = item.id
  try {
    await updatePurchaseQuote(item.id, {
      price: Number(form.price),
      deposit: Number(form.deposit),
      installmentCount: balance === 0 ? 0 : Number(form.installmentCount),
      installmentFrequency: balance === 0 ? null : form.installmentFrequency,
      adminNote: form.adminNote,
    })
    notice.value = 'تم حفظ عرض السعر.'
    await loadRequests()
  } catch (err) {
    error.value = err.message || 'تعذر حفظ عرض السعر.'
  } finally {
    savingId.value = ''
  }
}

async function changeStatus(item, status) {
  savingId.value = item.id
  error.value = ''
  notice.value = ''
  try {
    await updatePurchaseRequestStatus(item.id, status)
    notice.value = 'تم تحديث حالة الطلب.'
    await loadRequests()
  } catch (err) {
    error.value = err.message || 'تعذر تحديث حالة الطلب.'
  } finally {
    savingId.value = ''
  }
}

async function createOrder(item) {
  savingId.value = item.id
  error.value = ''
  notice.value = ''
  try {
    const orderId = await createSalesOrderFromAcceptedRequest(item.id)
    notice.value = 'تم إنشاء سجل البيع بحالة انتظار الاتفاقية. رقم السجل: ' + String(orderId)
    await loadRequests()
  } catch (err) {
    error.value = err.message || 'تعذر إنشاء سجل البيع.'
  } finally {
    savingId.value = ''
  }
}

function statusLabel(status) {
  return ({
    submitted: 'طلب جديد',
    quoted: 'تم إرسال عرض السعر',
    accepted: 'طلب إعداد الاتفاقية',
    declined: 'مرفوض',
    cancelled: 'ملغي',
    converted: 'تم إنشاء سجل البيع',
  })[status] || status
}

function formatDate(value) {
  return new Date(value).toLocaleString('ar-OM', { dateStyle: 'medium', timeStyle: 'short' })
}
onMounted(loadRequests)
</script>

<template>
  <main class="admin-page" dir="rtl">
    <header class="topbar">
      <RouterLink to="/" class="brand">TRIVA</RouterLink>
      <nav>
        <RouterLink to="/dashboard">لوحة العضو</RouterLink>
        <RouterLink to="/">عرض الموقع</RouterLink>
      </nav>
    </header>

    <section class="content">
      <div class="heading">
        <div>
          <span>إدارة المبيعات</span>
          <h1>طلبات عروض الأسعار</h1>
          <p>راجع طلبات العملاء وأدخل عرض سعر واضحاً قبل إعداد الاتفاقية.</p>
        </div>
        <button class="refresh" type="button" @click="loadRequests" :disabled="loading">تحديث</button>
      </div>

      <p v-if="error" class="alert error" role="alert">{{ error }}</p>
      <p v-if="notice" class="alert success" role="status">{{ notice }}</p>
      <p v-if="loading" class="empty">جارٍ تحميل الطلبات…</p>
      <p v-else-if="requests.length === 0" class="empty">لا توجد طلبات شراء حتى الآن.</p>

      <article v-for="item in requests" :key="item.id" class="request-card">
        <div class="request-heading">
          <div>
            <strong>{{ item.requested_model }} · {{ item.storage_gb }} GB</strong>
            <span>{{ item.color }} · {{ formatDate(item.created_at) }}</span>
          </div>
          <span class="status">{{ statusLabel(item.status) }}</span>
        </div>

        <div class="meta">
          <span>رقم الطلب: <code>{{ item.id }}</code></span>
          <span>رقم العضو: <code>{{ item.user_id }}</code></span>
          <span>الهاتف: {{ item.contact_phone }}</span>
        </div>
        <p v-if="item.customer_note" class="customer-note">ملاحظة العميل: {{ item.customer_note }}</p>

        <div v-if="item.status !== 'converted' && item.status !== 'declined' && item.status !== 'cancelled'" class="quote-form">
          <h2>عرض السعر والدفعة</h2>
          <div class="fields">
            <label>السعر الإجمالي (ر.ع.)
              <input v-model="quotes[item.id].price" type="number" min="0.001" step="0.001">
            </label>
            <label>الدفعة الأولى (ر.ع.)
              <input v-model="quotes[item.id].deposit" type="number" min="0" step="0.001">
            </label>
            <label>عدد الأقساط
              <input v-model.number="quotes[item.id].installmentCount" type="number" min="1" max="60">
            </label>
            <label>تكرار الأقساط
              <select v-model="quotes[item.id].installmentFrequency">
                <option value="monthly">شهري</option>
                <option value="quarterly">ربع سنوي</option>
                <option value="annually">سنوي</option>
              </select>
            </label>
          </div>
          <label class="wide">ملاحظة داخلية أو توضيح للعميل
            <textarea v-model="quotes[item.id].adminNote" rows="2" maxlength="1000"></textarea>
          </label>
          <div class="actions">
            <button type="button" class="primary" :disabled="savingId === item.id" @click="saveQuote(item)">حفظ وإرسال عرض السعر</button>
            <button v-if="item.status === 'submitted' || item.status === 'quoted'" type="button" class="danger" :disabled="savingId === item.id" @click="changeStatus(item,'declined')">رفض الطلب</button>
            <button v-if="item.status === 'accepted'" type="button" class="primary" :disabled="savingId === item.id" @click="createOrder(item)">إنشاء سجل بيع بانتظار الاتفاقية</button>
          </div>
          <p class="hint">إنشاء سجل البيع لا يوقّع العقد ولا يحصّل أي دفعة. يجب توثيق الاتفاقية والتحقق من الشروط قبل تحصيل الأموال.</p>
        </div>

        <div v-if="item.quoted_price_omr !== null" class="saved-quote">
          العرض المحفوظ: {{ Number(item.quoted_price_omr).toFixed(3) }} ر.ع.
          · الدفعة الأولى: {{ Number(item.down_payment_omr).toFixed(3) }} ر.ع.
          · الرصيد: {{ (Number(item.quoted_price_omr) - Number(item.down_payment_omr)).toFixed(3) }} ر.ع.
        </div>
      </article>
    </section>
    <footer>TRIVA · لوحة الإدارة</footer>
  </main>
</template>

<style scoped>
.admin-page{min-height:100vh;background:#f5f6fa;color:#18243b}
.topbar{height:76px;padding:0 7%;background:#101d35;display:flex;align-items:center;justify-content:space-between}
.brand{color:#fff;font-weight:900;font-size:26px;letter-spacing:2px}
.topbar nav{display:flex;gap:20px}.topbar nav a{color:#fff;font-size:13px}
.content{width:min(1120px,92%);margin:40px auto}
.heading{display:flex;justify-content:space-between;align-items:center;gap:20px;margin-bottom:25px}
.heading span{color:#dd7a32;font-size:13px;font-weight:800}
.heading h1{font-size:30px;margin:5px 0}
.heading p{color:#6e788b;font-size:13px}
.refresh,.primary,.danger{border:0;border-radius:8px;padding:11px 17px;font:inherit;font-weight:800;cursor:pointer}
.refresh{background:#e8edf5;color:#24334c}
.primary{background:#e87924;color:white}.danger{background:#fff0ef;color:#a12e27}
button:disabled{opacity:.55;cursor:wait}
.request-card{padding:22px;margin:18px 0;background:white;border:1px solid #e6eaf0;border-radius:14px;box-shadow:0 6px 20px #10203d09}
.request-heading{display:flex;justify-content:space-between;gap:15px;align-items:center}
.request-heading strong,.request-heading span{display:block}.request-heading strong{font-size:17px}.request-heading div span{margin-top:5px;color:#7b8494;font-size:12px}
.status{padding:6px 10px;border-radius:18px;background:#f0f3f8;color:#44516a;font-size:11px;font-weight:800}
.meta{display:flex;flex-wrap:wrap;gap:15px;margin:18px 0;color:#6a7487;font-size:12px}
.meta code{max-width:240px;overflow-wrap:anywhere;color:#35445e}
.customer-note{margin:10px 0;color:#56647a;font-size:13px}
.quote-form{padding-top:18px;border-top:1px solid #edf0f4}
.quote-form h2{font-size:16px;margin-bottom:15px}
.fields{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px}
label{display:block;color:#344054;font-size:12px;font-weight:800}
input,select,textarea{display:block;width:100%;margin-top:7px;padding:10px;border:1px solid #dce2eb;border-radius:8px;background:#fff;font:inherit;color:#18243b}
.wide{margin-top:12px}.actions{display:flex;flex-wrap:wrap;gap:10px;margin-top:15px}
.hint{margin-top:13px;color:#798397;font-size:11px;line-height:1.8}
.saved-quote{margin-top:16px;padding:11px;border-radius:8px;background:#f6f8fb;color:#3d4d65;font-size:12px}
.alert,.empty{padding:14px;border-radius:10px;background:#fff;text-align:center;font-size:13px}
.alert.error{background:#fff0ef;color:#a12e27}.alert.success{background:#edf8f1;color:#20613c}
footer{text-align:center;padding:24px;color:#8992a2;font-size:12px}
@media(max-width:760px){.fields{grid-template-columns:repeat(2,minmax(0,1fr))}.heading{align-items:flex-start;flex-direction:column}}
@media(max-width:480px){.fields{grid-template-columns:1fr}.request-heading{align-items:flex-start;flex-direction:column}.meta{flex-direction:column;gap:7px}.request-card{padding:15px}}
</style>
