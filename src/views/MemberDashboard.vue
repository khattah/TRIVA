<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import {
  acceptPurchaseQuote,
  getCurrentProfile,
  getCurrentUser,
  isBackendConfigured,
  listMyInstallments,
  listMyOrders,
  listMyPaymentRecords,
  listMyPurchaseRequests,
  signOut,
} from '../lib/backend'

const router = useRouter()
const profile = ref(null)
const user = ref(null)
const requests = ref([])
const orders = ref([])
const payments = ref([])
const installments = ref([])
const loading = ref(true)
const workingId = ref('')
const error = ref('')
const notice = ref('')

const statuses = {
  submitted: 'تم استلام الطلب',
  quoted: 'عرض السعر جاهز',
  accepted: 'طلب إعداد الاتفاقية',
  declined: 'لم تتم الموافقة على الطلب',
  cancelled: 'ملغي',
  converted: 'تم إنشاء سجل البيع',
  awaiting_contract: 'بانتظار الاتفاقية',
  awaiting_payment: 'بانتظار الدفعة',
  processing: 'قيد التجهيز',
  shipped: 'تم الشحن',
  completed: 'مكتمل',
}

function formatOmr(value) {
  if (value === null || value === undefined) return '—'
  return Number(value).toLocaleString('en-OM', {
    minimumFractionDigits: 3,
    maximumFractionDigits: 3,
  }) + ' ر.ع.'
}

function formatDate(value) {
  return new Date(value).toLocaleDateString('ar-OM', { dateStyle: 'medium' })
}

async function loadDashboard() {
  loading.value = true
  error.value = ''
  try {
    if (!isBackendConfigured()) {
      throw new Error('لم يتم إعداد قاعدة بيانات TRIVA بعد. سيظهر حسابك وطلباتك هنا بعد إكمال إعداد Supabase.')
    }
    user.value = await getCurrentUser()
    if (!user.value) {
      await router.replace({ name: 'SignIn', query: { redirect: '/dashboard' } })
      return
    }
    profile.value = await getCurrentProfile()
    const results = await Promise.all([
      listMyPurchaseRequests(),
      listMyOrders(),
      listMyPaymentRecords(),
      listMyInstallments(),
    ])
    requests.value = results[0] || []
    orders.value = results[1] || []
    payments.value = results[2] || []
    installments.value = results[3] || []
  } catch (err) {
    error.value = err.message || 'تعذر تحميل بيانات الحساب.'
  } finally {
    loading.value = false
  }
}

async function requestContractPreparation(request) {
  workingId.value = request.id
  error.value = ''
  notice.value = ''
  try {
    await acceptPurchaseQuote(request.id)
    notice.value = 'تم تسجيل طلبك لإعداد الاتفاقية. لن يتم تحصيل أي مبلغ قبل مراجعة الاتفاقية وتوقيعها.'
    await loadDashboard()
  } catch (err) {
    error.value = err.message || 'تعذر تحديث الطلب.'
  } finally {
    workingId.value = ''
  }
}

async function logout() {
  await signOut()
  await router.replace('/')
}

onMounted(loadDashboard)
</script>

