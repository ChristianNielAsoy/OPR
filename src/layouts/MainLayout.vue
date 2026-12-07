<template>
  <q-layout view="hHh lpR lfr">
    <q-header elevated class="bg-primary text-white">
      <q-toolbar>
        <q-btn v-if="showBack" flat dense round icon="arrow_back" @click="$router.back()" />
        <q-toolbar-title class="text-weight-bold">CHEF</q-toolbar-title>
        <q-btn v-if="showAddBtn" flat round dense icon="add" @click="$router.push('/add')" />
      </q-toolbar>
    </q-header>

    <q-page-container>
      <router-view />
    </q-page-container>

    <!-- Bottom nav — only on root pages, not on results/variant detail -->
    <q-footer v-if="showNav" bordered class="bg-white">
      <q-tabs
        :model-value="activeTab"
        active-color="primary"
        indicator-color="primary"
        align="justify"
      >
        <q-route-tab name="pantry" icon="kitchen" label="Pantry" to="/" exact />
        <q-route-tab name="search" icon="search" label="Search" to="/search" exact />
      </q-tabs>
    </q-footer>
  </q-layout>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()

const ROOT_PATHS = ['/', '/search']

const showBack = computed(() => !ROOT_PATHS.includes(route.path))
const showNav = computed(() => ROOT_PATHS.includes(route.path))
const showAddBtn = computed(() => ROOT_PATHS.includes(route.path))
const activeTab = computed(() => (route.path === '/search' ? 'search' : 'pantry'))
</script>
