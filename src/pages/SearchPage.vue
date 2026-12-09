<template>
  <q-page class="q-pa-md">
    <div class="q-mb-md">
      <div class="text-h5 text-weight-bold">Search Recipes</div>
    </div>

    <q-input
      v-model="searchQuery"
      outlined
      autofocus
      placeholder="Adobo, kare-kare, chicken, patis..."
      debounce="300"
      :loading="loading"
      clearable
      @update:model-value="onSearch"
      @clear="clearAll"
    >
      <template #prepend><q-icon name="search" /></template>
    </q-input>

    <q-pull-to-refresh @refresh="onSearchRefresh">
      <!-- Loading skeleton while searching -->
      <SkeletonList v-if="loading && searchQuery.length >= 2" :count="5" class="q-mt-sm" />

      <!-- Not found (F06.5) -->
      <EmptyState
        v-else-if="notFound"
        icon="manage_search"
        title="No results"
        :subtitle="`No recipes found for &quot;${searchQuery}&quot;`"
      />

      <!-- Filter chips — appear only when results exist -->
      <div v-if="activeResults.length > 0" class="q-mt-sm">
        <!-- Browse category banner -->
        <div v-if="browsingCategory" class="row items-center q-mb-xs q-gutter-xs">
          <q-icon name="category" color="secondary" size="14px" />
          <span class="text-caption text-weight-medium">{{ browsingCategory }}</span>
          <q-btn flat dense round icon="close" size="xs" color="grey-6" @click="clearAll" />
        </div>
        <!-- Group filter -->
        <div class="q-gutter-xs">
          <q-chip
            v-for="g in groupOptions"
            :key="g"
            clickable
            dense
            :color="filterGroup === g ? 'primary' : undefined"
            :outline="filterGroup !== g"
            @click="filterGroup = filterGroup === g ? null : g"
          >
            {{ g }}
          </q-chip>
        </div>
        <!-- Category filter (F45) -->
        <div v-if="categoryOptions.length > 1" class="q-mt-xs q-gutter-xs">
          <q-chip
            v-for="cat in categoryOptions"
            :key="cat"
            clickable
            dense
            :color="filterCategory === cat ? 'secondary' : undefined"
            :outline="filterCategory !== cat"
            @click="filterCategory = filterCategory === cat ? null : cat"
          >
            {{ cat }}
          </q-chip>
        </div>
        <!-- Status filter -->
        <div class="q-mt-xs q-gutter-xs">
          <q-chip
            v-if="hasTestedResults"
            clickable
            dense
            :color="filterStatus === 'tested' ? 'positive' : undefined"
            :outline="filterStatus !== 'tested'"
            @click="filterStatus = filterStatus === 'tested' ? null : 'tested'"
          >
            tested only
          </q-chip>
          <!-- Favorites filter -->
          <q-chip
            v-if="favSet.size > 0"
            clickable
            dense
            :color="filterFavs ? 'negative' : undefined"
            :outline="!filterFavs"
            icon="favorite"
            @click="filterFavs = !filterFavs"
          >
            favorites only
          </q-chip>
        </div>
      </div>

      <!-- Result count -->
      <div v-if="activeResults.length > 0" class="text-caption text-grey-6 q-mt-sm">
        {{ filteredResults.length
        }}{{
          filteredResults.length !== activeResults.length ? ` of ${activeResults.length}` : ''
        }}
        result{{ filteredResults.length !== 1 ? 's' : '' }}
      </div>

      <!-- Results (F06.4 — labeled as dish / variant / ingredient) -->
      <q-list v-if="!loading && filteredResults.length > 0" class="q-mt-xs" separator>
        <q-item
          v-for="item in filteredResults"
          :key="item.variant_id"
          clickable
          @click="openVariant(item.variant_id)"
        >
          <q-item-section>
            <q-item-label class="text-weight-medium">
              {{ item.dish_name }}
              <span v-if="item.variant_title !== item.dish_name" class="text-grey-6">
                — {{ item.variant_title }}
              </span>
            </q-item-label>
            <q-item-label caption class="row items-center q-gutter-xs">
              <span v-if="item.group_name">
                <q-icon name="place" size="12px" /> {{ item.group_name }}
              </span>
              <q-badge
                v-if="categoryByVariant[item.variant_id]"
                color="grey-3"
                text-color="grey-7"
                size="xs"
              >
                {{ categoryByVariant[item.variant_id] }}
              </q-badge>
              <q-badge :color="statusColor(item.status)" class="text-capitalize q-ml-xs">
                {{ item.status }}
              </q-badge>
              <span v-if="cookedByVariant[item.variant_id]" class="text-positive q-ml-xs">
                <q-icon name="restaurant" size="11px" />
                {{ cookedByVariant[item.variant_id] }}×
              </span>
            </q-item-label>
          </q-item-section>
          <q-item-section side>
            <div class="column items-end q-gutter-xs">
              <q-chip dense :color="typeColor(item.result_type)" text-color="white" size="sm">
                {{ item.result_type }}
              </q-chip>
              <div class="row q-gutter-xs">
                <q-icon
                  v-if="favSet.has(item.variant_id)"
                  name="favorite"
                  color="negative"
                  size="14px"
                />
                <q-icon
                  v-if="plannerSet.has(item.variant_id)"
                  name="event_note"
                  color="primary"
                  size="14px"
                >
                  <q-tooltip>In this week's planner</q-tooltip>
                </q-icon>
              </div>
            </div>
          </q-item-section>
        </q-item>
      </q-list>

      <!-- Filter removed all results -->
      <div
        v-else-if="activeResults.length > 0 && filteredResults.length === 0"
        class="text-center text-grey-6 q-mt-md"
      >
        No results match the selected filter.
        <q-btn
          flat
          dense
          no-caps
          size="sm"
          color="primary"
          label="Clear filter"
          class="q-ml-sm"
          @click="
            filterGroup = null
            filterStatus = null
            filterCategory = null
          "
        />
      </div>

      <!-- Empty / initial state with recent searches + category browse -->
      <div v-else-if="!loading && !browseLoading && !notFound">
        <div v-if="recentSearches.length > 0" class="q-mt-md">
          <div class="text-caption text-grey-6 q-mb-xs">Recent searches</div>
          <div class="q-gutter-xs">
            <q-chip
              v-for="term in recentSearches"
              :key="term"
              clickable
              dense
              outline
              color="primary"
              icon="history"
              @click="applyRecent(term)"
            >
              {{ term }}
            </q-chip>
          </div>
        </div>

        <!-- Browse by meal type (F45) -->
        <div v-if="availableCategories.length > 0" class="q-mt-md">
          <div class="text-caption text-grey-6 q-mb-xs">Browse by meal type</div>
          <div class="q-gutter-xs">
            <q-chip
              v-for="cat in availableCategories"
              :key="cat"
              clickable
              dense
              :color="browsingCategory === cat ? 'secondary' : undefined"
              :outline="browsingCategory !== cat"
              icon="category"
              @click="void browseCategory(cat)"
            >
              {{ cat }}
            </q-chip>
          </div>
        </div>

        <!-- Recently cooked -->
        <div v-if="recentCooks.length > 0" class="q-mt-md">
          <div class="text-caption text-grey-6 q-mb-xs">Recently cooked</div>
          <q-list separator>
            <q-item
              v-for="cook in recentCooks"
              :key="cook.id"
              clickable
              dense
              @click="openVariant(cook.variant_id)"
            >
              <q-item-section>
                <q-item-label class="text-weight-medium">{{ cook.dish_name }}</q-item-label>
                <q-item-label caption>{{ cook.variant_title }}</q-item-label>
              </q-item-section>
              <q-item-section side>
                <div class="row items-center q-gutter-xs">
                  <span class="text-caption text-grey-5">{{ cook.cooked_on }}</span>
                  <q-rating
                    v-if="cook.rating"
                    :model-value="cook.rating"
                    size="xs"
                    color="warning"
                    readonly
                  />
                </div>
              </q-item-section>
            </q-item>
          </q-list>
        </div>

        <div
          v-if="
            recentSearches.length === 0 &&
            availableCategories.length === 0 &&
            recentCooks.length === 0
          "
          class="text-center q-mt-xl text-grey-6"
        >
          <q-icon name="menu_book" size="64px" />
          <div class="q-mt-sm">Search by dish name, variant, or ingredient</div>
        </div>
      </div>
    </q-pull-to-refresh>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useVariantSearch } from '@/composables/useVariantSearch'