<template>
  <main class="dashboard-page" dir="rtl">
    <header class="dashboard-header">
      <RouterLink to="/" class="logo">TRI<span>VA</span></RouterLink>
      <nav>
        <RouterLink to="/">الرئيسية</RouterLink>
        <RouterLink to="/purchase-request">طلب عرض سعر</RouterLink>
        <RouterLink v-if="profile?.role === 'admin'" to="/admin/orders">إدارة الطلبات</RouterLink>
        <button type="button" @click="logout">تسجيل الخروج</button>
      </nav>
    </header>

    <section class="dashboard-container">
      <div class="welcome">
        <div>
          <span class="eyebrow">حساب العميل</span>
          <h1>مرحباً {{ profile?.full_name || user?.email || 'بك' }}</h1>
          <p>{{ user?.email || '' }}</p>
        </div>
        <RouterLink to="/purchase-request" class="primary-button">طلب عرض سعر جديد</RouterLink>
      </div>

      <p v-if="loading" class="notice">جارٍ تحميل حسابك…</p>
      <p v-if="error" class="alert error" role="alert">{{ error }}</p>
      <p v-if="notice" class="alert success" role="status">{{ notice }}</p>

      <template v-if="!loading && !error">
        <section class="panel">
          <div class="panel-heading">
            <h2>طلبات عروض الأسعار</h2>
            <span>{{ requests.length }} طلب</span>
          </div>
          <p v-if="requests.length === 0" class="empty">لم ترسل أي طلب حتى الآن.</p>
          <article v-for="request in requests" :key="request.id" class="record">
            <div class="record-heading">
              <strong>{{ request.requested_model }} · {{ request.storage_gb }} GB</strong>
              <span class="status">{{ statuses[request.status] || request.status }}</span>
            </div>
            <p class="muted">{{ request.color }} · {{ formatDate(request.created_at) }}</p>
            <div v-if="request.quoted_price_omr !== null" class="quote-details">
              <div><span>السعر</span><strong>{{ formatOmr(request.quoted_price_omr) }}</strong></div>
              <div><span>الدفعة الأولى</span><strong>{{ formatOmr(request.down_payment_omr) }}</strong></div>
              <div><span>الرصيد المتبقي</span><strong>{{ formatOmr(Number(request.quoted_price_omr) - Number(request.down_payment_omr)) }}</strong></div>
              <div><span>الأقساط</span><strong>{{ request.installment_count || 'دفعة كاملة' }} {{ request.installment_frequency === 'annually' ? 'سنوي' : request.installment_frequency === 'quarterly' ? 'ربع سنوي' : request.installment_frequency === 'monthly' ? 'شهري' : '' }}</strong></div>
            </div>
            <p v-if="request.admin_note" class="admin-note">ملاحظة من TRIVA: {{ request.admin_note }}</p>
            <button
              v-if="request.status === 'quoted'"
              type="button"
              class="secondary-button"
              :disabled="workingId === request.id"
              @click="requestContractPreparation(request)"
            >
              {{ workingId === request.id ? 'جارٍ الإرسال…' : 'طلب إعداد الاتفاقية' }}
            </button>
            <p v-if="request.status === 'accepted'" class="muted">
              وصل طلبك إلى فريق TRIVA لإعداد الاتفاقية ومراجعة الشروط.
            </p>
          </article>
        </section>

        <section class="panel">
          <div class="panel-heading">
            <h2>أوامر البيع</h2>
            <span>{{ orders.length }} سجل</span>
          </div>
          <p v-if="orders.length === 0" class="empty">لا توجد أوامر بيع حتى الآن. سيظهر سجل البيع بعد إعداد الاتفاقية.</p>
          <article v-for="order in orders" :key="order.id" class="record">
            <div class="record-heading">
              <strong>{{ order.order_number }}</strong>
              <span class="status">{{ statuses[order.status] || order.status }}</span>
            </div>
            <p>{{ order.model }} · {{ order.storage_gb }} GB · {{ order.color }}</p>
            <div class="quote-details">
              <div><span>السعر الإجمالي</span><strong>{{ formatOmr(order.total_price_omr) }}</strong></div>
              <div><span>الدفعة الأولى</span><strong>{{ formatOmr(order.down_payment_omr) }}</strong></div>
              <div><span>الرصيد</span><strong>{{ formatOmr(order.balance_omr) }}</strong></div>
              <div><span>عدد الأقساط</span><strong>{{ order.installment_count }}</strong></div>
            </div>
            <p class="muted">تاريخ الطلب: {{ formatDate(order.created_at) }}</p>
          </article>
        </section>

        <section class="panel">
          <div class="panel-heading"><h2>سجل المدفوعات</h2><span>{{ payments.length }} عملية</span></div>
          <p v-if="payments.length === 0" class="empty">لا توجد مدفوعات مسجلة.</p>
          <div v-for="payment in payments" :key="payment.id" class="simple-row">
            <span>{{ payment.payment_type }} · {{ payment.method }} · {{ payment.status }}</span>
            <strong>{{ formatOmr(payment.amount_omr) }}</strong>
          </div>
        </section>

        <section class="panel">
          <div class="panel-heading"><h2>جدول الأقساط</h2><span>{{ installments.length }} قسط</span></div>
          <p v-if="installments.length === 0" class="empty">لا يوجد جدول أقساط معتمد بعد.</p>
          <div v-for="item in installments" :key="item.id" class="simple-row">
            <span>القسط {{ item.sequence_number }} · {{ formatDate(item.due_date) }} · {{ item.status }}</span>
            <strong>{{ formatOmr(item.amount_omr) }}</strong>
          </div>
        </section>
      </template>
    </section>
    <footer>© {{ new Date().getFullYear() }} TRIVA</footer>
  </main>
