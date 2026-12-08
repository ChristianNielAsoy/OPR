<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <q-btn flat round dense icon="chevron_left" color="grey-6" @click="planner.prevWeek()" />
      <div class="text-h6 text-weight-bold col text-center">
        {{ planner.weekRange }}
        <div class="text-caption text-grey-6 text-weight-regular">
          {{ planner.week }}
          <q-badge v-if="planner.isCurrentWeek" color="primary" class="q-ml-xs">This week</q-badge>
        </div>
      </div>
      <q-btn flat round dense icon="chevron_right" color="grey-6" @click="planner.nextWeek()" />
    </div>
    <div class="row justify-between items-center q-mb-sm">
      <q-btn
        v-if="!planner.isCurrentWeek"
        flat
        no-caps
        dense
        size="sm"
        icon="today"
        color="primary"
        label="Go to current week"
        @click="planner.goToCurrentWeek()"
      />
      <q-space v-else />
      <q-btn
        v-if="planner.totalMeals > 0"
        flat
        no-caps
        dense
        size="sm"
        icon="delete_sweep"
        color="grey-6"
        label="Clear week"
        @click="planner.clearAll()"
      />
    </div>

    <!-- Day rows -->
    <div v-for="(label, day) in weekDates" :key="day" class="q-mb-md">
      <div class="row items-center q-mb-xs">
        <div
          class="text-subtitle2 col text-weight-medium"
          :class="day === todayIndex ? 'text-primary' : ''"
        >
          {{ label }}
          <q-badge v-if="day === todayIndex" color="primary" class="q-ml-xs">Today</q-badge>
        </div>
        <q-btn
          v-if="planner.getMeals(day).length > 0"
          flat
          round
          dense
          icon="clear_all"
          color="grey-5"
          size="sm"
          @click="planner.clearDay(day)"
        />
      </div>

      <!-- Planned meals -->
      <div v-if="planner.getMeals(day).length > 0" class="q-gutter-xs q-mb-xs">
        <q-card
          v-for="(meal, idx) in planner.getMeals(day)"
          :key="meal.variant_id + idx"
          flat
          bordered
          class="q-mb-xs"
        >
          <q-card-section class="q-py-xs q-px-sm">
            <div class="row items-center no-wrap">
              <div class="col" @click="$router.push(`/variant/${meal.variant_id}`)">
                <div class="text-weight-medium text-body2 cursor-pointer">{{ meal.dish_name }}</div>
                <div class="text-caption text-grey-6">{{ meal.variant_title }}</div>
              </div>
              <q-btn
                flat
                round
                dense
                icon="close"
                color="grey-5"
                size="sm"
                @click="planner.removeMeal(day, idx)"
              />
            </div>
          </q-card-section>
        </q-card>
      </div>

      <!-- Add meal button -->
      <q-btn
        flat
        no-caps
        dense
        icon="add"
        color="primary"
        label="Add meal"
        size="sm"
        @click="openPicker(day)"
      />
    </div>

    <!-- Weekly grocery shortcut -->
    <q-separator class="q-my-lg" />
    <div class="text-subtitle2 q-mb-sm">Week at a glance</div>
    <div v-if="planner.totalMeals === 0" class="text-grey-6 text-body2">
      No meals planned yet. Add a recipe to any day above.
    </div>
    <template v-else>
      <div v-for="(label, day) in weekDates" :key="'s' + day" class="row items-start q-mb-xs">
        <div
          v-if="planner.getMeals(day).length > 0"
          class="text-caption text-grey-6 q-mr-sm"
          style="min-width: 48px"
        >
          {{ label }}
        </div>
        <div v-if="planner.getMeals(day).length > 0" class="col">
          <span
            v-for="(meal, idx) in planner.getMeals(day)"
            :key="'g' + idx"
            class="text-body2 q-mr-sm"
          >
            {{ meal.dish_name }}
            <span class="text-caption text-grey-6">({{ meal.variant_title }})</span>
          </span>
        </div>
      </div>

      <!-- Grocery list generator -->
      <div class="q-mt-md">
        <q-btn
          v-if="planner.totalMeals > 0"
          unelevated
          no-caps
          icon="add_shopping_cart"
          color="primary"
          label="Add week's ingredients to grocery"
          :loading="groceryLoading"
          @click="addWeekToGrocery"
        />
      </div>
    </template>

    <!-- Recipe picker dialog -->
    <q-dialog v-model="pickerOpen" position="bottom">
      <q-card style="min-width: 320px; max-width: 500px; width: 100%; max-height: 70vh">
        <q-card-section class="q-pb-xs">
          <div class="text-subtitle1 text-weight-medium">
            Add meal for {{ pickerDay !== null ? weekDates[pickerDay] : '' }}
          </div>
        </q-card-section>
        <q-card-section class="q-pt-xs">
          <q-input
            v-model="pickerSearch"
            outlined
            dense
            placeholder="Search recipes..."
            :loading="pickerLoading"
            clearable
            debounce="300"
            autofocus
            @update:model-value="onPickerSearch"
            @clear="pickerResults = []"
          >
            <template #prepend><q-icon name="search" /></template>
          </q-input>
        </q-card-section>
        <q-scroll-area style="height: 320px">
          <!-- Search results -->
          <q-list v-if="pickerSearch.length >= 2" separator>
            <q-item
              v-for="item in pickerResults"
              :key="item.variant_id"
              clickable
              @click="pickMeal(item)"
            >
              <q-item-section>
                <q-item-label class="text-weight-medium">{{ item.dish_name }}</q-item-label>
                <q-item-label caption>{{ item.variant_title }}</q-item-label>
              </q-item-section>
              <q-item-section v-if="item.group_name" side>
                <span class="text-caption text-grey-6">{{ item.group_name }}</span>
              </q-item-section>
            </q-item>
            <q-item v-if="pickerResults.length === 0 && !pickerLoading">
              <q-item-section class="text-grey-6 text-body2 text-center">
                No results for "{{ pickerSearch }}"
              </q-item-section>
            </q-item>
          </q-list>

          <!-- Recent cooks shown when idle -->
          <template v-else>
            <div
              v-if="recentVariants.length > 0"
              class="text-caption text-grey-5 q-px-md q-pt-sm q-pb-xs"
            >
              Recently cooked
            </div>
            <q-list separator>
              <q-item
                v-for="item in recentVariants"
                :key="item.variant_id"
                clickable
                @click="pickMeal(item)"
              >
                <q-item-section>
                  <q-item-label class="text-weight-medium">{{ item.dish_name }}</q-item-label>
                  <q-item-label caption>{{ item.variant_title }}</q-item-label>
                </q-item-section>
                <q-item-section v-if="item.group_name" side>
                  <span class="text-caption text-grey-6">{{ item.group_name }}</span>
                </q-item-section>
              </q-item>
              <q-item v-if="recentVariants.length === 0 && !pickerLoading">
                <q-item-section class="text-grey-6 text-body2 text-center">
                  Type to search recipes
                </q-item-section>
              </q-item>
            </q-list>
          </template>
        </q-scroll-area>
        <q-card-actions align="right">
          <q-btn flat no-caps label="Cancel" color="grey-6" @click="pickerOpen = false" />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { usePlannerStore } from '@/stores/plannerStore'
