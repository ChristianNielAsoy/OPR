<template>
  <q-page class="q-pa-md">
    <!-- Loading -->
    <div v-if="loading" class="q-pa-xs">
      <SkeletonCard v-for="n in 4" :key="n" />
    </div>

    <!-- No matches -->
    <EmptyState
      v-else-if="noMatches"
      icon="no_meals"
      title="No matches"
      subtitle="Try adding more ingredients to your pantry"
      action-label="Back to pantry"
      @action="$router.back()"
    />

    <q-pull-to-refresh v-else @refresh="onRefresh">
      <!-- Surprise me (F42) -->
      <div class="row justify-end q-mb-xs">
        <q-btn
          flat
          dense
          no-caps
          icon="casino"
          color="grey-6"
          label="Surprise me"
          size="sm"
          @click="surpriseMe"
        />
      </div>

      <!-- Use-it-up banner (F14) -->
      <q-banner
        v-if="pantry.useItUp && pantry.expiringItems.length > 0"
        class="bg-warning text-white rounded-borders q-mb-md"
        dense
      >
        <template #avatar><q-icon name="timer" /></template>
        <span class="text-weight-medium">Use up soon: </span>
        <span v-for="item in pantry.expiringItems" :key="item.ingredient_id" class="q-mr-xs">
          {{ item.name }}
          <span class="text-caption">({{ expiryLabel(item) }})</span>{{ ' ' }}
        </span>
      </q-banner>

      <!-- Filters (F20) -->
      <div class="q-mb-md">
        <div class="row q-gutter-sm items-center">
          <!-- Group filter -->
          <q-select
            v-model="filterGroup"
            :options="groupOptions"
            outlined
            dense
            clearable
            label="Group"
            style="min-width: 140px"
            emit-value
            map-options
          />
          <!-- Technique filter -->
          <q-select
            v-if="techniqueOptions.length > 0"
            v-model="filterTechnique"
            :options="techniqueOptions"
            outlined
            dense
            clearable
            label="Technique"
            style="min-width: 130px"
            emit-value
            map-options
          />
          <!-- Category filter -->
          <q-select
            v-if="categoryOptions.length > 0"
            v-model="filterCategory"
            :options="categoryOptions"
            outlined
            dense
            clearable
            label="Category"
            style="min-width: 130px"
            emit-value
            map-options
          />
        </div>
        <!-- Flavor filter chips -->
        <div v-if="flavorOptions.length > 0" class="q-mt-xs q-gutter-xs">
          <q-chip
            v-for="opt in flavorOptions"
            :key="opt.value"
            clickable
            dense
            :color="filterFlavor === opt.value ? 'teal' : undefined"
            :outline="filterFlavor !== opt.value"
            :text-color="filterFlavor === opt.value ? 'white' : undefined"
            @click="filterFlavor = filterFlavor === opt.value ? null : opt.value"
          >
            {{ opt.label }}
          </q-chip>
        </div>
        <!-- Time filter chips -->
        <div class="q-mt-xs q-gutter-xs">
          <q-chip
            v-for="opt in timeOptions"
            :key="opt.label"
            clickable
            dense
            :color="filterTime === opt.value ? 'primary' : undefined"
            :outline="filterTime !== opt.value"
            @click="filterTime = filterTime === opt.value ? null : opt.value"
          >
            {{ opt.label }}
          </q-chip>
        </div>
        <!-- Diet filter chips (F43) -->
        <div class="q-mt-xs q-gutter-xs">
          <q-chip
            v-for="opt in dietOptions"
            :key="opt.value"
            clickable
            dense
            :color="filterDiet === opt.value ? 'deep-orange' : undefined"
            :outline="filterDiet !== opt.value"
            :text-color="filterDiet === opt.value ? 'white' : undefined"
            @click="filterDiet = filterDiet === opt.value ? null : opt.value"
          >
            {{ opt.label }}
          </q-chip>
          <span v-if="hasFilters" class="q-ml-sm">
            <q-btn
              flat
              dense
              no-caps
              size="sm"
              color="grey-6"
              label="Clear filters"
              @click="clearFilters"
            />
          </span>
        </div>
      </div>

      <!-- Sort control -->
      <div class="q-mb-sm q-gutter-xs row items-center">
        <div class="text-caption text-grey-6">Sort:</div>
        <q-chip
          clickable
          dense
          :color="sortMode === 'score' ? 'primary' : undefined"
          :outline="sortMode !== 'score'"
          @click="sortMode = 'score'"
        >
          Best match
        </q-chip>
        <q-chip
          clickable
          dense
          :color="sortMode === 'simple' ? 'primary' : undefined"
          :outline="sortMode !== 'simple'"
          @click="sortMode = 'simple'"
        >
          Simplest
        </q-chip>
        <q-chip
          clickable
          dense
          :color="sortMode === 'quick' ? 'primary' : undefined"
          :outline="sortMode !== 'quick'"
          @click="sortMode = 'quick'"
        >
          Quickest
        </q-chip>
      </div>

      <!-- Max missing control (F02.5) -->
      <div class="row items-center q-mb-sm q-gutter-xs">
        <div class="text-caption text-grey-6">Max missing:</div>
        <q-btn
          flat
          dense
          round
          icon="remove"
          size="xs"
          color="grey-6"
          :disable="maxMissing <= 0 || loading"
          @click="
            maxMissing--
            rerun()
          "
        />
        <span class="text-caption text-weight-medium" style="min-width: 16px; text-align: center">{{
          maxMissing
        }}</span>
        <q-btn
          flat
          dense
          round
          icon="add"
          size="xs"
          color="grey-6"
          :disable="maxMissing >= 5 || loading"
          @click="
            maxMissing++
            void rerun()
          "
        />
      </div>

      <!-- Match count summary -->
      <div class="text-caption text-grey-6 q-mb-sm">
        {{ allCards.length }} recipe{{ allCards.length !== 1 ? 's' : '' }} matched
        <span v-if="hasFilters">
          ·
          {{ filtered.cook_now.length + filtered.missing_few.length + filtered.needs_swap.length }}
          shown
        </span>
      </div>

      <!-- Daily pick (F54) -->
      <q-banner
        v-if="dailyPick && !hasFilters"
        class="bg-purple-1 text-purple-9 rounded-borders q-mb-md"
        dense
      >
        <template #avatar><q-icon name="today" color="purple-5" /></template>
        Today's pick:
        <strong>{{ dailyPick.dish_name }}</strong>
        <span class="text-caption q-ml-xs">{{ dailyPick.variant_title }}</span>
        <template #action>
          <q-btn
            flat
            dense
            no-caps
            color="purple-7"
            label="Cook it"
            @click="openVariant(dailyPick)"
          />
        </template>
      </q-banner>

      <!-- Buy 1, unlock more (F18) -->
      <q-banner
        v-if="buyOneUnlock && !hasFilters"
        class="bg-indigo-1 text-indigo-9 rounded-borders q-mb-md"
        dense
      >
        <template #avatar><q-icon name="lightbulb" color="indigo-5" /></template>
        Add <strong>{{ buyOneUnlock.name }}</strong> to unlock {{ buyOneUnlock.count }} more
        recipe{{ buyOneUnlock.count !== 1 ? 's' : '' }}.
      </q-banner>

      <!-- Cook Now -->
      <BucketSection
        v-if="filtered.cook_now.length > 0"
        label="Cook Now"
        icon="check_circle"
        color="positive"
        :cards="filtered.cook_now"
        @open="openVariant"
      />

      <!-- Missing 1-2 -->
      <BucketSection
        v-if="filtered.missing_few.length > 0"
        label="Missing 1–2"
        icon="shopping_cart"
        color="warning"
        :cards="filtered.missing_few"
        @open="openVariant"
        class="q-mt-lg"
      />
      <q-btn
        v-if="filtered.missing_few.length > 0"
        flat
        no-caps
        dense
        size="sm"
        icon="add_shopping_cart"
        color="grey-6"
        label="Add all missing to grocery"
        class="q-mt-xs full-width"
        @click="addAllMissingToGrocery"
      />

      <!-- Needs a Swap -->
      <BucketSection
        v-if="filtered.needs_swap.length > 0"
        label="Needs a Swap"
        icon="swap_horiz"
        color="info"
        :cards="filtered.needs_swap"
        @open="openVariant"
        class="q-mt-lg"
      />

      <!-- All filtered out -->
      <div
        v-if="
          hasFilters &&
          filtered.cook_now.length === 0 &&
          filtered.missing_few.length === 0 &&
          filtered.needs_swap.length === 0
        "
        class="text-center text-grey-6 q-mt-xl"
      >
        <q-icon name="filter_alt_off" size="48px" />
        <div class="q-mt-sm">No results match the current filters.</div>
        <q-btn
          flat
          no-caps
          label="Clear filters"
          color="primary"
          class="q-mt-sm"
          @click="clearFilters"
        />
      </div>
    </q-pull-to-refresh>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { supabase } from '@/boot/supabase'
