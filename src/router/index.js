import { createRouter, createWebHistory } from 'vue-router'

import HomeView from '../views/HomeView.vue'
import SignIn from '../views/SignIn.vue'
import Register from '../views/Register.vue'
import ForgotPassword from '../views/ForgotPassword.vue'
import ResetPassword from '../views/ResetPassword.vue'
import TermsPrivacy from '../views/TermsPrivacy.vue'
import MemberDashboard from '../views/MemberDashboard.vue'
import PurchaseRequest from '../views/PurchaseRequest.vue'
import AdminOrders from '../views/AdminOrders.vue'
import SalesProcedure from '../views/SalesProcedure.vue'
import { getCurrentUser, getCurrentProfile } from '../lib/backend'

const routes = [
  { path: '/', name: 'Home', component: HomeView },
  { path: '/sign-in', name: 'SignIn', component: SignIn },
  { path: '/register', name: 'Register', component: Register },
  { path: '/forgot-password', name: 'ForgotPassword', component: ForgotPassword },
  { path: '/reset-password', name: 'ResetPassword', component: ResetPassword },
  { path: '/terms-privacy', name: 'TermsPrivacy', component: TermsPrivacy },
  {
    path: '/dashboard',
    name: 'MemberDashboard',
    component: MemberDashboard,
    meta: { requiresAuth: true },
  },
  {
    path: '/purchase-request',
    name: 'PurchaseRequest',
    component: PurchaseRequest,
    meta: { requiresAuth: true },
  },
  {
    path: '/request-invitation',
    redirect: { name: 'PurchaseRequest' },
  },
  {
    path: '/admin/orders',
    name: 'AdminOrders',
    component: AdminOrders,
    meta: { requiresAuth: true, requiresAdmin: true },
  },
  { path: '/sales-procedure', name: 'SalesProcedure', component: SalesProcedure },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition
    if (to.hash) return { el: to.hash, top: 82, behavior: 'smooth' }
    return { top: 0 }
  },
})

router.beforeEach(async (to) => {
  if (!to.meta.requiresAuth) return true

  try {
    const user = await getCurrentUser()
    if (!user) {
      return { name: 'SignIn', query: { redirect: to.fullPath } }
    }

    if (to.meta.requiresAdmin) {
      const profile = await getCurrentProfile()
      if (profile?.role !== 'admin') return { name: 'MemberDashboard' }
    }
    return true
  } catch {
    return { name: 'SignIn', query: { redirect: to.fullPath } }
  }
})

export default router
