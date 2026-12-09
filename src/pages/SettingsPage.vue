<template>
  <q-page class="q-pa-md">
    <div class="text-h5 text-weight-bold q-mb-lg">Settings</div>

    <!-- Backup & Export (F36) -->
    <div class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">Backup & Restore</div>
    <q-card flat bordered class="q-mb-lg">
      <q-card-section>
        <div class="text-body2 q-mb-sm">
          Download all your personal data — pantry, favorites, cooked log, notes, collections, and
          planner — as a single JSON file.
        </div>
        <div class="row q-gutter-sm">
          <q-btn
            unelevated
            color="primary"
            no-caps
            icon="download"
            label="Export all data"
            :loading="exporting"
            @click="exportAll"
          />
          <q-btn
            outline
            color="primary"
            no-caps
            icon="upload"
            label="Import backup"
            :loading="importing"
            @click="triggerImport"
          />
        </div>
        <input
          ref="importFileInput"
          type="file"
          accept=".json"
          class="hidden"
          @change="onImportFile"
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

    <!-- Stats -->
    <div class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">Your stats</div>
    <q-card flat bordered class="q-mb-lg">
      <q-card-section>
        <div v-if="statsLoading" class="row q-gutter-md">
          <q-skeleton v-for="n in 4" :key="n" type="text" width="80px" />
        </div>
        <div v-else class="row q-gutter-lg">
          <div class="column items-center">
            <div class="text-h5 text-weight-bold text-primary">{{ stats.variants }}</div>
            <div class="text-caption text-grey-6">recipes</div>
          </div>
          <div class="column items-center">
            <div class="text-h5 text-weight-bold text-positive">{{ stats.cooked }}</div>
            <div class="text-caption text-grey-6">cooks</div>
          </div>
          <div class="column items-center">
            <div class="text-h5 text-weight-bold text-negative">{{ stats.favorites }}</div>
            <div class="text-caption text-grey-6">favorites</div>
          </div>
          <div class="column items-center">
            <div class="text-h5 text-weight-bold text-warning">{{ stats.pantry }}</div>
            <div class="text-caption text-grey-6">pantry items</div>
          </div>
        </div>
      </q-card-section>
    </q-card>

    <!-- Highlights -->
    <div v-if="topCooked.length > 0" class="text-subtitle2 text-grey-6 text-uppercase q-mb-sm">
      Top recipes
    </div>
    <q-card v-if="topCooked.length > 0" flat bordered class="q-mb-lg">
      <q-list dense>
        <q-item
          v-for="(item, idx) in topCooked"
          :key="item.variant_id"
          clickable
          @click="$router.push(`/variant/${item.variant_id}`)"
        >
          <q-item-section avatar>
            <div
              class="text-h6 text-weight-bold"
              :class="idx === 0 ? 'text-warning' : 'text-grey-5'"
            >
              {{ idx + 1 }}
            </div>
          </q-item-section>
          <q-item-section>
            <q-item-label class="text-weight-medium">{{ item.dish_name }}</q-item-label>
            <q-item-label caption>{{ item.variant_title }}</q-item-label>
          </q-item-section>
          <q-item-section side>
            <span class="text-caption text-positive">
              <q-icon name="restaurant" size="12px" /> {{ item.count }}×
            </span>
          </q-item-section>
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
import { ref, onMounted, reactive } from 'vue'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useCollectionsStore } from '@/stores/collectionsStore'
import { usePlannerStore } from '@/stores/plannerStore'
import { usePantryStore } from '@/stores/pantryStore'
import { useGroceryStore } from '@/stores/groceryStore'

interface TopCookedEntry {
  variant_id: string
  dish_name: string
  variant_title: string
  count: number
}

const $q = useQuasar()
const collectionsStore = useCollectionsStore()
const plannerStore = usePlannerStore()
const pantryStore = usePantryStore()
const groceryStore = useGroceryStore()
const exporting = ref(false)
const importing = ref(false)
const importFileInput = ref<HTMLInputElement | null>(null)

// ── Stats ──────────────────────────────────────────────────────────────────────

const statsLoading = ref(true)
const stats = reactive({ variants: 0, cooked: 0, favorites: 0, pantry: 0 })
const topCooked = ref<TopCookedEntry[]>([])

onMounted(async () => {
  const [varRes, cookRes, favRes, pantryRes, topCookRes] = await Promise.all([
    supabase.from('variants').select('id', { count: 'exact', head: true }),
    supabase.from('cooked_log').select('id', { count: 'exact', head: true }),
    supabase.from('favorites').select('variant_id', { count: 'exact', head: true }),
    supabase.from('pantry_items').select('id', { count: 'exact', head: true }),
    supabase.from('cooked_log').select('variant_id'),
  ])
  stats.variants = varRes.count ?? 0
  stats.cooked = cookRes.count ?? 0
  stats.favorites = favRes.count ?? 0
  stats.pantry = pantryRes.count ?? 0
  statsLoading.value = false

  const counts: Record<string, number> = {}
  for (const row of (topCookRes.data ?? []) as { variant_id: string }[]) {
    counts[row.variant_id] = (counts[row.variant_id] ?? 0) + 1
  }
  const topIds = Object.entries(counts)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 3)
    .map(([id]) => id)
  if (topIds.length > 0) {
    const { data } = await supabase
      .from('variants')
      .select('id, title, dish:dishes!dish_id(name)')
      .in('id', topIds)
    topCooked.value = topIds
      .map((id) => {
        const v = ((data ?? []) as any[]).find((r) => r.id === id)
        if (!v) return null
        return {
          variant_id: id,
          dish_name: (v.dish as { name: string } | null)?.name ?? '',
          variant_title: v.title as string,
          count: counts[id] ?? 0,
        }
      })
      .filter(Boolean) as TopCookedEntry[]
  }
})