import { useMatchVariants } from '@/composables/useMatchVariants'
import { usePantryStore } from '@/stores/pantryStore'
import { useMatchStore } from '@/stores/matchStore'
import BucketSection from '@/components/BucketSection.vue'
import { useGroceryStore } from '@/stores/groceryStore'
import SkeletonCard from '@/components/SkeletonCard.vue'
import EmptyState from '@/components/EmptyState.vue'
import type { MatchResult, MatchBuckets } from '@/composables/useMatchVariants'
import type { PantryItem } from '@/stores/pantryStore'

const router = useRouter()
const route = useRoute()
const pantry = usePantryStore()
const matchStore = useMatchStore()
const grocery = useGroceryStore()
const { buckets, loading, noMatches, match } = useMatchVariants()

// ── Max missing (F02.5) ───────────────────────────────────────────────────────

const maxMissing = ref(2)

async function rerun(): Promise<void> {
  await match(pantry.pantryIdsForMatch, false, maxMissing.value)
  const all = [...buckets.value.cook_now, ...buckets.value.missing_few, ...buckets.value.needs_swap]
  matchStore.setResults(all)
  void enrichWithSiblings(all)
  void enrichWithMeta(all)
  void enrichWithCookedCounts(all)
}

async function onRefresh(done: () => void): Promise<void> {
  await rerun()
  done()
}

