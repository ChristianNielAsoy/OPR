<template>
  <q-page class="q-pa-md">
    <!-- Heading -->
    <div class="q-mb-lg">
      <div class="text-h5 text-weight-bold">What do you have?</div>
      <div class="text-caption text-grey-7">Search in English or Filipino</div>
    </div>

    <!-- Ingredient search -->
    <q-input
      v-model="searchQuery"
      outlined
      placeholder="chicken, patatas, bawang..."
      debounce="250"
      :loading="searchLoading"
      clearable
      @update:model-value="onSearch"
      @clear="clearSearch"
    >
      <template #prepend>
        <q-icon name="search" />
      </template>
    </q-input>

    <!-- Expiry warning banner -->
    <q-banner
      v-if="criticalExpiry.length > 0"
      class="bg-negative text-white rounded-borders q-mt-sm"
      dense
    >
      <template #avatar><q-icon name="warning" /></template>
      Expiring soon:
      <span v-for="item in criticalExpiry" :key="item.ingredient_id" class="q-ml-xs">
        <strong>{{ item.name }}</strong>
        <span class="text-caption q-ml-xs">({{ expiryLabel(item) }})</span>
      </span>
    </q-banner>
    <q-banner
      v-else-if="warningExpiry.length > 0"
      class="bg-warning text-white rounded-borders q-mt-sm"
      dense
    >
      <template #avatar><q-icon name="schedule" /></template>
      Expiring this week:
      <span v-for="item in warningExpiry" :key="item.ingredient_id" class="q-ml-xs">
        {{ item.name }}
        <span class="text-caption q-ml-xs">({{ expiryLabel(item) }})</span>
      </span>
    </q-banner>

    <!-- Not found banner -->
    <q-banner v-if="notFound" class="bg-warning q-mt-sm text-white rounded-borders" dense>
      <template #avatar><q-icon name="info" /></template>
      No ingredient found. Try a different name or spelling.
    </q-banner>

    <!-- Search results list -->
    <q-list v-if="visibleResults.length > 0" bordered separator class="q-mt-sm rounded-borders">
      <q-item
        v-for="item in visibleResults"
        :key="item.id"
        clickable
        :disable="pantry.isSelected(item.id)"
        @click="void selectIngredient(item)"
      >
        <q-item-section v-if="item.image_url" avatar>
          <q-avatar size="36px" square style="border-radius: 4px">
            <q-img :src="item.image_url" fit="cover" />
          </q-avatar>
        </q-item-section>
        <q-item-section>
          <q-item-label>{{ item.name }}</q-item-label>
          <q-item-label v-if="item.matched_via !== item.name" caption class="text-grey-6">
            via "{{ item.matched_via }}"
          </q-item-label>
        </q-item-section>
        <q-item-section side>
          <q-icon
            :name="pantry.isSelected(item.id) ? 'check' : 'add'"
            :color="pantry.isSelected(item.id) ? 'positive' : 'primary'"
          />
        </q-item-section>
      </q-item>
    </q-list>

    <!-- Selected ingredients -->
    <div v-if="pantry.items.length > 0" class="q-mt-lg">
      <div class="row items-center q-mb-sm">
        <div class="text-subtitle2 col">Your pantry</div>
        <div class="text-caption text-grey-6 q-mr-sm">
          {{ pantry.items.length }} item{{ pantry.items.length !== 1 ? 's' : '' }}
        </div>
        <q-btn
          v-if="hasExpiryItems"
          flat
          dense
          round
          :icon="pantrySort === 'expiry' ? 'event' : 'sort_by_alpha'"
          :color="pantrySort === 'expiry' ? 'warning' : 'grey-6'"
          size="sm"
          @click="pantrySort = pantrySort === 'expiry' ? 'alpha' : 'expiry'"
        >
          <q-tooltip>{{ pantrySort === 'expiry' ? 'Sort A-Z' : 'Sort by expiry' }}</q-tooltip>
        </q-btn>
        <q-btn
          flat
          dense
          no-caps
          icon="delete_sweep"
          color="grey-6"
          size="sm"
          label="Clear all"
          @click="confirmClearAll"
        />
      </div>
      <!-- Quick filter when pantry has many items -->
      <q-input
        v-if="pantry.items.length > 8"
        v-model="pantryFilter"
        outlined
        dense
        clearable
        placeholder="Filter pantry…"
        class="q-mb-sm"
      >
        <template #prepend><q-icon name="filter_list" size="16px" /></template>
      </q-input>
      <div v-if="!pantry.pantryLoaded" class="q-gutter-xs">
        <q-skeleton v-for="n in 4" :key="n" type="QChip" />
      </div>
      <div v-else class="q-gutter-sm">
        <q-chip
          v-for="item in filteredPantryItems"
          :key="item.ingredient_id"
          removable
          :color="pantry.expiryColor(item)"
          text-color="white"
          clickable
          @remove="void pantry.removeItem(item.ingredient_id)"
          @click="openEditDialog(item)"
        >
          {{ item.name }}
          <span v-if="item.qty" class="q-ml-xs text-caption opacity-80">
            {{ item.qty }}{{ item.unit ? ' ' + item.unit : '' }}
          </span>
          <q-tooltip v-if="item.expires_on">
            {{ expiryLabel(item) }}
          </q-tooltip>
        </q-chip>
      </div>
    </div>

    <!-- Empty state with popular quick-picks -->
    <div v-else-if="pantry.pantryLoaded" class="q-mt-xl">
      <div class="text-center text-grey-6 q-mb-md">
        <q-icon name="kitchen" size="64px" />
        <div class="q-mt-sm">Add ingredients to find recipes</div>
      </div>
      <div v-if="popularIngredients.length > 0">
        <div class="text-caption text-grey-6 q-mb-xs text-center">
          Quick-add popular ingredients:
        </div>
        <div class="q-gutter-xs flex flex-center">
          <q-chip
            v-for="ing in popularIngredients"
            :key="ing.id"
            clickable
            dense
            outline
            color="primary"
            @click="void selectIngredient(ing)"
          >
            {{ ing.name }}
          </q-chip>
        </div>
      </div>
    </div>

    <!-- Footer controls -->
    <div class="q-mt-xl">
      <!-- Use-it-up toggle (F14) -->
      <q-item class="q-px-none">
        <q-item-section>
          <q-item-label>Use-it-up mode</q-item-label>
          <q-item-label caption>Prioritize recipes using soon-expiring ingredients</q-item-label>
        </q-item-section>
        <q-item-section side>
          <q-toggle v-model="pantry.useItUp" color="warning" />
        </q-item-section>
      </q-item>

      <!-- Staples toggle -->
      <q-item class="q-px-none">
        <q-item-section>
          <q-item-label>Assume common staples</q-item-label>
          <q-item-label caption>{{ staplesCaption }}</q-item-label>
        </q-item-section>
        <q-item-section side>
          <q-toggle v-model="staplesOn" color="primary" />
        </q-item-section>
      </q-item>

      <!-- Staple chips — editable list -->
      <div v-if="pantry.staplesOn" class="q-mb-sm q-pl-xs">
        <div class="text-caption text-grey-6 q-mb-xs">Tap to exclude:</div>
        <div v-if="!pantry.staplesLoaded" class="q-gutter-xs">
          <q-skeleton v-for="n in 9" :key="n" type="QChip" />
        </div>
        <div v-else class="q-gutter-xs">
          <q-chip
            v-for="s in pantry.loadedStaples"
            :key="s.id"
            dense
            clickable
            :color="pantry.isStapleExcluded(s.id) ? 'grey-3' : 'grey-7'"
            :text-color="pantry.isStapleExcluded(s.id) ? 'grey-5' : 'white'"
            :icon="pantry.isStapleExcluded(s.id) ? 'block' : undefined"
            @click="pantry.toggleStapleExclusion(s.id)"
          >
            {{ s.name }}
          </q-chip>
        </div>
      </div>

      <q-separator class="q-mb-md" />

      <!-- Find Recipes button -->
      <q-btn
        label="Find Recipes"
        color="primary"
        icon-right="arrow_forward"
        class="full-width"
        size="lg"
        :disable="!pantry.hasIngredients"
        no-caps
        unelevated
        @click="findRecipes"
      />
    </div>

    <!-- Edit quantity / expiry dialog -->
    <q-dialog v-model="editDialog.open" position="bottom">
      <q-card style="min-width: 320px; max-width: 480px; width: 100%">
        <q-card-section class="q-pb-sm">
          <div class="text-subtitle1 text-weight-medium">{{ editDialog.name }}</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <div class="row q-gutter-sm">
            <q-input
              v-model.number="editDialog.qty"
              outlined
              dense
              label="Qty"
              type="number"
              min="0"
              step="0.25"
              class="col"
            />
            <q-input
              v-model="editDialog.unit"
              outlined
              dense
              label="Unit"
              placeholder="pcs, g, tbsp…"
              class="col"
            />
          </div>
          <q-input
            v-model="editDialog.expires_on"
            outlined
            dense
            label="Expires on"
            type="date"
            class="q-mt-sm"
          />
        </q-card-section>
        <q-card-actions align="right" class="q-pt-none q-pr-md q-pb-md">
          <q-btn flat label="Cancel" v-close-popup />
          <q-btn flat label="Save" color="primary" @click="void saveEdit()" />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, watch, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useIngredientSearch } from '@/composables/useIngredientSearch'
