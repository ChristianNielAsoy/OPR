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
      :loading="loading"
      clearable
      @update:model-value="onSearch"
      @clear="clearSearch"
    >
      <template #prepend>
        <q-icon name="search" />
      </template>
    </q-input>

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
        @click="selectIngredient(item)"
      >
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
    <div v-if="pantry.selected.length > 0" class="q-mt-lg">
      <div class="text-subtitle2 q-mb-sm">Your pantry</div>
      <div class="q-gutter-sm">
        <q-chip
          v-for="ing in pantry.selected"
          :key="ing.id"
          removable
          color="primary"
          text-color="white"
          @remove="pantry.remove(ing.id)"
        >
          {{ ing.name }}
        </q-chip>
      </div>
    </div>

    <!-- Empty state -->
    <div v-else class="q-mt-xl text-center text-grey-6">
      <q-icon name="kitchen" size="64px" />
      <div class="q-mt-sm">Add ingredients to find recipes</div>
    </div>

    <!-- Footer controls -->
    <div class="q-mt-xl">
      <!-- Staples toggle (F04) -->
      <q-item class="q-px-none">
        <q-item-section>
          <q-item-label>Assume common staples</q-item-label>
          <q-item-label caption>
            {{ staplesCaption }}
          </q-item-label>
        </q-item-section>
        <q-item-section side>
          <q-toggle v-model="staplesOn" color="primary" />
        </q-item-section>
      </q-item>

      <!-- Staple chips — editable list (F04.4) -->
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
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useIngredientSearch } from '@/composables/useIngredientSearch'
import { usePantryStore } from '@/stores/pantryStore'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

const router = useRouter()
const pantry = usePantryStore()
const { results, loading, notFound, search, clear } = useIngredientSearch()

const searchQuery = ref('')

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

const visibleResults = computed(() => results.value.filter((r) => !pantry.isSelected(r.id)))

// Load staples list as soon as toggle is on
onMounted(() => void pantry.fetchStaples())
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

function selectIngredient(item: IngredientSearchResult): void {
  pantry.add(item)
  searchQuery.value = ''
  clear()
}

function findRecipes(): void {
  void router.push('/results')
}
</script>
