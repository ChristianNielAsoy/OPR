<template>
  <q-page class="q-pa-md">
    <div class="text-h5 text-weight-bold q-mb-lg">{{ isEdit ? 'Edit Recipe' : 'New Recipe' }}</div>

    <!-- Quick import (F37) — only shown when adding, not editing -->
    <q-expansion-item
      v-if="!isEdit"
      icon="content_paste"
      label="Quick import from text / URL"
      header-class="text-grey-7"
      class="q-mb-lg rounded-borders"
      style="border: 1px solid #e0e0e0"
    >
      <q-card flat>
        <q-card-section>
          <div class="text-caption text-grey-6 q-mb-xs">
            Paste a recipe in plain text. Steps (numbered lines) and source URL are extracted
            automatically. Ingredients still need to be added manually.
          </div>
          <q-input
            v-model="importText"
            outlined
            type="textarea"
            autogrow
            placeholder="Paste recipe text here..."
            class="q-mb-sm"
          />
          <q-btn
            unelevated
            no-caps
            color="primary"
            label="Import"
            :disable="!importText.trim()"
            @click="runImport"
          />
          <div v-if="importRef" class="q-mt-sm">
            <div class="text-caption text-grey-6 q-mb-xs">
              Reference (ingredients not yet added):
            </div>
            <pre
              class="text-body2 bg-grey-2 rounded-borders q-pa-sm"
              style="white-space: pre-wrap; max-height: 200px; overflow-y: auto"
              >{{ importRef }}</pre>
          </div>
        </q-card-section>
      </q-card>
    </q-expansion-item>

    <q-form @submit.prevent="save" ref="formRef">
      <!-- ── Dish ─────────────────────────────────────────────────────────── -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Dish</div>

      <q-input
        v-model="form.dishName"
        outlined
        label="Dish name *"
        hint="e.g. Adobo, Kare-kare, Sinigang"
        :rules="[required]"
        class="q-mb-sm"
      />
      <div class="row q-gutter-sm q-mb-sm">
        <q-select
          v-model="form.dishCategory"
          :options="categoryOptions"
          outlined
          clearable
          label="Category"
          hint="e.g. main dish, soup, rice dish"
          class="col"
          use-input
          new-value-mode="add-unique"
          @new-value="(val, done) => done(val)"
        />
      </div>
      <q-input
        v-model="form.dishDescription"
        outlined
        label="Dish description"
        type="textarea"
        autogrow
        class="q-mb-lg"
      />

      <!-- ── Variant ──────────────────────────────────────────────────────── -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Variant</div>

      <q-input
        v-model="form.title"
        outlined
        label="Variant title *"
        hint="e.g. Tagalog Chicken Adobo"
        :rules="[required]"
        class="q-mb-sm"
      />

      <div class="row q-gutter-sm q-mb-sm">
        <q-select
          v-model="form.groupId"
          :options="groupOptions"
          option-value="id"
          option-label="name"
          emit-value
          map-options
          outlined
          clearable
          label="Ethnic / regional group"
          class="col"
        />
        <q-select
          v-model="form.authenticity"
          :options="authenticityOptions"
          outlined
          label="Authenticity"
          class="col-auto"
          style="min-width: 160px"
        />
      </div>

      <div class="row q-gutter-sm q-mb-sm">
        <q-input
          v-model.number="form.baseServings"
          outlined
          label="Base servings *"
          type="number"
          min="1"
          :rules="[requiredPositive]"
          class="col"
        />
        <q-input
          v-model.number="form.timeMins"
          outlined
          label="Time (min)"
          type="number"
          min="1"
          class="col"
        />
        <q-input
          v-model="form.technique"
          outlined
          label="Technique"
          hint="braise, fry, grill…"
          class="col"
        />
      </div>

      <div class="row q-gutter-sm q-mb-sm">
        <q-input
          v-model="form.flavorTags"
          outlined
          label="Flavor tags"
          hint="Comma-separated: sour, garlicky, rich…"
          class="col"
        />
      </div>

      <div class="row q-gutter-sm q-mb-sm">
        <q-select
          v-model="form.status"
          :options="statusOptions"
          outlined
          label="Status"
          class="col-auto"
          style="min-width: 140px"
        />
        <q-input
          v-model="form.source_url"
          outlined
          label="Source URL"
          class="col"
          hint="Required when status is Sourced"
          :rules="[sourceUrlRule]"
        />
      </div>

      <q-separator class="q-my-lg" />

      <!-- ── Ingredients ─────────────────────────────────────────────────── -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Ingredients</div>

      <!-- Add ingredient search -->
      <q-input
        v-model="ingSearch"
        outlined
        placeholder="Search to add ingredient…"
        :loading="ingLoading"
        clearable
        debounce="250"
        class="q-mb-sm"
        @update:model-value="onIngSearch"
        @clear="ingClear"
      >
        <template #prepend><q-icon name="add" /></template>
      </q-input>

      <q-list v-if="ingResults.length > 0" bordered separator class="q-mb-md rounded-borders">
        <q-item
          v-for="item in ingResults"
          :key="item.id"
          clickable
          :disable="isIngredientAdded(item.id)"
          @click="addIngredient(item)"
        >
          <q-item-section>
            <q-item-label>{{ item.name }}</q-item-label>
            <q-item-label v-if="item.matched_via !== item.name" caption
              >via "{{ item.matched_via }}"</q-item-label
            >
          </q-item-section>
          <q-item-section side>
            <q-icon
              :name="isIngredientAdded(item.id) ? 'check' : 'add'"
              :color="isIngredientAdded(item.id) ? 'positive' : 'primary'"
            />
          </q-item-section>
        </q-item>
      </q-list>

      <!-- Ingredient rows -->
      <div v-if="form.ingredients.length === 0" class="text-grey-5 text-center q-py-md q-mb-md">
        No ingredients yet — search above to add.
      </div>

      <div
        v-for="(ing, idx) in form.ingredients"
        :key="ing._key"
        class="q-mb-sm rounded-borders"
        style="border: 1px solid #e0e0e0; padding: 8px 12px"
      >
        <div class="row items-center q-gutter-xs q-mb-xs">
          <span class="text-weight-medium col">{{ ing.ingredient_name }}</span>
          <q-btn
            flat
            round
            dense
            icon="close"
            color="grey-5"
            size="sm"
            @click="removeIngredient(idx)"
          />
        </div>
        <div class="row q-gutter-xs">
          <q-input
            v-model.number="ing.qty"
            outlined
            dense
            label="Qty"
            type="number"
            min="0"
            step="0.25"
            class="col-2"
            style="min-width: 72px"
          />
          <q-input
            v-model="ing.unit"
            outlined
            dense
            label="Unit"
            class="col-2"
            style="min-width: 72px"
          />
          <q-input v-model="ing.prep_note" outlined dense label="Prep note" class="col" />
          <q-input
            v-model="ing.section"
            outlined
            dense
            label="Section"
            placeholder="marinade, sauce…"
            class="col"
          />
          <q-select
            v-model="ing.role"
            :options="roleOptions"
            outlined
            dense
            label="Role"
            class="col-auto"
            style="min-width: 110px"
          />
        </div>
        <div class="row q-gutter-md q-mt-xs">
          <q-toggle v-model="ing.optional" label="Optional" size="sm" />
          <q-toggle v-model="ing.scalable" label="Scalable" size="sm" />
        </div>
      </div>

      <q-separator class="q-my-lg" />

      <!-- ── Steps ───────────────────────────────────────────────────────── -->
      <div class="text-subtitle1 text-weight-medium q-mb-sm">Steps</div>

      <div v-for="(_, idx) in form.steps" :key="idx" class="row q-gutter-sm q-mb-sm items-start">
        <div class="text-h6 text-grey-4 q-pt-sm" style="min-width: 28px">{{ idx + 1 }}</div>
        <q-input
          v-model="form.steps[idx]"
          outlined
          type="textarea"
          autogrow
          :label="`Step ${idx + 1}`"
          :rules="idx === 0 ? [required] : []"
          class="col"
        />
        <q-btn
          flat
          round
          dense
          icon="close"
          color="grey-5"
          size="sm"
          class="q-mt-sm"
          :disable="form.steps.length === 1"
          @click="removeStep(idx)"
        />
      </div>

      <q-btn
        flat
        label="Add step"
        icon="add"
        color="primary"
        no-caps
        class="q-mb-lg"
        @click="addStep"
      />

      <q-separator class="q-mb-lg" />

      <!-- Save / Delete -->
      <div class="row q-gutter-sm">
        <q-btn
          type="submit"
          :label="isEdit ? 'Save changes' : 'Save recipe'"
          color="primary"
          no-caps
          unelevated
          :loading="saving"
          class="col"
        />
        <q-btn
          v-if="isEdit"
          label="Delete"
          color="negative"
          flat
          no-caps
          :loading="deleting"
          @click="confirmDelete"
        />
      </div>
    </q-form>
  </q-page>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useIngredientSearch } from '@/composables/useIngredientSearch'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