import { usePantryStore } from '@/stores/pantryStore'
import type { PantryItem } from '@/stores/pantryStore'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

const router = useRouter()
const $q = useQuasar()
const pantry = usePantryStore()
const { results, loading: searchLoading, notFound, search, clear } = useIngredientSearch()

const searchQuery = ref('')
const pantryFilter = ref('')

// ── Staples ───────────────────────────────────────────────────────────────────

const staplesOn = computed({
  get: () => pantry.staplesOn,
  set: () => pantry.toggleStaples(),
})

const staplesCaption = computed(() => {
  if (!pantry.staplesOn) return 'Salt, oil, water, rice, garlic, onion, soy sauce, vinegar, pepper'
  const excluded = pantry.excludedStapleIds.length
  if (excluded === 0) return 'All 9 staples assumed'
  const enabled = pantry.loadedStaples.length - excluded
  return `${enabled} of ${pantry.loadedStaples.length} assumed`
})

// ── Search ─────────────────────────────────────────────────────────────────────

const visibleResults = computed(() => results.value.filter((r) => !pantry.isSelected(r.id)))

const pantrySort = ref<'alpha' | 'expiry'>('alpha')
const hasExpiryItems = computed(() => pantry.items.some((i) => i.expires_on))

const sortedPantryItems = computed(() => {
  const list = [...pantry.items]
  if (pantrySort.value === 'expiry') {
    return list.sort((a, b) => {
      if (!a.expires_on && !b.expires_on) return a.name.localeCompare(b.name)
      if (!a.expires_on) return 1
      if (!b.expires_on) return -1
      return a.expires_on.localeCompare(b.expires_on)
    })
  }
  return list.sort((a, b) => a.name.localeCompare(b.name))
})