import { useVariantSearch } from '@/composables/useVariantSearch'
import { useGroceryStore } from '@/stores/groceryStore'
import { supabase } from '@/boot/supabase'
import type { VariantSearchResult } from '@/composables/useVariantSearch'

const router = useRouter()
const planner = usePlannerStore()
const grocery = useGroceryStore()

// 0=Mon…6=Sun matching planner day index
const todayIndex = computed(() => (new Date().getDay() + 6) % 7)

// Compute actual dates for each day of the week
const weekDates = computed(() => {
  const [yearStr, wStr] = planner.week.split('-W')
  if (!yearStr || !wStr) return planner.dayLabels
  const y = parseInt(yearStr, 10)
  const w = parseInt(wStr, 10)
  const jan4 = new Date(y, 0, 4)
  const startOfWeek1 = new Date(jan4)
  startOfWeek1.setDate(jan4.getDate() - ((jan4.getDay() + 6) % 7))
  const monday = new Date(startOfWeek1)
  monday.setDate(startOfWeek1.getDate() + (w - 1) * 7)
  return planner.dayLabels.map((label, i) => {
    const d = new Date(monday)
    d.setDate(monday.getDate() + i)
    return `${label} ${d.getDate()}`
  })
})
const { results, loading: pickerLoading, search, clear } = useVariantSearch()
const groceryLoading = ref(false)