</template>

<style scoped>
.dashboard-page{min-height:100vh;background:#f5f6fa;color:#17243b}
.dashboard-header{display:flex;justify-content:space-between;align-items:center;padding:20px 7%;background:#101d35}
.logo{color:white;font-size:27px;font-weight:900;letter-spacing:2px}.logo span{color:#d8ad62}
.dashboard-header nav{display:flex;align-items:center;gap:20px;flex-wrap:wrap}
.dashboard-header nav a,.dashboard-header nav button{color:white;text-decoration:none;font:inherit;font-size:13px;background:transparent;border:0;cursor:pointer}
.dashboard-container{width:min(1120px,92%);margin:38px auto}
.welcome{display:flex;justify-content:space-between;align-items:center;gap:20px;margin-bottom:28px}
.eyebrow{color:#c07a38;font-size:13px;font-weight:800}.welcome h1{font-size:30px;margin:8px 0}.welcome p,.muted{color:#7a8597;font-size:12px}
.primary-button,.secondary-button{display:inline-block;padding:12px 18px;border:0;border-radius:9px;background:#e87924;color:white;font:inherit;font-size:13px;font-weight:900;cursor:pointer;text-align:center}
.secondary-button{background:#152441}.secondary-button:disabled{opacity:.6;cursor:wait}
.panel{margin:18px 0;padding:22px;background:#fff;border:1px solid #e6eaf0;border-radius:14px;box-shadow:0 5px 20px #15213a0a}
.panel-heading,.record-heading{display:flex;justify-content:space-between;align-items:center;gap:15px}
.panel-heading h2{font-size:18px}.panel-heading span{font-size:12px;color:#778295}
.record{padding:17px 0;border-top:1px solid #edf0f4;margin-top:12px}
.record-heading strong{font-size:15px}.status{padding:6px 10px;border-radius:18px;background:#eef2f7;color:#46536b;font-size:11px;font-weight:800}
.record .muted{margin-top:7px}
.quote-details{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;margin:15px 0}
.quote-details div{padding:12px;border-radius:9px;background:#f7f8fa}
.quote-details span,.quote-details strong{display:block}.quote-details span{font-size:11px;color:#778295}.quote-details strong{margin-top:6px;font-size:13px}
.admin-note{margin:10px 0;color:#6d5a32;font-size:12px;line-height:1.8}
.simple-row{display:flex;justify-content:space-between;gap:16px;padding:13px 0;border-top:1px solid #edf0f4;font-size:12px}
.simple-row strong{white-space:nowrap}
.empty,.notice{padding:15px;color:#778295;font-size:13px;text-align:center;line-height:1.8}
.alert{padding:13px;border-radius:9px;font-size:13px}.alert.error{background:#fff0ef;color:#a12e27}.alert.success{background:#edf8f1;color:#21613c}
footer{text-align:center;padding:25px;color:#8992a2;font-size:12px}
@media(max-width:700px){.dashboard-header,.welcome{flex-direction:column;align-items:flex-start}.dashboard-header nav{justify-content:center}.quote-details{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:450px){.dashboard-header{padding:18px 5%}.dashboard-container{margin:25px auto}.panel{padding:15px}.quote-details{grid-template-columns:1fr}.record-heading{align-items:flex-start;flex-direction:column}}
</style>