const filteredPantryItems = computed(() => {
  const q = pantryFilter.value.trim().toLowerCase()
  if (!q) return sortedPantryItems.value
  return sortedPantryItems.value.filter((i) => i.name.toLowerCase().includes(q))
})

// Popular ingredients (quick-pick for empty pantry state)
const popularIngredients = ref<IngredientSearchResult[]>([])

onMounted(() => {
  void Promise.all([pantry.fetchPantryItems(), pantry.fetchStaples(), loadPopularIngredients()])
})

async function loadPopularIngredients(): Promise<void> {
  const { data } = await supabase
    .from('variant_ingredients')
    .select('ingredient:ingredient_master!ingredient_id(id, name)')
    .in('role', ['main', 'aromatic'])
    .eq('optional', false)

  const counts: Record<string, { id: string; name: string; n: number }> = {}
  for (const row of (data ?? []) as any[]) {
    const ing = row.ingredient as { id: string; name: string } | null
    if (!ing) continue
    if (!counts[ing.id]) counts[ing.id] = { id: ing.id, name: ing.name, n: 0 }
    counts[ing.id]!.n++
  }
  popularIngredients.value = Object.values(counts)
    .sort((a, b) => b.n - a.n)
    .slice(0, 15)
    .map(({ id, name }) => ({ id, name, matched_via: name }))
}

watch(
  () => pantry.staplesOn,
  (on) => {
    if (on) void pantry.fetchStaples()
  },
)

async function onSearch(value: string | number | null): Promise<void> {
  const q = String(value ?? '').trim()
  if (q.length < 2) {
    clear()
    return
  }
  await search(q)
}

function clearSearch(): void {
  searchQuery.value = ''
  clear()
}

async function selectIngredient(item: IngredientSearchResult): Promise<void> {
  await pantry.addItem(item)
  searchQuery.value = ''
  clear()
}

// ── Expiry helpers ────────────────────────────────────────────────────────────

const criticalExpiry = computed(() =>
  pantry.items.filter((i) => i.expires_on !== null && pantry.daysUntilExpiry(i.expires_on) <= 3),
)

const warningExpiry = computed(() =>
  pantry.items.filter(
    (i) =>
      i.expires_on !== null &&
      pantry.daysUntilExpiry(i.expires_on) > 3 &&
      pantry.daysUntilExpiry(i.expires_on) <= 7,
  ),
)

function expiryLabel(item: PantryItem): string {
  if (!item.expires_on) return ''
  const days = pantry.daysUntilExpiry(item.expires_on)
  if (days < 0) return 'Expired'
  if (days === 0) return 'Expires today'
  if (days === 1) return 'Expires tomorrow'
  return `Expires in ${days} days`
}

// ── Edit dialog ───────────────────────────────────────────────────────────────

const editDialog = reactive({
  open: false,
  ingredient_id: '',
  name: '',
  qty: null as number | null,
  unit: '',
  expires_on: '',
})

function openEditDialog(item: PantryItem): void {
  editDialog.ingredient_id = item.ingredient_id
  editDialog.name = item.name
  editDialog.qty = item.qty
  editDialog.unit = item.unit ?? ''
  editDialog.expires_on = item.expires_on ?? ''
  editDialog.open = true
}

async function saveEdit(): Promise<void> {
  await pantry.updateItem(editDialog.ingredient_id, {
    qty: editDialog.qty || null,
    unit: editDialog.unit.trim() || null,
    expires_on: editDialog.expires_on || null,
  })
  editDialog.open = false
}

function confirmClearAll(): void {
  $q.dialog({
    title: 'Clear pantry',
    message: 'Remove all ingredients from your pantry?',
    cancel: true,
    ok: { label: 'Clear all', color: 'negative', flat: true },
  }).onOk(() => void pantry.clearAll())
}

// ── Navigation ────────────────────────────────────────────────────────────────

function findRecipes(): void {
  void router.push('/results')
}
</script>