// ── Recipe picker ─────────────────────────────────────────────────────────────

const pickerOpen = ref(false)
const pickerDay = ref<number | null>(null)
const pickerSearch = ref('')
const pickerResults = ref<VariantSearchResult[]>([])
const recentVariants = ref<VariantSearchResult[]>([])
let recentLoaded = false

async function loadRecentVariants(): Promise<void> {
  if (recentLoaded) return
  const { data } = await supabase
    .from('cooked_log')
    .select(
      `variant_id,
       variant:variants!variant_id(
         title,
         dish:dishes!dish_id(name),
         grp:groups!group_id(name)
       )`,
    )
    .order('cooked_on', { ascending: false })
    .limit(20)

  const seen = new Set<string>()
  const rows: VariantSearchResult[] = []
  for (const row of (data ?? []) as any[]) {
    const vid = row.variant_id as string
    if (seen.has(vid)) continue
    seen.add(vid)
    rows.push({
      variant_id: vid,
      variant_title: (row.variant as { title: string } | null)?.title ?? '',
      dish_name: (row.variant?.dish as { name: string } | null)?.name ?? '',
      group_name: (row.variant?.grp as { name: string } | null)?.name ?? null,
      status: '',
      result_type: 'dish',
    })
    if (rows.length >= 10) break
  }
  recentVariants.value = rows
  recentLoaded = true
}

function openPicker(day: number): void {
  pickerDay.value = day
  pickerSearch.value = ''
  pickerResults.value = []
  pickerOpen.value = true
  void loadRecentVariants()
}

async function onPickerSearch(value: string | number | null): Promise<void> {
  const q = String(value ?? '').trim()
  if (q.length < 2) {
    pickerResults.value = []
    clear()
    return
  }
  await search(q)
  pickerResults.value = results.value
}

function pickMeal(item: VariantSearchResult): void {
  if (pickerDay.value === null) return
  planner.addMeal(pickerDay.value, {
    variant_id: item.variant_id,
    dish_name: item.dish_name,
    variant_title: item.variant_title,
  })
  pickerOpen.value = false
}

// ── Grocery from weekly plan ───────────────────────────────────────────────────

async function addWeekToGrocery(): Promise<void> {
  const ids = planner.allVariantIds
  if (!ids.length) return
  groceryLoading.value = true

  const { data } = await supabase
    .from('variant_ingredients')
    .select('variant_id, ingredient:ingredient_master!ingredient_id(name)')
    .in('variant_id', ids)
    .eq('optional', false)

  const byVariant: Record<string, string[]> = {}
  for (const row of (data ?? []) as any[]) {
    const name = (row.ingredient as { name: string } | null)?.name
    if (!name) continue
    if (!byVariant[row.variant_id as string]) byVariant[row.variant_id as string] = []
    byVariant[row.variant_id as string]!.push(name)
  }

  // Map variant_id → variant_title for labeling
  const allMeals = Object.values(planner.plan).flat()
  const titleById: Record<string, string> = {}
  for (const m of allMeals) titleById[m.variant_id] = m.variant_title

  for (const [vid, names] of Object.entries(byVariant)) {
    grocery.addMany(names, titleById[vid] ?? '')
  }

  groceryLoading.value = false
  void router.push('/grocery')
}
</script>