import { useRecentSearches } from '@/composables/useRecentSearches'
import SkeletonList from '@/components/SkeletonList.vue'
import EmptyState from '@/components/EmptyState.vue'
import { usePlannerStore } from '@/stores/plannerStore'
import { supabase } from '@/boot/supabase'
import type { VariantSearchResult } from '@/composables/useVariantSearch'

const router = useRouter()
const plannerStore = usePlannerStore()
const { results, loading, notFound, search, clear } = useVariantSearch()
const searchQuery = ref('')
const filterGroup = ref<string | null>(null)
const filterStatus = ref<string | null>(null)
const filterCategory = ref<string | null>(null)
const filterFavs = ref(false)

// category per variant_id — populated after each search
const categoryByVariant = ref<Record<string, string | null>>({})
// cooked count per variant_id
const cookedByVariant = ref<Record<string, number>>({})
// favorites set — loaded on mount
const favSet = ref<Set<string>>(new Set())
// planner set — derived from current week's plan
const plannerSet = computed(() => new Set(plannerStore.allVariantIds))

// ── Category browse (F45) ─────────────────────────────────────────────────────

const availableCategories = ref<string[]>([])
const browsingCategory = ref<string | null>(null)
const browseResults = ref<VariantSearchResult[]>([])
const browseLoading = ref(false)

