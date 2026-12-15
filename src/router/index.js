
import { createRouter, createWebHistory } from 'vue-router'

import HomeView from '../views/HomeView.vue'
import SignIn from '../views/SignIn.vue'
import Register from '../views/Register.vue'
import MemberDashboard from '../views/MemberDashboard.vue'
import RequestInvitation from '../views/RequestInvitation.vue'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: HomeView,
  },
  {
    path: '/sign-in',
    name: 'SignIn',
    component: SignIn,
  },
  {
    path: '/register',
    name: 'Register',
    component: Register,
  },
  {
    path: '/dashboard',
    name: 'MemberDashboard',
    component: MemberDashboard,
  },
  {
    path: '/request-invitation',
    name: 'RequestInvitation',
    component: RequestInvitation,
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

export default router
