<template>
  <q-layout view="hHh lpR lfr" @scroll="onLayoutScroll">
    <q-header :class="['chef-header', { 'chef-header--shrunk': scrolled }]">
      <q-toolbar :style="{ minHeight: scrolled ? '44px' : 'var(--chef-header-height)' }">
        <q-btn
          v-if="showBack"
          flat
          dense
          round
          icon="arrow_back"
          text-color="white"
          class="q-mr-xs"
          @click="router.back()"
        />
        <q-toolbar-title class="chef-toolbar-title">
          <span v-if="!showBack" class="chef-wordmark">CHEF</span>
          <span v-else class="text-weight-medium">{{ pageTitle }}</span>
        </q-toolbar-title>
        <q-btn
          v-if="showNavBtn"
          flat
          round
          dense
          icon="shopping_cart"
          text-color="white"
          @click="router.push('/grocery')"
        >
          <q-badge v-if="groceryCount > 0" color="negative" floating>{{ groceryCount }}</q-badge>
        </q-btn>
        <q-btn
          v-if="showNavBtn"
          flat
          round
          dense
          icon="add"
          text-color="white"
          @click="router.push('/add')"
        />
      </q-toolbar>
    </q-header>

    <q-page-container>
      <router-view #default="{ Component }">
        <transition :name="transitionName" mode="out-in">
          <component :is="Component" :key="route.path" />
        </transition>
      </router-view>
    </q-page-container>

    <q-footer v-if="showNav" class="chef-footer">
      <div class="chef-bottom-nav">
        <div
          v-for="tab in navTabs"
          :key="tab.name"
          class="chef-nav-tab"
          :class="{ 'chef-nav-tab--active': activeTab === tab.name }"
          @click="router.push(tab.to)"
        >
          <div class="chef-nav-icon-wrap">
            <q-icon
              :name="activeTab === tab.name ? tab.iconActive : tab.iconInactive"
              size="24px"
            />
          </div>
          <span class="chef-nav-label">{{ tab.label }}</span>
        </div>
      </div>
    </q-footer>
  </q-layout>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useGroceryStore } from '@/stores/groceryStore'

const route = useRoute()
const router = useRouter()
const grocery = useGroceryStore()

const ROOT_PATHS = ['/', '/search', '/favorites', '/groups', '/planner']

const showBack = computed(() => !ROOT_PATHS.includes(route.path))
const showNav = computed(() => ROOT_PATHS.includes(route.path))
const showNavBtn = computed(() => ROOT_PATHS.includes(route.path))

const activeTab = computed(() => {
  if (route.path === '/search') return 'search'
  if (route.path === '/favorites') return 'favorites'
  if (route.path === '/groups') return 'groups'
  if (route.path === '/planner') return 'planner'
  return 'pantry'
})

const groceryCount = computed(() => grocery.items.filter((i) => !grocery.isTicked(i.name)).length)

const pageTitle = computed(() => {
  const p = route.path
  if (p === '/') return 'Pantry'
  if (p === '/search') return 'Search'
  if (p === '/favorites') return 'Saved'
  if (p === '/groups') return 'Explore'
  if (p === '/planner') return 'Plan'
  if (p.startsWith('/groups/')) return 'Group'
  if (p.startsWith('/variant/')) return 'Recipe'
  if (p === '/results') return 'Matches'
  if (p === '/grocery') return 'Grocery'
  if (p === '/collections') return 'Collections'
  if (p.startsWith('/collections/')) return 'Collection'
  if (p === '/add' || p.includes('/edit')) return 'Add Recipe'
  if (p === '/settings') return 'Settings'
  return 'CHEF'
})

const transitionName = computed(() => (route.meta.transitionName as string | undefined) ?? 'fade')

// Scroll-shrink header
const scrolled = ref(false)
function onLayoutScroll({ position }: { position: { top: number } }) {
  scrolled.value = position.top > 10
}

// Nav tabs
const navTabs = [
  { name: 'pantry', iconActive: 'kitchen', iconInactive: 'kitchen', label: 'Pantry', to: '/' },
  { name: 'search', iconActive: 'search', iconInactive: 'search', label: 'Search', to: '/search' },
  {
    name: 'favorites',
    iconActive: 'bookmark',
    iconInactive: 'bookmark_border',
    label: 'Saved',
    to: '/favorites',
  },
  {
    name: 'groups',
    iconActive: 'explore',
    iconInactive: 'explore',
    label: 'Explore',
    to: '/groups',
  },
  {
    name: 'planner',
    iconActive: 'calendar_today',
    iconInactive: 'calendar_today',
    label: 'Plan',
    to: '/planner',
  },
]

// Set transition direction based on route depth before each navigation
router.beforeEach((to, from) => {
  const toDepth = (to.meta.depth as number) ?? 0
  const fromDepth = (from.meta.depth as number) ?? 0
  to.meta.transitionName =
    toDepth === 0 && fromDepth === 0 ? 'fade' : toDepth >= fromDepth ? 'slide-left' : 'slide-right'
})
</script>

<style scoped>
.chef-header {
  background: #1c1410;
  transition: min-height 200ms ease;
}

.chef-toolbar-title {
  font-family: 'DM Sans', sans-serif;
  font-weight: 600;
  color: #fff;
}

.chef-wordmark {
  font-size: 20px;
  font-weight: 700;
  letter-spacing: 0.08em;
  color: #e8a020;
}

.chef-footer {
  background: transparent;
}

.chef-bottom-nav {
  display: flex;
  align-items: center;
  justify-content: space-around;
  height: 60px;
  background: #fff;
  border-top: 1px solid rgba(28, 20, 16, 0.08);
  padding-bottom: env(safe-area-inset-bottom, 0px);
}

.chef-nav-tab {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  flex: 1;
  height: 100%;
  min-width: 48px;
  cursor: pointer;
  -webkit-tap-highlight-color: transparent;
  user-select: none;
  color: #9e9e9e;
  transition: color 180ms ease;
}

.chef-nav-tab--active {
  color: #c0581a;
}

.chef-nav-icon-wrap {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 56px;
  height: 32px;
  border-radius: 100px;
  transition: background 180ms ease;
}

.chef-nav-tab--active .chef-nav-icon-wrap {
  background: rgba(192, 88, 26, 0.12);
}

.chef-nav-label {
  font-size: 10px;
  font-weight: 600;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  margin-top: 2px;
  line-height: 1;
}
</style>