// ── Types ────────────────────────────────────────────────────────────────────

interface IngredientRow {
  _key: string
  ingredient_id: string
  ingredient_name: string
  qty: number | null
  unit: string
  prep_note: string
  section: string
  role: 'main' | 'aromatic' | 'seasoning' | 'garnish'
  optional: boolean
  scalable: boolean
}

interface GroupOption {
  id: string
  name: string
}

// ── Setup ────────────────────────────────────────────────────────────────────

const route = useRoute()
const router = useRouter()
const $q = useQuasar()

const variantId = route.params['id'] as string | undefined
const isEdit = computed(() => !!variantId)

const formRef = ref()
const saving = ref(false)
const deleting = ref(false)

// ── Form state ───────────────────────────────────────────────────────────────

const form = reactive({
  dishId: '' as string,
  dishName: '',
  dishDescription: '',
  dishCategory: null as string | null,
  title: '',
  groupId: null as string | null,
  authenticity: 'traditional' as 'traditional' | 'adapted' | 'mine',
  baseServings: 4,
  timeMins: null as number | null,
  technique: '',
  status: 'draft' as 'draft' | 'sourced' | 'tested',
  source_url: '',
  flavorTags: '',
  ingredients: [] as IngredientRow[],
  steps: [''],
})

// ── Quick import (F37) ───────────────────────────────────────────────────────

