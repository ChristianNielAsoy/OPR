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
      <div class="q-mb-xs text-caption text-grey-6 text-uppercase">{{ variant.dish_name }}</div>
      <div class="text-h5 text-weight-bold q-mb-xs">{{ variant.title }}</div>

      <!-- Meta row -->
      <div class="row items-center q-gutter-sm q-mb-xs text-grey-7">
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
        <!-- Favorite toggle (F31) -->
        <q-btn
          flat
          dense
          round
          :icon="isFav ? 'favorite' : 'favorite_border'"
          :color="isFav ? 'negative' : 'grey-5'"
          size="sm"
          @click="void toggleFav(variantId)"
        />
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

      <!-- Source URL -->
      <div v-if="variant.source_url" class="text-caption text-grey-6 q-mb-sm">
        Source:
        <a :href="variant.source_url" target="_blank" rel="noopener" class="text-primary">
          {{ variant.source_url }}
        </a>
      </div>

      <!-- Personal note (F32) — shown prominently -->
      <q-card
        v-if="noteBody"
        flat
        bordered
        class="bg-yellow-1 q-mb-md cursor-pointer"
        @click="openNoteDialog"
      >
        <q-card-section class="q-py-sm">
          <div class="row items-start no-wrap">
            <q-icon name="sticky_note_2" color="warning" class="q-mr-xs q-mt-xs" />
            <div class="text-body2 col">{{ noteBody }}</div>
            <q-icon name="edit" size="14px" color="grey-5" class="q-mt-xs" />
          </div>
        </q-card-section>
      </q-card>

      <!-- Why it matched (F05) -->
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

      <!-- Last cooked (F33) -->
      <div v-if="lastCook" class="text-caption text-grey-6 q-mb-md row items-center q-gutter-xs">
        <q-icon name="restaurant" size="14px" />
        <span>Last cooked {{ lastCook.cooked_on }}</span>
        <span v-if="lastCook.rating">
          <q-rating :model-value="lastCook.rating" size="xs" color="warning" readonly />
        </span>
        <span v-if="lastCook.note" class="text-italic">"{{ lastCook.note }}"</span>
      </div>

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

      <!-- Ingredients (F08 + F09 + F28 prep checklist) -->
      <div class="row items-center q-mb-sm">
        <div class="text-subtitle1 text-weight-medium col">Ingredients</div>
        <q-btn
          v-if="anyPrepped"
          flat
          dense
          no-caps
          size="sm"
          color="grey-5"
          label="Reset"
          @click="preppedIds = []"
        />
      </div>
      <q-list separator>
        <q-item v-for="ing in scaledIngredients" :key="ing.id" class="q-px-none">
          <!-- Prep checkbox (F28) -->
          <q-item-section side top>
            <q-checkbox
              :model-value="preppedIds.includes(ing.id)"
              color="positive"
              dense
              @update:model-value="togglePrepped(ing.id)"
            />
          </q-item-section>

          <q-item-section :class="preppedIds.includes(ing.id) ? 'text-grey-4' : ''">
            <q-item-label
              :style="preppedIds.includes(ing.id) ? 'text-decoration: line-through' : ''"
            >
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
            <!-- Where to find it (F27) -->
            <q-item-label v-if="ing.where_to_find" caption class="text-grey-5">
              <q-icon name="store" size="12px" /> {{ ing.where_to_find }}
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

      <!-- Add missing to grocery list (F29) -->
      <q-btn
        v-if="matchResult && matchResult.missing_names.length > 0"
        flat
        no-caps
        icon="add_shopping_cart"
        color="grey-7"
        label="Add missing to grocery list"
        class="q-mt-sm full-width"
        @click="addMissingToGrocery"
      />

      <q-separator class="q-my-md" />

      <!-- Steps -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Steps</div>
      <div v-for="step in variant.steps" :key="step.step_order" class="row q-mb-md">
        <div class="text-h6 text-grey-5 q-mr-md" style="min-width: 28px">{{ step.step_order }}</div>
        <div class="text-body1 col">{{ step.body }}</div>
      </div>

      <!-- Action row -->
      <q-separator class="q-my-md" />
      <div class="row q-gutter-sm">
        <q-btn
          flat
          no-caps
          icon="restaurant"
          color="primary"
          label="Log a cook"
          class="col"
          @click="openLogDialog"
        />
        <q-btn
          flat
          no-caps
          :icon="noteBody ? 'edit_note' : 'note_add'"
          color="grey-7"
          :label="noteBody ? 'Edit note' : 'Add note'"
          class="col"
          @click="openNoteDialog"
        />
        <q-btn flat no-caps icon="download" color="grey-7" label="Export" @click="exportJson" />
      </div>

      <!-- Attribution (F25) -->
      <div class="text-caption text-grey-5 q-mt-md">
        Regional attribution is approximate where cultures overlap.
      </div>
    </template>

    <!-- ── Dialogs ─────────────────────────────────────────────────────────── -->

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

    <!-- Log cook dialog (F33) -->
    <q-dialog v-model="logDialog.open" position="bottom">
      <q-card style="width: 100%; max-width: 480px">
        <q-card-section>
          <div class="text-h6">Log a cook</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <q-input
            v-model="logDialog.date"
            outlined
            dense
            label="Date"
            type="date"
            class="q-mb-sm"
          />
          <div class="q-mb-sm">
            <div class="text-caption text-grey-6 q-mb-xs">Rating (optional)</div>
            <q-rating v-model="logDialog.rating" size="sm" color="warning" :max="5" />
          </div>
          <q-input
            v-model="logDialog.note"
            outlined
            dense
            label="Note (optional)"
            type="textarea"
            autogrow
          />
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat label="Cancel" v-close-popup />
          <q-btn flat label="Save" color="primary" @click="void saveLog()" />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Notes dialog (F32) -->
    <q-dialog v-model="noteDialog.open" position="bottom">
      <q-card style="width: 100%; max-width: 480px">
        <q-card-section>
          <div class="text-h6">Your note</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <q-input
            v-model="noteDialog.text"
            outlined
            type="textarea"
            autogrow
            label="Note"
            hint="Shown at the top next time you open this recipe"
          />
        </q-card-section>
        <q-card-actions>
          <q-btn
            v-if="noteId"
            flat
            label="Delete"
            color="negative"
            @click="void deleteNoteAndClose()"
          />
          <q-space />
          <q-btn flat label="Cancel" v-close-popup />
          <q-btn flat label="Save" color="primary" @click="void saveNoteAndClose()" />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, reactive, watch, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useMatchStore } from '@/stores/matchStore'
