<template>
  <q-page class="q-pa-md">
    <!-- Loading -->
    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <!-- Error -->
    <div v-else-if="error" class="text-center q-mt-xl text-negative">
      <q-icon name="error_outline" size="48px" />
      <div class="q-mt-sm">{{ error }}</div>
    </div>

    <template v-else-if="variant">
      <!-- Sibling variant switcher (F07) -->
      <div v-if="siblings.length > 1" class="q-mb-md q-gutter-xs">
        <q-chip
          v-for="s in siblings"
          :key="s.id"
          dense
          clickable
          :color="s.id === variantId ? 'primary' : undefined"
          :outline="s.id !== variantId"
          @click="switchVariant(s.id)"
        >
          {{ s.group_name ?? s.title }}
        </q-chip>
      </div>

      <!-- Dish + variant title -->
      <div class="q-mb-xs text-caption text-grey-6 text-uppercase letter-spacing-wide">
        {{ variant.dish_name }}
      </div>
      <div class="text-h5 text-weight-bold q-mb-xs">{{ variant.title }}</div>

      <!-- Meta row -->
      <div class="row items-center q-gutter-sm q-mb-md text-grey-7">
        <span v-if="variant.group_name">
          <q-icon name="place" size="14px" /> {{ variant.group_name }}
        </span>
        <span v-if="variant.time_mins">
          <q-icon name="schedule" size="14px" /> {{ variant.time_mins }} min
        </span>
        <span v-if="variant.technique">
          <q-icon name="local_fire_department" size="14px" /> {{ variant.technique }}
        </span>
        <q-badge :color="statusColor" class="text-capitalize">{{ variant.status }}</q-badge>
        <q-btn
          flat
          dense
          round
          icon="edit"
          color="grey-6"
          size="sm"
          @click="$router.push(`/variant/${variantId}/edit`)"
        />
      </div>

      <!-- Why it matched card (F05) -->
      <q-card v-if="matchResult" flat bordered class="bg-blue-1 q-mb-md">
        <q-card-section class="q-py-sm">
          <div class="text-caption text-weight-medium text-blue-9">Why it matched</div>
          <div class="text-body2 q-mt-xs">
            Have {{ haveCount }} of {{ totalRequired }} required ingredients
          </div>
          <div v-if="matchResult.missing_names.length > 0" class="q-mt-xs">
            <span class="text-caption text-grey-7">Missing: </span>
            <q-chip
              v-for="name in matchResult.missing_names"
              :key="name"
              dense
              color="negative"
              text-color="white"
              size="sm"
              >{{ name }}</q-chip
            >
          </div>
          <div v-if="matchResult.swap_names.length > 0" class="q-mt-xs">
            <span class="text-caption text-grey-7">Swaps used: </span>
            <q-chip
              v-for="name in matchResult.swap_names"
              :key="name"
              dense
              color="accent"
              text-color="white"
              size="sm"
              >{{ name }}</q-chip
            >
          </div>
        </q-card-section>
      </q-card>

      <!-- Servings stepper (F08) -->
      <div class="row items-center q-mb-md">
        <div class="text-subtitle2 col">Servings</div>
        <div class="row items-center q-gutter-sm">
          <q-btn round flat dense icon="remove" color="primary" @click="decrement" />
          <span class="text-h6" style="min-width: 32px; text-align: center">{{
            targetServings
          }}</span>
          <q-btn round flat dense icon="add" color="primary" @click="increment" />
        </div>
      </div>

      <q-banner
        v-if="outOfLinearRange"
        class="bg-orange-1 text-orange-9 q-mb-md rounded-borders"
        dense
      >
        <template #avatar><q-icon name="info" color="orange" /></template>
        Salt, spices, and cook time may not scale linearly at this ratio.
      </q-banner>

      <!-- Ingredients (F08 + F09) -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Ingredients</div>
      <q-list separator>
        <q-item v-for="ing in scaledIngredients" :key="ing.id" class="q-px-none">
          <q-item-section>
            <q-item-label>
              <span class="text-weight-medium">{{ ing.display }}</span>
              <span :class="appliedSwaps[ing.id] ? 'text-accent text-weight-medium' : ''">
                {{ appliedSwaps[ing.id]?.name ?? ing.name }}
              </span>
              <span v-if="ing.prep_note" class="text-grey-6">, {{ ing.prep_note }}</span>
              <q-badge
                v-if="appliedSwaps[ing.id]"
                color="accent"
                text-color="white"
                class="q-ml-xs"
                size="xs"
                >swap</q-badge
              >
              <q-badge v-if="ing.optional" color="grey-4" text-color="grey-8" class="q-ml-xs"
                >optional</q-badge
              >
            </q-item-label>
            <q-item-label v-if="appliedSwaps[ing.id]" caption>
              <span class="text-grey-6">original: {{ ing.name }}</span>
              <q-btn
                flat
                dense
                size="xs"
                color="primary"
                label="undo"
                class="q-ml-xs"
                @click="undoSwap(ing.id)"
              />
            </q-item-label>
            <q-item-label v-if="ing.warn_linear" caption class="text-orange-8">
              may not scale linearly
            </q-item-label>
          </q-item-section>

          <!-- Swap icon (F09) -->
          <q-item-section v-if="hasSwaps(ing.id)" side>
            <q-btn
              flat
              round
              dense
              icon="swap_horiz"
              :color="appliedSwaps[ing.id] ? 'accent' : 'grey-6'"
              size="sm"
              @click="openSwapDialog(ing.id, ing.name)"
            />
          </q-item-section>
        </q-item>
      </q-list>

      <q-separator class="q-my-md" />

      <!-- Steps -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Steps</div>
      <div v-for="step in variant.steps" :key="step.step_order" class="row q-mb-md">
        <div class="text-h6 text-grey-5 q-mr-md" style="min-width: 28px">{{ step.step_order }}</div>
        <div class="text-body1 col">{{ step.body }}</div>
      </div>

      <!-- Source -->
      <q-separator class="q-my-md" />
      <div class="text-caption text-grey-6">
        Regional attribution is approximate.
        <span v-if="variant.source_url">
          <a :href="variant.source_url" target="_blank" rel="noopener">Source</a>
        </span>
      </div>
    </template>

    <!-- Swap dialog (F09) -->
    <q-dialog v-model="swapDialog.open" position="bottom">
      <q-card style="width: 100%; border-radius: 16px 16px 0 0">
        <q-card-section class="q-pb-sm">
          <div class="text-h6">Swap {{ swapDialog.ingredientName }}</div>
          <div class="text-caption text-grey-6">Choose a substitute</div>
        </q-card-section>
        <q-list separator>
          <q-item
            v-for="opt in swapDialog.options"
            :key="opt.substitute_id"
            clickable
            v-close-popup
            @click="applySwap(swapDialog.ingredientId, opt)"
          >
            <q-item-section>
              <q-item-label class="text-weight-medium">{{ opt.substitute_name }}</q-item-label>
              <q-item-label v-if="opt.effect_note" caption>{{ opt.effect_note }}</q-item-label>
              <q-item-label v-if="opt.ratio && opt.ratio !== 1" caption>
                Use {{ opt.ratio }}x the amount
              </q-item-label>
            </q-item-section>
            <q-item-section side>
              <q-badge :color="qualityColor(opt.quality)" :label="opt.quality" />
            </q-item-section>
          </q-item>
        </q-list>
        <q-card-actions>
          <q-btn flat label="Cancel" v-close-popup class="full-width" />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, reactive, watch, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '@/boot/supabase'
