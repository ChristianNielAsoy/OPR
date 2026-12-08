<template>
  <q-page class="q-pa-md">
    <div class="text-h5 text-weight-bold q-mb-lg">Settings</div>

    <!-- Backup & Export (F36) -->
    <div class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">Backup & Export</div>
    <q-card flat bordered class="q-mb-lg">
      <q-card-section>
        <div class="text-body2 q-mb-sm">
          Download all your personal data — pantry, favorites, cooked log, notes, collections, and
          planner — as a single JSON file.
        </div>
        <q-btn
          unelevated
          color="primary"
          no-caps
          icon="download"
          label="Export all data"
          :loading="exporting"
          @click="exportAll"
        />
      </q-card-section>
    </q-card>

    <!-- Navigation shortcuts -->
    <div class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">Your library</div>
    <q-card flat bordered class="q-mb-lg">
      <q-list>
        <q-item clickable @click="$router.push('/collections')">
          <q-item-section avatar><q-icon name="folder_special" color="accent" /></q-item-section>
          <q-item-section>Collections</q-item-section>
          <q-item-section side><q-icon name="chevron_right" color="grey-5" /></q-item-section>
        </q-item>
        <q-separator inset />
        <q-item clickable @click="$router.push('/grocery')">
          <q-item-section avatar><q-icon name="shopping_cart" color="green-7" /></q-item-section>
          <q-item-section>Grocery list</q-item-section>
          <q-item-section side><q-icon name="chevron_right" color="grey-5" /></q-item-section>
        </q-item>
        <q-separator inset />
        <q-item clickable @click="$router.push('/planner')">
          <q-item-section avatar><q-icon name="event_note" color="blue-6" /></q-item-section>
          <q-item-section>Meal planner</q-item-section>
          <q-item-section side><q-icon name="chevron_right" color="grey-5" /></q-item-section>
        </q-item>
      </q-list>
    </q-card>

    <!-- About -->
    <div class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">About</div>
    <q-card flat bordered>
      <q-card-section class="text-body2 text-grey-7">
        <div class="text-weight-medium q-mb-xs">CHEF – Filipino Regional Recipes</div>
        <div>Personal recipe app for Filipino regional cooking.</div>
        <div class="q-mt-xs text-caption text-grey-5">
          Regional attribution is approximate where cultures overlap.
        </div>
      </q-card-section>
    </q-card>
  </q-page>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useCollectionsStore } from '@/stores/collectionsStore'
import { usePlannerStore } from '@/stores/plannerStore'

const $q = useQuasar()
const collectionsStore = useCollectionsStore()
const plannerStore = usePlannerStore()
const exporting = ref(false)

async function exportAll(): Promise<void> {
  exporting.value = true
  try {
    const [pantryRes, favsRes, logRes, notesRes, swapsRes] = await Promise.all([
      supabase.from('pantry_items').select('*'),
      supabase.from('favorites').select('*'),
      supabase.from('cooked_log').select('*'),
      supabase.from('variant_notes').select('*'),
      supabase.from('saved_swaps').select('*'),
    ])

    const payload = {
      exported_at: new Date().toISOString(),
      collections: collectionsStore.collections,
      planner: {
        week: plannerStore.week,
        plan: plannerStore.plan,
      },
      pantry_items: pantryRes.data ?? [],
      favorites: favsRes.data ?? [],
      cooked_log: logRes.data ?? [],
      variant_notes: notesRes.data ?? [],
      saved_swaps: swapsRes.data ?? [],
    }

    const json = JSON.stringify(payload, null, 2)
    const blob = new Blob([json], { type: 'application/json' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `chef-backup-${new Date().toISOString().slice(0, 10)}.json`
    a.click()
    URL.revokeObjectURL(url)

    $q.notify({ type: 'positive', message: 'Backup downloaded.' })
  } catch {
    $q.notify({ type: 'negative', message: 'Export failed. Try again.' })
  } finally {
    exporting.value = false
  }
}
</script>