import { useGroceryStore } from '@/stores/groceryStore'
import { useFavorites } from '@/composables/useFavorites'
import { useCookedLog } from '@/composables/useCookedLog'
import { useVariantNotes } from '@/composables/useVariantNotes'
import { scaleIngredient } from '@/composables/useServingsScaler'
import type { ScalableIngredient, ScaledIngredient } from '@/composables/useServingsScaler'

type FullScaledIngredient = ScaledIngredient & {
  prep_note: string | null
  optional: boolean
  where_to_find: string | null
}

// ── Types ─────────────────────────────────────────────────────────────────────

interface VariantIngredient extends ScalableIngredient {
  prep_note: string | null
  optional: boolean
  where_to_find: string | null
}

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
  ingredients: VariantIngredient[]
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

// ── Setup ─────────────────────────────────────────────────────────────────────

const $q = useQuasar()
const route = useRoute()
const router = useRouter()
const matchStore = useMatchStore()
const grocery = useGroceryStore()

const { isFav, fetchFav, toggleFav } = useFavorites()
const { lastCook, fetchLastCook, logCook } = useCookedLog()
const { noteBody, noteId, fetchNote, saveNote, deleteNote } = useVariantNotes()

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

// Prep checklist (F28) — resets on variant load
const preppedIds = ref<string[]>([])
const anyPrepped = computed(() => preppedIds.value.length > 0)

function togglePrepped(id: string): void {
  const idx = preppedIds.value.indexOf(id)
  if (idx === -1) preppedIds.value.push(id)
  else preppedIds.value.splice(idx, 1)
}