import { useMatchStore } from '@/stores/matchStore'
import { scaleIngredient } from '@/composables/useServingsScaler'
import type { ScalableIngredient, ScaledIngredient } from '@/composables/useServingsScaler'

type FullScaledIngredient = ScaledIngredient & { prep_note: string | null; optional: boolean }

// ── Types ─────────────────────────────────────────────────────────────────────

interface VariantDetail {
  id: string
  title: string
  dish_name: string
  dish_id: string
  group_name: string | null
  base_servings: number
  time_mins: number | null
  technique: string | null
  status: string
  source_url: string | null
  ingredients: (ScalableIngredient & { prep_note: string | null; optional: boolean })[]
  steps: { step_order: number; body: string }[]
}

interface Sibling {
  id: string
  title: string
  group_name: string | null
}

interface SwapOption {
  substitute_id: string
  substitute_name: string
  ratio: number | null
  quality: string
  effect_note: string | null
}

interface AppliedSwap {
  id: string
  name: string
  ratio: number | null
}

// ── Route ─────────────────────────────────────────────────────────────────────

const route = useRoute()
const router = useRouter()
const matchStore = useMatchStore()

const variantId = computed(() => route.params['id'] as string)

// ── State ─────────────────────────────────────────────────────────────────────

const variant = ref<VariantDetail | null>(null)
const siblings = ref<Sibling[]>([])
const loading = ref(true)
const error = ref<string | null>(null)