// ── Filters (F20) ─────────────────────────────────────────────────────────────

const filterGroup = ref<string | null>(null)
const filterTechnique = ref<string | null>(null)
const filterTime = ref<string | null>(null)
const filterDiet = ref<string | null>(null)
const filterCategory = ref<string | null>(null)
const filterFlavor = ref<string | null>(null)
const sortMode = ref<'score' | 'simple' | 'quick'>('score')

// Diet filter — variant IDs that contain a disallowed ingredient for the selected diet
const dietExcludeIds = ref<Set<string>>(new Set())
const dietCache: Record<string, Set<string>> = {}

const dietOptions = [
  { label: 'No Pork', value: 'no-pork' },
  { label: 'No Shellfish', value: 'no-shellfish' },
  { label: 'Vegetarian', value: 'vegetarian' },
]

// ILIKE patterns per diet key — queries ingredient_master names
const dietPatterns: Record<string, string[]> = {
  'no-pork': [
    'name.ilike.%pork%',
    'name.eq.liempo',
    'name.eq.lechon',
    'name.eq.sisig',
    'name.eq.dinuguan',
    'name.eq.tocino',
    'name.eq.longganisa',
    'name.eq.bagnet',
    'name.eq.chicharon',
  ],
  'no-shellfish': [
    'name.ilike.%shrimp%',
    'name.ilike.%crab%',
    'name.ilike.%squid%',
    'name.ilike.%oyster%',
    'name.eq.tahong',
    'name.eq.talaba',
    'name.eq.hipon',
    'name.eq.alimango',
    'name.eq.alimasag',
    'name.ilike.%clam%',
    'name.ilike.%mussel%',
  ],
  vegetarian: [
    'name.ilike.%chicken%',
    'name.ilike.%pork%',
    'name.ilike.%beef%',
    'name.ilike.%shrimp%',
    'name.ilike.%crab%',
    'name.ilike.%squid%',
    'name.ilike.%fish%',
    'name.eq.bangus',
    'name.eq.tilapia',
    'name.eq.tanigue',
    'name.eq.galunggong',
    'name.eq.daing',
    'name.eq.bagoong',
    'name.eq.patis',
    'name.eq.tinapa',
  ],
}