interface RecentCookEntry {
  id: string
  variant_id: string
  dish_name: string
  variant_title: string
  cooked_on: string
  rating: number | null
}

const recentCooks = ref<RecentCookEntry[]>([])

onMounted(async () => {
  const [catRes, favRes, cookRes] = await Promise.all([
    supabase.from('dishes').select('category').not('category', 'is', null),
    supabase.from('favorites').select('variant_id'),
    supabase
      .from('cooked_log')
      .select(
        `id, cooked_on, rating,
         variant:variants!variant_id(id, title, dish:dishes!dish_id(name))`,
      )
      .order('cooked_on', { ascending: false })
      .limit(10),
  ])
  availableCategories.value = [
    ...new Set(
      ((catRes.data ?? []) as { category: string | null }[])
        .map((r) => r.category)
        .filter(Boolean) as string[],
    ),
  ].sort()
  favSet.value = new Set(((favRes.data ?? []) as { variant_id: string }[]).map((r) => r.variant_id))
  const seen = new Set<string>()
  recentCooks.value = ((cookRes.data ?? []) as any[])
    .filter((row) => {
      const vid = (row.variant as { id: string } | null)?.id
      if (!vid || seen.has(vid)) return false
      seen.add(vid)
      return true
    })
    .slice(0, 6)
    .map((row) => ({
      id: row.id as string,
      variant_id: (row.variant as { id: string } | null)?.id ?? '',
      dish_name: (row.variant?.dish as { name: string } | null)?.name ?? '',
      variant_title: (row.variant as { title: string } | null)?.title ?? '',
      cooked_on: row.cooked_on as string,
      rating: row.rating as number | null,
    }))
})

async function browseCategory(cat: string): Promise<void> {
  if (browsingCategory.value === cat) {
    browsingCategory.value = null
    browseResults.value = []
    return
  }
  browseLoading.value = true
  browsingCategory.value = cat
  filterGroup.value = null
  filterStatus.value = null
  filterCategory.value = null
  categoryByVariant.value = {}
  cookedByVariant.value = {}

  const { data: dishData } = await supabase.from('dishes').select('id').eq('category', cat)
  const dishIds = ((dishData ?? []) as { id: string }[]).map((d) => d.id)

  if (dishIds.length === 0) {
    browseResults.value = []
    browseLoading.value = false
    return
  }

  const { data } = await supabase
    .from('variants')
    .select(
      `id, title, status,
       dish:dishes!dish_id(name),
       grp:groups!group_id(name)`,
    )
    .in('dish_id', dishIds)
    .order('title')

  browseResults.value = ((data ?? []) as any[]).map((v) => ({
    variant_id: v.id as string,
    variant_title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    group_name: (v.grp as { name: string } | null)?.name ?? null,
    status: v.status as string,
    result_type: 'dish' as const,
  }))

  // Set category for all browse results
  for (const r of browseResults.value) {
    categoryByVariant.value[r.variant_id] = cat
  }

  void fetchCookedCounts()
  browseLoading.value = false
}

