<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import {
  createInstallmentRecord,
  createPendingPaymentRecord,
  createSalesOrderFromAcceptedRequest,
  listAllInstallments,
  listAllPaymentRecords,
  listAllPurchaseRequests,
  listAllSalesOrders,
  updatePurchaseQuote,
  updatePurchaseRequestStatus,
  updateSalesOrderStatus,
  updateInstallmentProgress,
  verifyPaymentRecord,
} from '../lib/backend'

const requests = ref([])
const orders = ref([])
const payments = ref([])
const installments = ref([])
const quotes = ref({})
const paymentDrafts = ref({})
const installmentDrafts = ref({})
const paidDrafts = ref({})
const loading = ref(true)
const savingId = ref('')
const error = ref('')
const notice = ref('')

function setForms() {
  const nextQuotes = {}
  for (const item of requests.value) {
    nextQuotes[item.id] = {
      price: item.quoted_price_omr ?? '',
      deposit: item.down_payment_omr ?? '',
      installmentCount: item.installment_count ?? 3,
      installmentFrequency: item.installment_frequency || 'annually',
      adminNote: item.admin_note || '',
    }
  }
  quotes.value = nextQuotes

  const nextPaid = {}
  for (const item of installments.value) {
    nextPaid[item.id] = item.paid_amount_omr
  }
  paidDrafts.value = nextPaid

  const nextPayments = {}
  const nextInstallments = {}
  for (const order of orders.value) {
    const paymentsForOrder = payments.value.filter(item => item.order_id === order.id && !['failed', 'refunded'].includes(item.status))
    const registered = paymentsForOrder.reduce((sum, item) => sum + Number(item.amount_omr), 0)
    nextPayments[order.id] = {
      amount: '',
      paymentType: 'deposit',
      method: 'bank_transfer',
      reference: '',
      remaining: Math.max(0, Number(order.total_price_omr) - registered),
    }

    const scheduleForOrder = installments.value.filter(item => item.order_id === order.id)
    nextInstallments[order.id] = {
      sequenceNumber: scheduleForOrder.length + 1,
      amount: '',
      dueDate: '',
    }
  }
  paymentDrafts.value = nextPayments
  installmentDrafts.value = nextInstallments
}

async function loadData() {
  loading.value = true
  error.value = ''
  try {
    const [requestRows, orderRows, paymentRows, installmentRows] = await Promise.all([
      listAllPurchaseRequests(),
      listAllSalesOrders(),
      listAllPaymentRecords(),
      listAllInstallments(),
    ])
    requests.value = requestRows || []
    orders.value = orderRows || []
    payments.value = paymentRows || []
    installments.value = installmentRows || []
    setForms()
  } catch (err) {
    error.value = err.message || 'تعذر تحميل بيانات الإدارة.'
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
    notice.value = 'تم حفظ عرض السعر وإتاحته للعميل.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر حفظ عرض السعر.'
  } finally {
    savingId.value = ''
  }
}

async function changeRequestStatus(item, status) {
  savingId.value = item.id
  error.value = ''
  notice.value = ''
  try {
    await updatePurchaseRequestStatus(item.id, status)
    notice.value = 'تم تحديث حالة الطلب.'
    await loadData()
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
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر إنشاء سجل البيع.'
  } finally {
    savingId.value = ''
  }
}

async function recordPayment(order) {
  const form = paymentDrafts.value[order.id]
  error.value = ''
  notice.value = ''
  const amount = Number(form?.amount)
  if (!Number.isFinite(amount) || amount <= 0 || amount > form.remaining) {
    error.value = 'أدخل مبلغاً صحيحاً لا يتجاوز الرصيد غير المسجل.'
    return
  }
  savingId.value = order.id
  try {
    await createPendingPaymentRecord({
      orderId: order.id,
      amount,
      paymentType: form.paymentType,
      method: form.method,
      reference: form.reference,
    })
    notice.value = 'تم تسجيل الدفعة بحالة انتظار التحقق. لا تعتبر مدفوعة حتى يتم التحقق من مرجعها.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر تسجيل الدفعة.'
  } finally {
    savingId.value = ''
  }
}