async function loadDietExcludes(diet: string): Promise<void> {
  if (dietCache[diet]) {
    dietExcludeIds.value = dietCache[diet]!
    return
  }
  const pattern = dietPatterns[diet]
  if (!pattern) return

  const { data: ingData } = await supabase
    .from('ingredient_master')
    .select('id')
    .or(pattern.join(','))

  const ingIds = ((ingData ?? []) as { id: string }[]).map((r) => r.id)
  if (!ingIds.length) {
    const empty = new Set<string>()
    dietCache[diet] = empty
    dietExcludeIds.value = empty
    return
  }

  const { data: viData } = await supabase
    .from('variant_ingredients')
    .select('variant_id')
    .in('ingredient_id', ingIds)

  const excludeSet = new Set(((viData ?? []) as { variant_id: string }[]).map((r) => r.variant_id))
  dietCache[diet] = excludeSet
  dietExcludeIds.value = excludeSet
}

watch(filterDiet, async (diet) => {
  if (diet) await loadDietExcludes(diet)
  else dietExcludeIds.value = new Set()
})

const timeOptions = [
  { label: '< 30 min', value: 'lt30' },
  { label: '30–60 min', value: 'bt3060' },
  { label: '> 60 min', value: 'gt60' },
]

const allCards = computed(() => [
  ...buckets.value.cook_now,
  ...buckets.value.missing_few,
  ...buckets.value.needs_swap,
])

const groupOptions = computed(() => {
  const names = [...new Set(allCards.value.map((c) => c.group_name).filter(Boolean))] as string[]
  return names.sort().map((n) => ({ label: n, value: n }))
})

const techniqueOptions = computed(() => {
  const techs = [...new Set(allCards.value.map((c) => c.technique).filter(Boolean))] as string[]
  return techs.sort().map((t) => ({ label: t, value: t }))
})

const categoryOptions = computed(() => {
  const cats = [...new Set(allCards.value.map((c) => c.category).filter(Boolean))] as string[]
  return cats.sort().map((c) => ({ label: c, value: c }))
})

const flavorOptions = computed(() => {
  const tags = new Set<string>()
  for (const card of allCards.value) {
    if (card.flavor_tags) {
      card.flavor_tags
        .split(',')
        .map((t) => t.trim())
        .filter(Boolean)
        .forEach((t) => tags.add(t))
    }
  }
  return [...tags].sort().map((t) => ({ label: t, value: t }))
})

const hasFilters = computed(
  () =>
    filterGroup.value !== null ||
    filterTechnique.value !== null ||
    filterTime.value !== null ||
    filterDiet.value !== null ||
    filterCategory.value !== null ||
    filterFlavor.value !== null,
)

// Daily pick (F54) — consistent daily suggestion from cook_now, seeded by date
const dailyPick = computed(() => {
  const pool = buckets.value.cook_now
  if (!pool.length) return null
  const today = new Date().toISOString().slice(0, 10)
  const seed = today.split('-').reduce((acc, n) => acc + parseInt(n, 10), 0)
  return pool[seed % pool.length] ?? null
})

// Buy 1, unlock more (F18) — which single missing ingredient appears in the most missing_few recipes
const buyOneUnlock = computed(() => {
  const counts: Record<string, number> = {}
  for (const card of buckets.value.missing_few) {
    for (const name of card.missing_names) {
      counts[name] = (counts[name] ?? 0) + 1
    }
  }
  const best = Object.entries(counts).sort((a, b) => b[1] - a[1])[0]
  return best && best[1] >= 2 ? { name: best[0], count: best[1] } : null
})

