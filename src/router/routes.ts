import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      { path: '', component: () => import('@/pages/PantryPage.vue') },
      { path: 'results', component: () => import('@/pages/ResultsPage.vue') },
      { path: 'search', component: () => import('@/pages/SearchPage.vue') },
      { path: 'variant/:id', component: () => import('@/pages/VariantPage.vue') },
      { path: 'variant/:id/edit', component: () => import('@/pages/AddVariantPage.vue') },
      { path: 'add', component: () => import('@/pages/AddVariantPage.vue') },
    ],
  },
  {
    path: '/:catchAll(.*)*',
    component: () => import('@/pages/ErrorNotFound.vue'),
  },
]

export default routes
