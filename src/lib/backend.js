const SUPABASE_URL = (import.meta.env.VITE_SUPABASE_URL || '').replace(/\/$/, '')
const SUPABASE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY || ''
const SESSION_KEY = 'triva.auth.session.v1'

export function isBackendConfigured() {
  return Boolean(SUPABASE_URL && SUPABASE_KEY)
}

function requireConfig() {
  if (!isBackendConfigured()) {
    throw new Error('لم يتم إعداد خدمة الحسابات بعد. أضف إعدادات Supabase إلى بيئة النشر أولاً.')
  }
}

function readStoredSession() {
  try {
    const value = localStorage.getItem(SESSION_KEY)
    return value ? JSON.parse(value) : null
  } catch {
    return null
  }
}

function storeSession(session) {
  if (!session?.access_token) return
  const value = {
    ...session,
    expires_at: session.expires_at || Math.floor(Date.now() / 1000) + (session.expires_in || 3600),
  }
  localStorage.setItem(SESSION_KEY, JSON.stringify(value))
}

export function getSession() {
  return readStoredSession()
}

function clearSession() {
  try {
    localStorage.removeItem(SESSION_KEY)
  } catch {
    // Ignore storage restrictions; the next request will require sign-in.
  }
}

async function decodeResponse(response) {
  const raw = await response.text()
  let data = null
  try {
    data = raw ? JSON.parse(raw) : null
  } catch {
    data = raw
  }

  if (!response.ok) {
    const message = data?.msg || data?.message || data?.error_description || data?.error || 'HTTP ' + response.status
    throw new Error(message)
  }
  return data
}

async function authRequest(path, body, method = 'POST', token = null) {
  requireConfig()
  const headers = {
    'Content-Type': 'application/json',
    apikey: SUPABASE_KEY,
  }
  if (token) headers.Authorization = 'Bearer ' + token
  const response = await fetch(SUPABASE_URL + '/auth/v1' + path, {
    method,
    headers,
    ...(body ? { body: JSON.stringify(body) } : {}),
  })
  return decodeResponse(response)
}

async function refreshSession(session) {
  if (!session?.refresh_token) return null
  try {
    const updated = await authRequest('/token?grant_type=refresh_token', {
      refresh_token: session.refresh_token,
    })
    storeSession(updated)
    return getSession()
  } catch {
    clearSession()
    return null
  }
}

async function freshSession() {
  let session = getSession()
  if (!session) return null
  const expiresAt = session.expires_at || 0
  if (expiresAt <= Math.floor(Date.now() / 1000) + 60) {
    session = await refreshSession(session)
  }
  return session
}

async function restRequest(path, options = {}) {
  requireConfig()
  const session = await freshSession()
  const headers = {
    apikey: SUPABASE_KEY,
    Authorization: 'Bearer ' + (session?.access_token || SUPABASE_KEY),
    'Content-Type': 'application/json',
    ...(options.headers || {}),
  }
  const response = await fetch(SUPABASE_URL + '/rest/v1/' + path, {
    method: options.method || 'GET',
    headers,
    ...(options.body !== undefined ? { body: JSON.stringify(options.body) } : {}),
  })
  return decodeResponse(response)
}

export async function signUp({ email, password, fullName, phone }) {
  const result = await authRequest('/signup', {
    email,
    password,
    data: { full_name: fullName, phone },
  })
  if (result?.access_token) storeSession(result)
  return result
}

export async function signIn(email, password) {
  const result = await authRequest('/token?grant_type=password', { email, password })
  storeSession(result)
  return result
}

export async function signOut() {
  const session = getSession()
  try {
    if (session?.access_token && isBackendConfigured()) {
      await authRequest('/logout?scope=local', null, 'POST', session.access_token)
    }
  } finally {
    clearSession()
  }
}

export async function getCurrentUser() {
  const session = await freshSession()
  if (!session?.access_token) return null
  return authRequest('/user', null, 'GET', session.access_token)
}

export async function getCurrentProfile() {
  const user = await getCurrentUser()
  if (!user) return null
  const rows = await restRequest(
    'profiles?id=eq.' + encodeURIComponent(user.id) + '&select=id,full_name,phone,role,created_at'
  )
  return rows?.[0] || null
}

export async function createPurchaseRequest(payload) {
  const user = await getCurrentUser()
  if (!user) throw new Error('يرجى تسجيل الدخول قبل إرسال طلب الشراء.')
  const rows = await restRequest('purchase_requests?select=*', {
    method: 'POST',
    headers: { Prefer: 'return=representation' },
    body: {
      user_id: user.id,
      requested_model: payload.model,
      storage_gb: payload.storageGb,
      color: payload.color,
      contact_phone: payload.phone,
      customer_note: payload.note || null,
    },
  })
  return rows?.[0] || null
}

export async function listMyPurchaseRequests() {
  return restRequest('purchase_requests?select=*&order=created_at.desc')
}

export async function listMyOrders() {
  return restRequest('sales_orders?select=*&order=created_at.desc')
}

export async function listMyPaymentRecords() {
  return restRequest('payment_records?select=*&order=created_at.desc')
}

export async function listMyInstallments() {
  return restRequest('installment_schedule?select=*&order=due_date.asc')
}