function passesFilter(card: MatchResult): boolean {
  if (filterGroup.value && card.group_name !== filterGroup.value) return false
  if (filterTechnique.value && card.technique !== filterTechnique.value) return false
  if (filterTime.value) {
    const t = card.time_mins
    if (filterTime.value === 'lt30' && (t === null || t >= 30)) return false
    if (filterTime.value === 'bt3060' && (t === null || t < 30 || t > 60)) return false
    if (filterTime.value === 'gt60' && (t === null || t <= 60)) return false
  }
  if (filterDiet.value && dietExcludeIds.value.has(card.variant_id)) return false
  if (filterCategory.value && card.category !== filterCategory.value) return false
  if (filterFlavor.value) {
    const tags = (card.flavor_tags ?? '')
      .split(',')
      .map((t) => t.trim())
      .filter(Boolean)
    if (!tags.includes(filterFlavor.value)) return false
  }
  return true
}

function applySort(cards: MatchResult[]): MatchResult[] {
  if (sortMode.value === 'simple') {
    return [...cards].sort((a, b) => a.total_main - b.total_main)
  }
  if (sortMode.value === 'quick') {
    return [...cards].sort((a, b) => {
      if (a.time_mins === null && b.time_mins === null) return 0
      if (a.time_mins === null) return 1
      if (b.time_mins === null) return -1
      return a.time_mins - b.time_mins
    })
  }
  return cards
}

const filtered = computed((): MatchBuckets => ({
  cook_now: applySort(buckets.value.cook_now.filter(passesFilter)),
  missing_few: applySort(buckets.value.missing_few.filter(passesFilter)),
  needs_swap: applySort(buckets.value.needs_swap.filter(passesFilter)),
}))

function clearFilters(): void {
  filterGroup.value = null
  filterTechnique.value = null
  filterTime.value = null
  filterDiet.value = null
  filterCategory.value = null
  filterFlavor.value = null
}

// ── Category + flavor enrichment (F20) ───────────────────────────────────────

async function enrichWithMeta(cards: MatchResult[]): Promise<void> {
  if (!cards.length) return
  const variantIds = cards.map((c) => c.variant_id)
  const { data } = await supabase
    .from('variants')
    .select('id, flavor_tags, dish:dishes!dish_id(category)')
    .in('id', variantIds)
  const lookup: Record<string, { category: string | null; flavor_tags: string | null }> = {}
  for (const row of (data ?? []) as any[]) {
    lookup[row.id as string] = {
      category: (row.dish as { category: string | null } | null)?.category ?? null,
      flavor_tags: row.flavor_tags as string | null,
    }
  }
  for (const card of cards) {
    const meta = lookup[card.variant_id]
    if (meta) {
      card.category = meta.category
      card.flavor_tags = meta.flavor_tags
    }
  }
}

// ── Sibling groups enrichment (F19) ───────────────────────────────────────────

async function enrichWithSiblings(cards: MatchResult[]): Promise<void> {
  if (!cards.length) return

  const variantIds = cards.map((c) => c.variant_id)

  const { data: vData } = await supabase.from('variants').select('id, dish_id').in('id', variantIds)

  const rows = (vData ?? []) as { id: string; dish_id: string }[]
  const dishIds = [...new Set(rows.map((r) => r.dish_id))]
  const variantToDish: Record<string, string> = {}
  for (const r of rows) variantToDish[r.id] = r.dish_id

  if (!dishIds.length) return

  const { data: sibData } = await supabase
    .from('variants')
    .select('dish_id, grp:groups!group_id(name)')
    .in('dish_id', dishIds)

  const dishToGroups: Record<string, string[]> = {}
  for (const s of (sibData ?? []) as any[]) {
    const gname = (s.grp as { name: string } | null)?.name
    if (!gname || !dishToGroups[s.dish_id as string]) {
      if (gname) dishToGroups[s.dish_id as string] = []
    }
    if (gname && !dishToGroups[s.dish_id as string]!.includes(gname)) {
      dishToGroups[s.dish_id as string]!.push(gname)
    }
  }

  for (const card of cards) {
    const dId = variantToDish[card.variant_id]
    if (!dId) continue
    const siblings = (dishToGroups[dId] ?? []).filter((g) => g !== card.group_name)
    if (siblings.length) card.sibling_groups = siblings
  }
}

