<template>
  <q-layout view="hHh lpR lfr">
    <q-header elevated class="bg-primary text-white">
      <q-toolbar>
        <q-btn v-if="showBack" flat dense round icon="arrow_back" @click="$router.back()" />
        <q-toolbar-title class="text-weight-bold">CHEF</q-toolbar-title>
        <!-- Grocery list badge -->
        <q-btn
          v-if="showNavBtn"
          flat
          round
          dense
          icon="shopping_cart"
          @click="$router.push('/grocery')"
        >
          <q-badge v-if="groceryCount > 0" color="negative" floating>{{ groceryCount }}</q-badge>
        </q-btn>
        <q-btn v-if="showNavBtn" flat round dense icon="add" @click="$router.push('/add')" />
        <q-btn
          v-if="showNavBtn"
          flat
          round
          dense
          icon="settings"
          @click="$router.push('/settings')"
        />
      </q-toolbar>
    </q-header>

    <q-page-container>
      <router-view />
    </q-page-container>

    <q-footer v-if="showNav" bordered class="bg-white">
      <q-tabs
        :model-value="activeTab"
        active-color="primary"
        indicator-color="primary"
        align="justify"
      >
        <q-route-tab name="pantry" icon="kitchen" label="Pantry" to="/" exact />
        <q-route-tab name="search" icon="search" label="Search" to="/search" exact />
        <q-route-tab
          name="favorites"
          icon="favorite_border"
          label="Favorites"
          to="/favorites"
          exact
        />
        <q-route-tab name="groups" icon="groups" label="Groups" to="/groups" exact />
        <q-route-tab name="planner" icon="event_note" label="Planner" to="/planner" exact />
      </q-tabs>
    </q-footer>
  </q-layout>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import { useGroceryStore } from '@/stores/groceryStore'

const route = useRoute()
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
</script>