async function verifyPayment(payment) {
  savingId.value = payment.id
  error.value = ''
  notice.value = ''
  try {
    await verifyPaymentRecord(payment.id)
    notice.value = 'تم تأكيد الدفعة وتسجيل وقت التحقق.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر تأكيد الدفعة.'
  } finally {
    savingId.value = ''
  }
}

async function addInstallment(order) {
  const form = installmentDrafts.value[order.id]
  error.value = ''
  notice.value = ''
  const amount = Number(form?.amount)
  const previousTotal = installments.value
    .filter(item => item.order_id === order.id)
    .reduce((sum, item) => sum + Number(item.amount_omr), 0)
  const remaining = Number(order.balance_omr) - previousTotal
  if (!Number.isInteger(Number(form?.sequenceNumber)) || Number(form.sequenceNumber) < 1) {
    error.value = 'أدخل رقم قسط صحيحاً.'
    return
  }
  if (!Number.isFinite(amount) || amount <= 0 || amount > remaining) {
    error.value = 'تحقق من مبلغ القسط؛ لا يمكن أن يتجاوز الرصيد المتبقي في جدول العقد.'
    return
  }
  if (!form.dueDate) {
    error.value = 'حدد تاريخ استحقاق القسط.'
    return
  }

  savingId.value = order.id
  try {
    await createInstallmentRecord({
      orderId: order.id,
      sequenceNumber: Number(form.sequenceNumber),
      amount,
      dueDate: form.dueDate,
    })
    notice.value = 'تمت إضافة القسط إلى السجل.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر إضافة القسط.'
  } finally {
    savingId.value = ''
  }
}

async function setOrderStatus(order, status) {
  savingId.value = order.id
  error.value = ''
  notice.value = ''
  try {
    await updateSalesOrderStatus(order.id, status)
    notice.value = 'تم تحديث حالة سجل البيع.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر تحديث حالة سجل البيع.'
  } finally {
    savingId.value = ''
  }
}

async function saveInstallmentProgress(item) {
  const amount = Number(paidDrafts.value[item.id])
  if (!Number.isFinite(amount) || amount < 0 || amount > Number(item.amount_omr)) {
    error.value = 'المبلغ المسدد يجب أن يكون بين صفر وقيمة القسط.'
    return
  }
  savingId.value = item.id
  error.value = ''
  notice.value = ''
  try {
    await updateInstallmentProgress(item.id, amount, item.amount_omr)
    notice.value = 'تم تحديث حالة سداد القسط.'
    await loadData()
  } catch (err) {
    error.value = err.message || 'تعذر تحديث القسط.'
  } finally {
    savingId.value = ''
  }
}

function statusLabel(status) {
  return ({
    submitted: 'طلب جديد',
    quoted: 'عرض السعر مرسل',
    accepted: 'طلب إعداد الاتفاقية',
    declined: 'مرفوض',
    cancelled: 'ملغي',
    converted: 'تم إنشاء سجل البيع',
    awaiting_contract: 'بانتظار الاتفاقية',
    awaiting_payment: 'بانتظار الدفعة',
    processing: 'قيد التجهيز',
    shipped: 'تم الشحن',
    completed: 'مكتمل',
    pending: 'بانتظار التحقق',
    verified: 'تم التحقق',
    failed: 'فاشلة',
    refunded: 'مستردة',
    scheduled: 'مجدول',
    partially_paid: 'مدفوع جزئياً',
    paid: 'مدفوع',
    overdue: 'متأخر',
    waived: 'معفى',
  })[status] || status
}

function formatOmr(value) {
  return Number(value).toLocaleString('en-OM', { minimumFractionDigits: 3, maximumFractionDigits: 3 }) + ' ر.ع.'
}
function formatDate(value) {
  return new Date(value).toLocaleDateString('ar-OM', { dateStyle: 'medium' })
}

onMounted(loadData)
</script>