// Log cook dialog (F33)
const logDialog = reactive({
  open: false,
  date: new Date().toISOString().slice(0, 10),
  rating: 0,
  note: '',
})

// Notes dialog (F32)
const noteDialog = reactive({ open: false, text: '' })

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

const scaledIngredients = computed((): FullScaledIngredient[] => {
  if (!variant.value) return []
  return variant.value.ingredients.map((ing) => {
    const swap = appliedSwaps[ing.id]
    const effective =
      swap && swap.ratio != null && ing.qty != null ? { ...ing, qty: ing.qty * swap.ratio } : ing
    return {
      ...(scaleIngredient(effective, multiplier.value, outOfLinearRange.value) as ScaledIngredient),
      prep_note: ing.prep_note,
      optional: ing.optional,
      where_to_find: ing.where_to_find,
    }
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

// ── Grocery list (F29) ───────────────────────────────────────────────────────

function addMissingToGrocery(): void {
  if (!matchResult.value || !variant.value) return
  grocery.addMany(matchResult.value.missing_names, variant.value.title)
  $q.notify({ type: 'positive', message: 'Added to grocery list', icon: 'add_shopping_cart' })
}

// ── Cooked log actions (F33) ─────────────────────────────────────────────────

function openLogDialog(): void {
  logDialog.date = new Date().toISOString().slice(0, 10)
  logDialog.rating = 0
  logDialog.note = ''
  logDialog.open = true
}

async function saveLog(): Promise<void> {
  const ok = await logCook(
    variantId.value,
    logDialog.date,
    logDialog.rating || null,
    logDialog.note,
  )
  if (ok) {
    logDialog.open = false
    $q.notify({ type: 'positive', message: 'Cook logged!' })
  }
}

// ── Notes actions (F32) ──────────────────────────────────────────────────────

function openNoteDialog(): void {
  noteDialog.text = noteBody.value ?? ''
  noteDialog.open = true
}

async function saveNoteAndClose(): Promise<void> {
  if (!noteDialog.text.trim()) return
  await saveNote(variantId.value, noteDialog.text.trim())
  noteDialog.open = false
}

async function deleteNoteAndClose(): Promise<void> {
  await deleteNote()
  noteDialog.open = false
}

// ── JSON export (F36) ────────────────────────────────────────────────────────

function exportJson(): void {
  if (!variant.value) return
  const blob = new Blob([JSON.stringify(variant.value, null, 2)], { type: 'application/json' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `${variant.value.title.replace(/\s+/g, '_')}.json`
  a.click()
  URL.revokeObjectURL(url)
}

// ── Data loading ──────────────────────────────────────────────────────────────

async function loadVariant(id: string): Promise<void> {
  loading.value = true
  error.value = null
  variant.value = null
  siblings.value = []
  preppedIds.value = []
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
        ingredient:ingredient_master!ingredient_id ( id, name, where_to_find )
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
    ingredient: { id: string; name: string; where_to_find: string | null } | null
  }
  type RawStep = { step_order: number; body: string }

  const rawIngredients = (raw['variant_ingredients'] as RawVI[]) ?? []

  const ingredients: VariantIngredient[] = rawIngredients
    .filter((vi) => vi.ingredient !== null)
    .map((vi) => ({
      id: vi.ingredient!.id,
      name: vi.ingredient!.name,
      where_to_find: vi.ingredient!.where_to_find,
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
    steps: [...((raw['steps'] as RawStep[]) ?? [])].sort((a, b) => a.step_order - b.step_order),
  }

  targetServings.value = data.base_servings

  await Promise.all([
    dish?.id ? loadSiblings(dish.id) : Promise.resolve(),
    ingredients.length > 0 ? loadSwaps(ingredients.map((i) => i.id)) : Promise.resolve(),
    fetchFav(id),
    fetchLastCook(id),
    fetchNote(id),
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

watch(variantId, (newId) => {
  if (newId) void loadVariant(newId)
})
onMounted(() => void loadVariant(variantId.value))
</script>