// ── Cooked count enrichment ───────────────────────────────────────────────────

async function enrichWithCookedCounts(cards: MatchResult[]): Promise<void> {
  if (!cards.length) return
  const ids = cards.map((c) => c.variant_id)
  const { data } = await supabase.from('cooked_log').select('variant_id').in('variant_id', ids)
  const counts: Record<string, number> = {}
  for (const row of (data ?? []) as { variant_id: string }[]) {
    counts[row.variant_id] = (counts[row.variant_id] ?? 0) + 1
  }
  for (const card of cards) {
    card.cooked_count = counts[card.variant_id] ?? 0
  }
}

// ── Use-it-up sorting (F14) ───────────────────────────────────────────────────

async function sortForUseItUp(bucketRef: MatchResult[]): Promise<void> {
  const expiringIds = pantry.expiringItems.map((i) => i.ingredient_id)
  if (!expiringIds.length) return
  const variantIds = bucketRef.map((c) => c.variant_id)
  if (!variantIds.length) return
  const { data } = await supabase
    .from('variant_ingredients')
    .select('variant_id')
    .in('variant_id', variantIds)
    .in('ingredient_id', expiringIds)
  const hitSet = new Set(((data ?? []) as { variant_id: string }[]).map((r) => r.variant_id))
  bucketRef.sort((a, b) => {
    const aHit = hitSet.has(a.variant_id) ? 1 : 0
    const bHit = hitSet.has(b.variant_id) ? 1 : 0
    return bHit - aHit
  })
}

// ── Load ──────────────────────────────────────────────────────────────────────

onMounted(async () => {
  // Pre-select group filter from query param (e.g. from GroupDetailPage)
  const qGroup = route.query['group']
  if (typeof qGroup === 'string' && qGroup) filterGroup.value = qGroup

  await Promise.all([pantry.fetchPantryItems(), pantry.fetchStaples()])
  await match(pantry.pantryIdsForMatch, false, maxMissing.value)

  const all = [...buckets.value.cook_now, ...buckets.value.missing_few, ...buckets.value.needs_swap]
  matchStore.setResults(all)
  void enrichWithSiblings(all)
  void enrichWithMeta(all)
  void enrichWithCookedCounts(all)

  if (pantry.useItUp && pantry.expiringItems.length > 0) {
    await Promise.all([
      sortForUseItUp(buckets.value.cook_now),
      sortForUseItUp(buckets.value.missing_few),
      sortForUseItUp(buckets.value.needs_swap),
    ])
  }
})

function openVariant(card: MatchResult): void {
  void router.push(`/variant/${card.variant_id}`)
}

// F40: batch add all missing ingredients from "Missing 1-2" bucket to grocery
function addAllMissingToGrocery(): void {
  const cards = hasFilters.value ? filtered.value.missing_few : buckets.value.missing_few
  for (const card of cards) {
    grocery.addMany(card.missing_names, card.variant_title)
  }
}

function surpriseMe(): void {
  const pool = hasFilters.value
    ? [...filtered.value.cook_now, ...filtered.value.missing_few, ...filtered.value.needs_swap]
    : allCards.value
  if (!pool.length) return
  const pick = pool[Math.floor(Math.random() * pool.length)]!
  void router.push(`/variant/${pick.variant_id}`)
}

function expiryLabel(item: PantryItem): string {
  if (!item.expires_on) return ''
  const days = pantry.daysUntilExpiry(item.expires_on)
  if (days < 0) return 'expired'
  if (days === 0) return 'today'
  if (days === 1) return 'tomorrow'
  return `${days}d`
}
</script>