const importText = ref('')
const importRef = ref('')

function runImport(): void {
  const text = importText.value.trim()
  if (!text) return

  const lines = text
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean)

  // Extract URL — set as source
  const urlMatch = text.match(/https?:\/\/\S+/)
  if (urlMatch) {
    form.source_url = urlMatch[0]
    form.status = 'sourced'
  } else {
    form.status = 'draft'
  }

  // Dish name: first non-URL, non-trivially-short line
  const title = lines.find((l) => !l.match(/^https?:\/\//) && l.length > 3)
  if (title && !form.dishName) form.dishName = title

  // Steps: lines starting with a number + period/paren
  const stepLines = lines.filter((l) => /^\d+[.)]\s+\S/.test(l))
  if (stepLines.length > 0) {
    form.steps = stepLines.map((l) => l.replace(/^\d+[.)]\s+/, ''))
  }

  // Store remaining text as reference for manual ingredient entry
  const stepSet = new Set(stepLines)
  importRef.value = lines.filter((l) => !stepSet.has(l) && l !== title).join('\n')
}

// ── Options ──────────────────────────────────────────────────────────────────

const groupOptions = ref<GroupOption[]>([])
const categoryOptions = ref<string[]>([
  'main dish',
  'soup',
  'rice dish',
  'noodle dish',
  'appetizer',
  'side dish',
  'salad',
  'dessert',
  'snack',
  'breakfast',
  'condiment',
  'drink',
])
const roleOptions = ['main', 'aromatic', 'seasoning', 'garnish']
const authenticityOptions = ['traditional', 'adapted', 'mine']
const statusOptions = ['draft', 'sourced', 'tested']

// ── Validation ───────────────────────────────────────────────────────────────

const required = (v: unknown) => !!v || 'Required'
const requiredPositive = (v: unknown) => Number(v) >= 1 || 'Must be >= 1'
const sourceUrlRule = (v: string) =>
  form.status !== 'sourced' || !!v.trim() || 'Source URL is required for Sourced status'

// ── Ingredient search ────────────────────────────────────────────────────────

const ingSearch = ref('')
const {
  results: ingResults,
  loading: ingLoading,
  search: ingSearchFn,
  clear: ingClear,
} = useIngredientSearch()

async function onIngSearch(val: string | number | null): Promise<void> {
  const q = String(val ?? '').trim()
  if (q.length < 2) {
    ingClear()
    return
  }
  await ingSearchFn(q)
}

function isIngredientAdded(id: string): boolean {
  return form.ingredients.some((i) => i.ingredient_id === id)
}