export async function listAllPurchaseRequests() {
  return restRequest('purchase_requests?select=*&order=created_at.desc')
}

export async function updatePurchaseQuote(requestId, quote) {
  const rows = await restRequest('purchase_requests?id=eq.' + encodeURIComponent(requestId) + '&select=*', {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: {
      quoted_price_omr: quote.price,
      down_payment_omr: quote.deposit,
      installment_count: quote.installmentCount,
      installment_frequency: quote.installmentFrequency,
      admin_note: quote.adminNote || null,
      status: 'quoted',
    },
  })
  return rows?.[0] || null
}

export async function updatePurchaseRequestStatus(requestId, status) {
  const rows = await restRequest('purchase_requests?id=eq.' + encodeURIComponent(requestId) + '&select=*', {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: { status },
  })
  return rows?.[0] || null
}


export async function acceptPurchaseQuote(requestId) {
  return restRequest('rpc/accept_purchase_quote', {
    method: 'POST',
    body: { p_request_id: requestId },
  })
}

export async function createSalesOrderFromAcceptedRequest(requestId) {
  return restRequest('rpc/create_sales_order_from_accepted_request', {
    method: 'POST',
    body: { p_request_id: requestId },
  })
}


export async function listAllSalesOrders() {
  return restRequest('sales_orders?select=*&order=created_at.desc')
}

export async function listAllPaymentRecords() {
  return restRequest('payment_records?select=*&order=created_at.desc')
}

export async function listAllInstallments() {
  return restRequest('installment_schedule?select=*&order=due_date.asc')
}

export async function createPendingPaymentRecord({ orderId, amount, paymentType, method, reference }) {
  return restRequest('payment_records?select=*', {
    method: 'POST',
    headers: { Prefer: 'return=representation' },
    body: {
      order_id: orderId,
      amount_omr: amount,
      payment_type: paymentType,
      method,
      provider_reference: reference || null,
      status: 'pending',
    },
  }).then(rows => rows?.[0] || null)
}

export async function verifyPaymentRecord(paymentId) {
  const user = await getCurrentUser()
  if (!user) throw new Error('Authentication required.')
  const rows = await restRequest('payment_records?id=eq.' + encodeURIComponent(paymentId) + '&select=*', {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: {
      status: 'verified',
      received_at: new Date().toISOString(),
      verified_at: new Date().toISOString(),
      verified_by: user.id,
    },
  })
  return rows?.[0] || null
}

export async function updateSalesOrderStatus(orderId, status) {
  const rows = await restRequest('sales_orders?id=eq.' + encodeURIComponent(orderId) + '&select=*', {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: { status },
  })
  return rows?.[0] || null
}

export async function createInstallmentRecord({ orderId, sequenceNumber, amount, dueDate }) {
  return restRequest('rpc/create_installment_for_order', {
    method: 'POST',
    body: {
      p_order_id: orderId,
      p_sequence_number: sequenceNumber,
      p_amount_omr: amount,
      p_due_date: dueDate,
    },
  })
}


export async function updateInstallmentProgress(installmentId, paidAmount, totalAmount) {
  const amountPaid = Number(paidAmount)
  const amountDue = Number(totalAmount)
  if (!Number.isFinite(amountPaid) || amountPaid < 0 || amountPaid > amountDue) {
    throw new Error('Invalid installment payment amount.')
  }
  const status = amountPaid === 0
    ? 'scheduled'
    : amountPaid === amountDue
      ? 'paid'
      : 'partially_paid'
  const rows = await restRequest('installment_schedule?id=eq.' + encodeURIComponent(installmentId) + '&select=*', {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: { paid_amount_omr: amountPaid, status },
  })
  return rows?.[0] || null
}


export async function requestPasswordReset(email) {
  requireConfig()
  const redirectTo = window.location.origin + '/reset-password'
  return authRequest('/recover?redirect_to=' + encodeURIComponent(redirectTo), {
    email: email.trim(),
  })
}

export async function updatePassword(newPassword) {
  const session = await freshSession()
  if (!session?.access_token) {
    throw new Error('انتهت جلسة استعادة كلمة المرور. اطلب رابطاً جديداً.')
  }
  return authRequest('/user', { password: newPassword }, 'PUT', session.access_token)
}

export async function completeAuthCallback() {
  if (typeof window === 'undefined' || !window.location.hash) return false
  const params = new URLSearchParams(window.location.hash.slice(1))
  const accessToken = params.get('access_token')
  const refreshToken = params.get('refresh_token')
  if (!accessToken || !refreshToken) return false

  const expiresIn = Number(params.get('expires_in') || 3600)
  storeSession({
    access_token: accessToken,
    refresh_token: refreshToken,
    token_type: params.get('token_type') || 'bearer',
    expires_in: expiresIn,
  })
  window.history.replaceState({}, document.title, window.location.pathname + window.location.search)
  return true
}


export function isLegalApproved() {
  const termsVersion = import.meta.env.VITE_TERMS_VERSION || ''
  return import.meta.env.VITE_LEGAL_APPROVED === 'true'
    && termsVersion.trim().length > 0
    && termsVersion !== 'unreleased'
}