function triggerImport(): void {
  importFileInput.value?.click()
}

async function onImportFile(evt: Event): Promise<void> {
  const file = (evt.target as HTMLInputElement).files?.[0]
  if (!file) return
  importing.value = true
  try {
    const text = await file.text()
    const payload = JSON.parse(text) as Record<string, unknown>

    const tasks: Promise<unknown>[] = []

    if (Array.isArray(payload['pantry_items']) && payload['pantry_items'].length > 0) {
      tasks.push(
        supabase
          .from('pantry_items')
          .upsert(payload['pantry_items'] as object[], { onConflict: 'id' }),
      )
    }
    if (Array.isArray(payload['favorites']) && payload['favorites'].length > 0) {
      tasks.push(
        supabase.from('favorites').upsert(payload['favorites'] as object[], {
          onConflict: 'user_id,variant_id',
          ignoreDuplicates: true,
        }),
      )
    }
    if (Array.isArray(payload['cooked_log']) && payload['cooked_log'].length > 0) {
      tasks.push(
        supabase.from('cooked_log').upsert(payload['cooked_log'] as object[], { onConflict: 'id' }),
      )
    }
    if (Array.isArray(payload['variant_notes']) && payload['variant_notes'].length > 0) {
      tasks.push(
        supabase
          .from('variant_notes')
          .upsert(payload['variant_notes'] as object[], { onConflict: 'id' }),
      )
    }
    if (Array.isArray(payload['saved_swaps']) && payload['saved_swaps'].length > 0) {
      tasks.push(
        supabase.from('saved_swaps').upsert(payload['saved_swaps'] as object[], {
          onConflict: 'user_id,ingredient_id',
          ignoreDuplicates: true,
        }),
      )
    }

    await Promise.all(tasks)

    if (payload['collections'] && Array.isArray(payload['collections'])) {
      await collectionsStore.importCollections(
        payload['collections'] as Parameters<typeof collectionsStore.importCollections>[0],
      )
    }
    if (payload['planner'] && typeof payload['planner'] === 'object') {
      const p = payload['planner'] as {
        week?: string
        plan?: Record<
          number,
          Array<{ variant_id: string; dish_name: string; variant_title: string }>
        >
      }
      if (p.plan && p.week) await plannerStore.importPlan(p.week, p.plan)
    }
    if (payload['pantry_prefs'] && typeof payload['pantry_prefs'] === 'object') {
      await pantryStore.applySettings(
        payload['pantry_prefs'] as Parameters<typeof pantryStore.applySettings>[0],
      )
    }
    if (payload['grocery_items'] && Array.isArray(payload['grocery_items'])) {
      await groceryStore.importItems(
        payload['grocery_items'] as Parameters<typeof groceryStore.importItems>[0],
      )
    }

    $q.notify({ type: 'positive', message: 'Backup restored successfully.' })
  } catch {
    $q.notify({ type: 'negative', message: 'Import failed. Check the file format.' })
  } finally {
    importing.value = false
    if (importFileInput.value) importFileInput.value.value = ''
  }
}

async function exportAll(): Promise<void> {
  exporting.value = true
  try {
    const [pantryRes, favsRes, logRes, notesRes, swapsRes, collectionsRes, cvRes, groceryRes] =
      await Promise.all([
        supabase.from('pantry_items').select('*'),
        supabase.from('favorites').select('*'),
        supabase.from('cooked_log').select('*'),
        supabase.from('variant_notes').select('*'),
        supabase.from('saved_swaps').select('*'),
        supabase.from('collections').select('id, name, created_at').order('created_at'),
        supabase.from('collection_variants').select('collection_id, variant_id'),
        supabase.from('grocery_items').select('id, name, from_variant').order('created_at'),
      ])

    // Rebuild collections with variant_ids for a portable backup format.
    const variantsByCol: Record<string, string[]> = {}
    for (const cv of (cvRes.data ?? []) as { collection_id: string; variant_id: string }[]) {
      if (!variantsByCol[cv.collection_id]) variantsByCol[cv.collection_id] = []
      variantsByCol[cv.collection_id]!.push(cv.variant_id)
    }
    const collectionsExport = (
      (collectionsRes.data ?? []) as { id: string; name: string; created_at: string }[]
    ).map((c) => ({ ...c, variant_ids: variantsByCol[c.id] ?? [] }))

    const groceryExport = (
      (groceryRes.data ?? []) as { id: string; name: string; from_variant: string | null }[]
    ).map((r) => ({ name: r.name, fromVariant: r.from_variant ?? '' }))

    const payload = {
      exported_at: new Date().toISOString(),
      collections: collectionsExport,
      planner: {
        week: plannerStore.week,
        plan: plannerStore.plan,
      },
      pantry_prefs: {
        staples_on: pantryStore.staplesOn,
        excluded_staple_ids: pantryStore.excludedStapleIds,
        use_it_up: pantryStore.useItUp,
      },
      grocery_items: groceryExport,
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
