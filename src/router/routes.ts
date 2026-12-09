import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      { path: '', meta: { depth: 0 }, component: () => import('@/pages/PantryPage.vue') },
      { path: 'search', meta: { depth: 0 }, component: () => import('@/pages/SearchPage.vue') },
      {
        path: 'favorites',
        meta: { depth: 0 },
        component: () => import('@/pages/FavoritesPage.vue'),
      },
      { path: 'groups', meta: { depth: 0 }, component: () => import('@/pages/GroupsPage.vue') },
      { path: 'planner', meta: { depth: 0 }, component: () => import('@/pages/PlannerPage.vue') },
      { path: 'results', meta: { depth: 1 }, component: () => import('@/pages/ResultsPage.vue') },
      {
        path: 'groups/:id',
        meta: { depth: 1 },
        component: () => import('@/pages/GroupDetailPage.vue'),
      },
      { path: 'grocery', meta: { depth: 1 }, component: () => import('@/pages/GroceryPage.vue') },
      {
        path: 'collections',
        meta: { depth: 1 },
        component: () => import('@/pages/CollectionsPage.vue'),
      },
      { path: 'settings', meta: { depth: 1 }, component: () => import('@/pages/SettingsPage.vue') },
      { path: 'add', meta: { depth: 1 }, component: () => import('@/pages/AddVariantPage.vue') },
      {
        path: 'collections/:id',
        meta: { depth: 2 },
        component: () => import('@/pages/CollectionDetailPage.vue'),
      },
      {
        path: 'variant/:id',
        meta: { depth: 2 },
        component: () => import('@/pages/VariantPage.vue'),
      },
      {
        path: 'variant/:id/edit',
        meta: { depth: 3 },
        component: () => import('@/pages/AddVariantPage.vue'),
      },
    ],
  },
  {
    path: '/:catchAll(.*)*',
    component: () => import('@/pages/ErrorNotFound.vue'),
  },
]

export default routes