const activeResults = computed(() => (browsingCategory.value ? browseResults.value : results.value))

const groupOptions = computed(() => {
  const names = [
    ...new Set(activeResults.value.map((r) => r.group_name).filter(Boolean)),
  ] as string[]
  return names.sort()
})

const categoryOptions = computed(() => {
  const cats = [
    ...new Set(Object.values(categoryByVariant.value).filter(Boolean) as string[]),
  ].sort()
  return cats
})

const hasTestedResults = computed(() => activeResults.value.some((r) => r.status === 'tested'))

const filteredResults = computed(() => {
  return activeResults.value.filter((r) => {
    if (filterGroup.value && r.group_name !== filterGroup.value) return false
    if (filterStatus.value && r.status !== filterStatus.value) return false
    if (filterCategory.value && categoryByVariant.value[r.variant_id] !== filterCategory.value)
      return false
    if (filterFavs.value && !favSet.value.has(r.variant_id)) return false
    return true
  })
})

async function fetchCategories(): Promise<void> {
  const ids = results.value.map((r) => r.variant_id)
  if (!ids.length) return
  const { data } = await supabase
    .from('variants')
    .select('id, dish:dishes!dish_id(category)')
    .in('id', ids)
  const map: Record<string, string | null> = {}
  for (const row of (data ?? []) as any[]) {
    map[row.id as string] = (row.dish as { category: string | null } | null)?.category ?? null
  }
  categoryByVariant.value = map
}

async function fetchCookedCounts(): Promise<void> {
  const ids = activeResults.value.map((r) => r.variant_id)
  if (!ids.length) return
  const { data } = await supabase.from('cooked_log').select('variant_id').in('variant_id', ids)
  const map: Record<string, number> = {}
  for (const row of (data ?? []) as { variant_id: string }[]) {
    map[row.variant_id] = (map[row.variant_id] ?? 0) + 1
  }
  cookedByVariant.value = map
}

const { recentSearches, addSearch } = useRecentSearches()

async function onSearch(value: string | number | null): Promise<void> {
  const q = String(value ?? '').trim()
  browsingCategory.value = null
  browseResults.value = []
  if (q.length < 2) {
    clear()
    filterGroup.value = null
    filterStatus.value = null
    filterCategory.value = null
    categoryByVariant.value = {}
    cookedByVariant.value = {}
    return
  }
  await search(q)
  addSearch(q)
  filterGroup.value = null
  filterStatus.value = null
  filterCategory.value = null
  filterFavs.value = false
  void fetchCategories()
  void fetchCookedCounts()
}

function clearAll(): void {
  clear()
  browsingCategory.value = null
  browseResults.value = []
  filterGroup.value = null
  filterStatus.value = null
  filterCategory.value = null
  filterFavs.value = false
  categoryByVariant.value = {}
  cookedByVariant.value = {}
}

function applyRecent(term: string): void {
  searchQuery.value = term
  void onSearch(term)
}

async function onSearchRefresh(done: () => void): Promise<void> {
  if (searchQuery.value.length >= 2) {
    await search(searchQuery.value)
    void fetchCategories()
    void fetchCookedCounts()
  } else if (browsingCategory.value) {
    await browseCategory(browsingCategory.value)
  }
  done()
}

function openVariant(variantId: string): void {
  void router.push(`/variant/${variantId}`)
}

function statusColor(status: string): string {
  if (status === 'tested') return 'positive'
  if (status === 'sourced') return 'info'
  return 'grey'
}

function typeColor(type: string): string {
  if (type === 'dish') return 'primary'
  if (type === 'variant') return 'secondary'
  return 'accent'
}
</script>