function addIngredient(item: IngredientSearchResult): void {
  form.ingredients.push({
    _key: crypto.randomUUID(),
    ingredient_id: item.id,
    ingredient_name: item.name,
    qty: null,
    unit: '',
    prep_note: '',
    section: '',
    role: 'main',
    optional: false,
    scalable: true,
  })
  ingSearch.value = ''
  ingClear()
}

function removeIngredient(idx: number): void {
  form.ingredients.splice(idx, 1)
}

// ── Steps ────────────────────────────────────────────────────────────────────

function addStep(): void {
  form.steps.push('')
}

function removeStep(idx: number): void {
  form.steps.splice(idx, 1)
}

// ── Load groups ──────────────────────────────────────────────────────────────

onMounted(async () => {
  const [groupsRes, catsRes] = await Promise.all([
    supabase.from('groups').select('id, name').order('name'),
    supabase.from('dishes').select('category').not('category', 'is', null),
  ])

  groupOptions.value = (groupsRes.data ?? []) as GroupOption[]

  const dbCats = [
    ...new Set(
      ((catsRes.data ?? []) as { category: string | null }[])
        .map((r) => r.category)
        .filter(Boolean) as string[],
    ),
  ]
  const merged = [...new Set([...categoryOptions.value, ...dbCats])].sort()
  categoryOptions.value = merged

  if (isEdit.value && variantId) {
    await loadVariant(variantId)
  } else {
    // Pre-fill group from query param (e.g. /add?group=<id>)
    const queryGroup = route.query['group'] as string | undefined
    if (queryGroup) form.groupId = queryGroup
  }
})

// ── Load for edit ────────────────────────────────────────────────────────────

async function loadVariant(id: string): Promise<void> {
  const { data, error } = await supabase
    .from('variants')
    .select(
      `
      id, title, base_servings, time_mins, technique, authenticity, status, source_url, flavor_tags,
      dish:dishes!dish_id ( id, name, description, category ),
      group_id,
      variant_ingredients (
        id, qty, unit, prep_note, section, role, optional, scalable,
        ingredient:ingredient_master!ingredient_id ( id, name )
      ),
      steps ( step_order, body )
    `,
    )
    .eq('id', id)
    .single()

  if (error || !data) return

  const raw = data as Record<string, unknown>
  const dish = raw['dish'] as {
    id: string
    name: string
    description: string | null
    category: string | null
  } | null

  form.dishId = dish?.id ?? ''
  form.dishName = dish?.name ?? ''
  form.dishDescription = dish?.description ?? ''
  form.dishCategory = dish?.category ?? null
  form.title = data.title
  form.groupId = (data.group_id as string | null) ?? null
  form.authenticity = (data.authenticity as 'traditional' | 'adapted' | 'mine') ?? 'traditional'
  form.baseServings = data.base_servings
  form.timeMins = data.time_mins
  form.technique = data.technique ?? ''
  form.status = (data.status as 'draft' | 'sourced' | 'tested') ?? 'draft'
  form.source_url = (data.source_url as string | null) ?? ''
  form.flavorTags = (data.flavor_tags as string | null) ?? ''

  type RawVI = {
    id: string
    qty: number | null
    unit: string | null
    prep_note: string | null
    section: string | null
    role: string
    optional: boolean
    scalable: boolean
    ingredient: { id: string; name: string } | null
  }
  form.ingredients = ((raw['variant_ingredients'] as RawVI[]) ?? [])
    .filter((vi) => vi.ingredient !== null)
    .map((vi) => ({
      _key: vi.id,
      ingredient_id: vi.ingredient!.id,
      ingredient_name: vi.ingredient!.name,
      qty: vi.qty,
      unit: vi.unit ?? '',
      prep_note: vi.prep_note ?? '',
      section: vi.section ?? '',
      role: vi.role as IngredientRow['role'],
      optional: vi.optional,
      scalable: vi.scalable,
    }))

  type RawStep = { step_order: number; body: string }
  const rawSteps = [...((raw['steps'] as RawStep[]) ?? [])].sort(
    (a, b) => a.step_order - b.step_order,
  )
  form.steps = rawSteps.length > 0 ? rawSteps.map((s) => s.body) : ['']
}

// ── Save ─────────────────────────────────────────────────────────────────────