const swapsMap = reactive<Record<string, SwapOption[]>>({})
const appliedSwaps = reactive<Record<string, AppliedSwap>>({})
const swapDialog = reactive({
  open: false,
  ingredientId: '',
  ingredientName: '',
  options: [] as SwapOption[],
})

// ── Scaling (F08) ─────────────────────────────────────────────────────────────

const targetServings = ref(4)

const multiplier = computed(() =>
  variant.value ? targetServings.value / variant.value.base_servings : 1,
)

const outOfLinearRange = computed(() => multiplier.value < 0.5 || multiplier.value > 2)

function increment(): void {
  targetServings.value++
}
function decrement(): void {
  if (targetServings.value > 1) targetServings.value--
}

// Apply swap before scaling (F09.4)
const scaledIngredients = computed((): FullScaledIngredient[] => {
  if (!variant.value) return []
  return variant.value.ingredients.map((ing) => {
    const swap = appliedSwaps[ing.id]
    const effective =
      swap && swap.ratio != null && ing.qty != null ? { ...ing, qty: ing.qty * swap.ratio } : ing
    return scaleIngredient(
      effective,
      multiplier.value,
      outOfLinearRange.value,
    ) as FullScaledIngredient
  })
})

// ── Match result (F05) ───────────────────────────────────────────────────────

const matchResult = computed(() => matchStore.getByVariantId(variantId.value))
const totalRequired = computed(
  () => variant.value?.ingredients.filter((i) => !i.optional).length ?? 0,
)
const haveCount = computed(() => {
  if (!matchResult.value) return 0
  return totalRequired.value - matchResult.value.missing_count
})

// ── Status color ──────────────────────────────────────────────────────────────

const statusColor = computed(() => {
  switch (variant.value?.status) {
    case 'tested':
      return 'positive'
    case 'sourced':
      return 'info'
    default:
      return 'grey'
  }
})

// ── Sibling switcher (F07) ───────────────────────────────────────────────────

function switchVariant(id: string): void {
  if (id !== variantId.value) void router.replace(`/variant/${id}`)
}

// ── Swap helpers (F09) ───────────────────────────────────────────────────────

function hasSwaps(id: string): boolean {
  return (swapsMap[id]?.length ?? 0) > 0
}

function openSwapDialog(id: string, name: string): void {
  swapDialog.ingredientId = id
  swapDialog.ingredientName = name
  swapDialog.options = swapsMap[id] ?? []
  swapDialog.open = true
}

function applySwap(ingredientId: string, opt: SwapOption): void {
  appliedSwaps[ingredientId] = {
    id: opt.substitute_id,
    name: opt.substitute_name,
    ratio: opt.ratio,
  }
}

function undoSwap(ingredientId: string): void {
  delete appliedSwaps[ingredientId]
}

function qualityColor(q: string): string {
  return q === 'exact' ? 'positive' : q === 'good' ? 'primary' : 'warning'
}

// ── Data loading ──────────────────────────────────────────────────────────────

