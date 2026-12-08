import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      { path: '', component: () => import('@/pages/PantryPage.vue') },
      { path: 'results', component: () => import('@/pages/ResultsPage.vue') },
      { path: 'search', component: () => import('@/pages/SearchPage.vue') },
      { path: 'favorites', component: () => import('@/pages/FavoritesPage.vue') },
      { path: 'groups', component: () => import('@/pages/GroupsPage.vue') },
      { path: 'groups/:id', component: () => import('@/pages/GroupDetailPage.vue') },
      { path: 'grocery', component: () => import('@/pages/GroceryPage.vue') },
      { path: 'planner', component: () => import('@/pages/PlannerPage.vue') },
      { path: 'collections', component: () => import('@/pages/CollectionsPage.vue') },
      { path: 'collections/:id', component: () => import('@/pages/CollectionDetailPage.vue') },
      { path: 'settings', component: () => import('@/pages/SettingsPage.vue') },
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