<template>
  <main class="admin-page" dir="rtl">
    <header class="topbar">
      <RouterLink to="/" class="brand">TRIVA</RouterLink>
      <nav>
        <RouterLink to="/dashboard">لوحة العضو</RouterLink>
        <RouterLink to="/">عرض الموقع</RouterLink>
        <button type="button" @click="loadData" :disabled="loading">تحديث</button>
      </nav>
    </header>

    <section class="content">
      <div class="heading">
        <div>
          <span>إدارة المبيعات</span>
          <h1>طلبات العملاء وسجلات البيع</h1>
          <p>أصدر عروض الأسعار، جهّز سجلات البيع، ثم سجل الدفعات والأقساط بعد الاتفاق والتحقق.</p>
        </div>
      </div>

      <p v-if="error" class="alert error" role="alert">{{ error }}</p>
      <p v-if="notice" class="alert success" role="status">{{ notice }}</p>
      <p v-if="loading" class="empty">جارٍ تحميل البيانات…</p>

      <template v-else>
        <h2 class="section-title">طلبات عروض الأسعار ({{ requests.length }})</h2>
        <p v-if="requests.length === 0" class="empty">لا توجد طلبات شراء حتى الآن.</p>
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
            <h3>عرض السعر والدفعة</h3>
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
              <button v-if="item.status === 'submitted' || item.status === 'quoted'" type="button" class="danger" :disabled="savingId === item.id" @click="changeRequestStatus(item,'declined')">رفض الطلب</button>
              <button v-if="item.status === 'accepted'" type="button" class="primary" :disabled="savingId === item.id" @click="createOrder(item)">إنشاء سجل بيع بانتظار الاتفاقية</button>
            </div>
            <p class="hint">إنشاء سجل البيع لا يوقّع العقد ولا يحصّل أي دفعة. يجب توثيق الاتفاقية ومراجعة الشروط قبل تحصيل الأموال.</p>
          </div>

          <div v-if="item.quoted_price_omr !== null" class="saved-quote">
            العرض المحفوظ: {{ formatOmr(item.quoted_price_omr) }}
            · الدفعة الأولى: {{ formatOmr(item.down_payment_omr) }}
            · الرصيد: {{ formatOmr(Number(item.quoted_price_omr) - Number(item.down_payment_omr)) }}
          </div>
        </article>

        <h2 class="section-title">سجلات البيع والمدفوعات ({{ orders.length }})</h2>
        <p v-if="orders.length === 0" class="empty">تظهر سجلات البيع بعد طلب العميل إعداد الاتفاقية.</p>
        <article v-for="order in orders" :key="order.id" class="request-card order-card">
          <div class="request-heading">
            <div>
              <strong>{{ order.order_number }} · {{ order.model }} · {{ order.storage_gb }} GB</strong>
              <span>{{ formatDate(order.created_at) }} · {{ order.color }}</span>
            </div>
            <span class="status">{{ statusLabel(order.status) }}</span>
          </div>

          <div class="order-summary">
            <div><span>القيمة الإجمالية</span><strong>{{ formatOmr(order.total_price_omr) }}</strong></div>
            <div><span>الدفعة الأولى</span><strong>{{ formatOmr(order.down_payment_omr) }}</strong></div>
            <div><span>الرصيد</span><strong>{{ formatOmr(order.balance_omr) }}</strong></div>
            <div><span>عدد الأقساط</span><strong>{{ order.installment_count }}</strong></div>
          </div>

          <label class="status-control">حالة سجل البيع
            <select :value="order.status" @change="setOrderStatus(order,$event.target.value)" :disabled="savingId === order.id">
              <option value="awaiting_contract">بانتظار الاتفاقية</option>
              <option value="awaiting_payment">بانتظار الدفعة</option>
              <option value="processing">قيد التجهيز</option>
              <option value="shipped">تم الشحن</option>
              <option value="completed">مكتمل</option>
              <option value="cancelled">ملغي</option>
            </select>
          </label>

          <div class="ledger-section">
            <h3>تسجيل دفعة للتحقق</h3>
            <div class="fields">
              <label>المبلغ (ر.ع.)
                <input v-model="paymentDrafts[order.id].amount" type="number" min="0.001" step="0.001">
              </label>
              <label>نوع الدفعة
                <select v-model="paymentDrafts[order.id].paymentType">
                  <option value="deposit">دفعة أولى</option>
                  <option value="installment">قسط</option>
                  <option value="full_payment">سداد كامل</option>
                </select>
              </label>
              <label>طريقة الدفع
                <select v-model="paymentDrafts[order.id].method">
                  <option value="bank_transfer">تحويل بنكي</option>
                  <option value="cash">نقداً</option>
                  <option value="ompay">OMPAY (تحقق يدوي)</option>
                  <option value="other">أخرى</option>
                </select>
              </label>
              <label>مرجع العملية
                <input v-model="paymentDrafts[order.id].reference" type="text" maxlength="120">
              </label>
            </div>
            <p class="hint">المتبقي غير المسجل: {{ formatOmr(paymentDrafts[order.id].remaining) }}. تُضاف الدفعة أولاً كـ«بانتظار التحقق».</p>
            <button class="primary" type="button" :disabled="savingId === order.id" @click="recordPayment(order)">تسجيل الدفعة</button>
          </div>

          <div class="ledger-section">
            <h3>سجل المدفوعات</h3>
            <p v-if="payments.filter(p => p.order_id === order.id).length === 0" class="empty small">لا توجد دفعات مسجلة.</p>
            <div v-for="payment in payments.filter(p => p.order_id === order.id)" :key="payment.id" class="ledger-row">
              <div>
                <strong>{{ formatOmr(payment.amount_omr) }} · {{ payment.payment_type }}</strong>
                <span>{{ payment.method }} · {{ statusLabel(payment.status) }} · {{ payment.provider_reference || 'بدون مرجع' }}</span>
              </div>
              <button v-if="payment.status === 'pending'" class="verify" type="button" :disabled="savingId === payment.id" @click="verifyPayment(payment)">تأكيد بعد التحقق</button>
            </div>
          </div>

          <div class="ledger-section">
            <h3>جدول الأقساط المعتمد</h3>
            <div class="fields">
              <label>رقم القسط
                <input v-model.number="installmentDrafts[order.id].sequenceNumber" type="number" min="1">
              </label>
              <label>المبلغ (ر.ع.)
                <input v-model="installmentDrafts[order.id].amount" type="number" min="0.001" step="0.001">
              </label>
              <label>تاريخ الاستحقاق
                <input v-model="installmentDrafts[order.id].dueDate" type="date">
              </label>
            </div>
            <button class="secondary" type="button" :disabled="savingId === order.id" @click="addInstallment(order)">إضافة قسط</button>
            <div v-for="item in installments.filter(i => i.order_id === order.id)" :key="item.id" class="ledger-row installment-row">
              <div>
                <strong>القسط {{ item.sequence_number }} · {{ formatOmr(item.amount_omr) }}</strong>
                <span>{{ formatDate(item.due_date) }} · {{ statusLabel(item.status) }}</span>
              </div>
              <div class="installment-progress">
                <input v-model="paidDrafts[item.id]" type="number" min="0" :max="item.amount_omr" step="0.001" aria-label="المبلغ المسدد">
                <button class="verify" type="button" :disabled="savingId === item.id" @click="saveInstallmentProgress(item)">حفظ السداد</button>
              </div>
            </div>
            <p class="hint">أدخل جدول الأقساط كما ورد في الاتفاقية الموقعة فقط. يجب أن يطابق مجموع الجدول الرصيد المتفق عليه.</p>
          </div>
        </article>
      </template>
    </section>
    <footer>TRIVA · لوحة الإدارة</footer>
  </main>