async function loadVariant(id: string): Promise<void> {
  loading.value = true
  error.value = null
  variant.value = null
  siblings.value = []
  Object.keys(swapsMap).forEach((k) => {
    delete swapsMap[k]
  })
  Object.keys(appliedSwaps).forEach((k) => {
    delete appliedSwaps[k]
  })

  const { data, error: err } = await supabase
    .from('variants')
    .select(
      `
      id, title, base_servings, time_mins, technique, status, source_url,
      dish:dishes!dish_id ( id, name ),
      grp:groups!group_id ( name ),
      variant_ingredients (
        id, qty, unit, prep_note, role, optional, scalable,
        ingredient:ingredient_master!ingredient_id ( id, name )
      ),
      steps ( step_order, body )
    `,
    )
    .eq('id', id)
    .single()

  loading.value = false

  if (err || !data) {
    error.value = err?.message ?? 'Variant not found.'
    return
  }

  const raw = data as Record<string, unknown>
  const dish = raw['dish'] as { id: string; name: string } | null
  const grp = raw['grp'] as { name: string } | null

  type RawVI = {
    id: string
    qty: number | null
    unit: string | null
    prep_note: string | null
    role: string
    optional: boolean
    scalable: boolean
    ingredient: { id: string; name: string } | null
  }
  type RawStep = { step_order: number; body: string }

  const rawIngredients = (raw['variant_ingredients'] as RawVI[]) ?? []
  const rawSteps = (raw['steps'] as RawStep[]) ?? []

  const ingredients = rawIngredients
    .filter((vi) => vi.ingredient !== null)
    .map((vi) => ({
      id: vi.ingredient!.id,
      name: vi.ingredient!.name,
      role: vi.role as ScalableIngredient['role'],
      qty: vi.qty,
      unit: vi.unit,
      scalable: vi.scalable,
      prep_note: vi.prep_note,
      optional: vi.optional,
    }))

  variant.value = {
    id: data.id,
    title: data.title,
    dish_name: dish?.name ?? 'Unknown',
    dish_id: dish?.id ?? '',
    group_name: grp?.name ?? null,
    base_servings: data.base_servings,
    time_mins: data.time_mins,
    technique: data.technique,
    status: data.status,
    source_url: data.source_url,
    ingredients,
    steps: [...rawSteps].sort((a, b) => a.step_order - b.step_order),
  }

  targetServings.value = data.base_servings

  await Promise.all([
    dish?.id ? loadSiblings(dish.id) : Promise.resolve(),
    ingredients.length > 0 ? loadSwaps(ingredients.map((i) => i.id)) : Promise.resolve(),
  ])
}

async function loadSiblings(dishId: string): Promise<void> {
  const { data } = await supabase
    .from('variants')
    .select('id, title, grp:groups!group_id(name)')
    .eq('dish_id', dishId)
    .order('title')

  siblings.value = ((data ?? []) as Record<string, unknown>[]).map((v) => ({
    id: v['id'] as string,
    title: v['title'] as string,
    group_name: (v['grp'] as { name: string } | null)?.name ?? null,
  }))
}

async function loadSwaps(ingredientIds: string[]): Promise<void> {
  const { data } = await supabase
    .from('substitutions')
    .select(
      'ingredient_id, substitute_id, ratio, quality, effect_note, sub:ingredient_master!substitute_id(name)',
    )
    .in('ingredient_id', ingredientIds)
    .in('quality', ['exact', 'good', 'acceptable'])

  for (const row of (data ?? []) as Record<string, unknown>[]) {
    const sub = row['sub'] as { name: string } | null
    if (!sub) continue
    const ingId = row['ingredient_id'] as string
    if (!swapsMap[ingId]) swapsMap[ingId] = []
    swapsMap[ingId]!.push({
      substitute_id: row['substitute_id'] as string,
      substitute_name: sub.name,
      ratio: row['ratio'] as number | null,
      quality: row['quality'] as string,
      effect_note: row['effect_note'] as string | null,
    })
  }
}

// Watch route param — reuses component, re-fetches data (F07.3: no page reload)
watch(variantId, (newId) => {
  if (newId) void loadVariant(newId)
})

onMounted(() => void loadVariant(variantId.value))
</script>