async function save(): Promise<void> {
  const valid = await formRef.value.validate()
  if (!valid) return

  saving.value = true
  try {
    // 1. Upsert dish
    let dishId = form.dishId
    if (!dishId) {
      // Check if dish with this name already exists
      const { data: existing } = await supabase
        .from('dishes')
        .select('id')
        .ilike('name', form.dishName.trim())
        .maybeSingle()

      if (existing) {
        dishId = existing.id
      } else {
        const { data: newDish, error: dishErr } = await supabase
          .from('dishes')
          .insert({
            name: form.dishName.trim(),
            description: form.dishDescription.trim() || null,
            category: form.dishCategory ?? null,
          })
          .select('id')
          .single()
        if (dishErr || !newDish) throw dishErr ?? new Error('Failed to create dish')
        dishId = newDish.id
      }
    } else {
      // Update description and category if editing
      await supabase
        .from('dishes')
        .update({
          description: form.dishDescription.trim() || null,
          category: form.dishCategory ?? null,
        })
        .eq('id', dishId)
    }

    // 2. Upsert variant
    const variantPayload = {
      dish_id: dishId,
      title: form.title.trim(),
      group_id: form.groupId ?? null,
      authenticity: form.authenticity,
      base_servings: form.baseServings,
      time_mins: form.timeMins ?? null,
      technique: form.technique.trim() || null,
      status: form.status,
      source_url: form.source_url.trim() || null,
      flavor_tags: form.flavorTags.trim() || null,
    }

    let savedVariantId: string
    if (isEdit.value && variantId) {
      const { error } = await supabase.from('variants').update(variantPayload).eq('id', variantId)
      if (error) throw error
      savedVariantId = variantId
    } else {
      const { data, error } = await supabase
        .from('variants')
        .insert(variantPayload)
        .select('id')
        .single()
      if (error || !data) throw error ?? new Error('Failed to create variant')
      savedVariantId = data.id
    }

    // 3. Replace ingredients (delete all, re-insert)
    await supabase.from('variant_ingredients').delete().eq('variant_id', savedVariantId)
    if (form.ingredients.length > 0) {
      const { error } = await supabase.from('variant_ingredients').insert(
        form.ingredients.map((ing) => ({
          variant_id: savedVariantId,
          ingredient_id: ing.ingredient_id,
          qty: ing.qty ?? null,
          unit: ing.unit.trim() || null,
          prep_note: ing.prep_note.trim() || null,
          section: ing.section.trim() || null,
          role: ing.role,
          optional: ing.optional,
          scalable: ing.scalable,
        })),
      )
      if (error) throw error
    }

    // 4. Replace steps
    await supabase.from('steps').delete().eq('variant_id', savedVariantId)
    const nonEmptySteps = form.steps.map((s) => s.trim()).filter(Boolean)
    if (nonEmptySteps.length > 0) {
      const { error } = await supabase.from('steps').insert(
        nonEmptySteps.map((body, i) => ({
          variant_id: savedVariantId,
          step_order: i + 1,
          body,
        })),
      )
      if (error) throw error
    }

    $q.notify({ type: 'positive', message: isEdit.value ? 'Recipe updated.' : 'Recipe saved.' })
    void router.push(`/variant/${savedVariantId}`)
  } catch (err) {
    const msg = err instanceof Error ? err.message : String(err)
    $q.notify({ type: 'negative', message: `Save failed: ${msg}` })
  } finally {
    saving.value = false
  }
}

// ── Delete ───────────────────────────────────────────────────────────────────

function confirmDelete(): void {
  $q.dialog({
    title: 'Delete recipe?',
    message: `"${form.title}" will be permanently deleted.`,
    cancel: true,
    ok: { label: 'Delete', color: 'negative', flat: true },
  }).onOk(() => void deleteVariant())
}

async function deleteVariant(): Promise<void> {
  if (!variantId) return
  deleting.value = true
  try {
    await supabase.from('variant_ingredients').delete().eq('variant_id', variantId)
    await supabase.from('steps').delete().eq('variant_id', variantId)
    const { error } = await supabase.from('variants').delete().eq('id', variantId)
    if (error) throw error
    $q.notify({ type: 'positive', message: 'Recipe deleted.' })
    void router.push('/')
  } catch (err) {
    const msg = err instanceof Error ? err.message : String(err)
    $q.notify({ type: 'negative', message: `Delete failed: ${msg}` })
  } finally {
    deleting.value = false
  }
}
</script>