</template>

<style scoped>
.admin-page{min-height:100vh;background:#f5f6fa;color:#18243b}
.topbar{min-height:76px;padding:0 7%;background:#101d35;display:flex;align-items:center;justify-content:space-between}
.brand{color:#fff;font-weight:900;font-size:26px;letter-spacing:2px}
.topbar nav{display:flex;gap:20px;align-items:center}.topbar nav a,.topbar nav button{color:#fff;font-size:13px;background:transparent;border:0;cursor:pointer}
.content{width:min(1120px,92%);margin:40px auto}
.heading{display:flex;justify-content:space-between;align-items:center;gap:20px;margin-bottom:25px}
.heading span{color:#dd7a32;font-size:13px;font-weight:800}.heading h1{font-size:30px;margin:5px 0}.heading p{color:#6e788b;font-size:13px}
.section-title{margin:30px 0 14px;font-size:20px}
.request-card{padding:22px;margin:18px 0;background:white;border:1px solid #e6eaf0;border-radius:14px;box-shadow:0 6px 20px #10203d09}
.request-heading{display:flex;justify-content:space-between;gap:15px;align-items:center}
.request-heading strong,.request-heading span{display:block}.request-heading strong{font-size:16px}.request-heading div span{margin-top:5px;color:#7b8494;font-size:12px}
.status{padding:6px 10px;border-radius:18px;background:#f0f3f8;color:#44516a;font-size:11px;font-weight:800}
.meta{display:flex;flex-wrap:wrap;gap:15px;margin:18px 0;color:#6a7487;font-size:12px}
.meta code{max-width:240px;overflow-wrap:anywhere;color:#35445e}.customer-note{margin:10px 0;color:#56647a;font-size:13px}
.quote-form,.ledger-section{padding-top:18px;margin-top:18px;border-top:1px solid #edf0f4}
.quote-form h3,.ledger-section h3{font-size:15px;margin-bottom:14px}
.fields{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px}
label{display:block;color:#344054;font-size:12px;font-weight:800}
input,select,textarea{display:block;width:100%;margin-top:7px;padding:10px;border:1px solid #dce2eb;border-radius:8px;background:#fff;font:inherit;color:#18243b}
.wide{margin-top:12px}.actions{display:flex;flex-wrap:wrap;gap:10px;margin-top:15px}
.primary,.secondary,.danger,.verify,.refresh{border:0;border-radius:8px;padding:11px 17px;font:inherit;font-weight:800;cursor:pointer}
.primary{background:#e87924;color:white}.secondary{margin-top:12px;background:#172944;color:white}
.danger{background:#fff0ef;color:#a12e27}.verify{background:#e5f5e9;color:#17633d;font-size:11px}
button:disabled{opacity:.55;cursor:wait}
.hint{margin-top:10px;color:#798397;font-size:11px;line-height:1.8}
.saved-quote{margin-top:16px;padding:11px;border-radius:8px;background:#f6f8fb;color:#3d4d65;font-size:12px}
.order-summary{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;margin:18px 0}
.order-summary div{padding:12px;border-radius:9px;background:#f6f8fb}.order-summary span,.order-summary strong{display:block}.order-summary span{font-size:11px;color:#778295}.order-summary strong{margin-top:6px;font-size:13px}
.status-control{max-width:320px}
.ledger-row{display:flex;justify-content:space-between;align-items:center;gap:15px;padding:12px 0;border-top:1px solid #edf0f4}
.ledger-row strong,.ledger-row span{display:block}.ledger-row strong{font-size:13px}.ledger-row span{margin-top:4px;color:#788397;font-size:11px}
.installment-progress{display:flex;align-items:center;gap:8px;min-width:210px}.installment-progress input{max-width:105px;margin:0}
.alert,.empty{padding:14px;border-radius:10px;background:#fff;text-align:center;font-size:13px}
.alert.error{background:#fff0ef;color:#a12e27}.alert.success{background:#edf8f1;color:#20613c}.empty{color:#778295}.empty.small{padding:9px;font-size:11px}
footer{text-align:center;padding:24px;color:#8992a2;font-size:12px}
@media(max-width:760px){.fields,.order-summary{grid-template-columns:repeat(2,minmax(0,1fr))}.heading{align-items:flex-start;flex-direction:column}}
@media(max-width:480px){.fields,.order-summary{grid-template-columns:1fr}.request-heading,.ledger-row{align-items:flex-start;flex-direction:column}.meta{flex-direction:column;gap:7px}.request-card{padding:15px}.topbar{padding:14px 5%;flex-direction:column;gap:12px}}
</style>
