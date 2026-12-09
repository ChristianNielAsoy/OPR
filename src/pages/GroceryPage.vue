<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <div class="text-h5 text-weight-bold col">
        Grocery List
        <span v-if="grocery.items.length > 0" class="text-caption text-grey-6 q-ml-xs">
          ({{ grocery.items.length - tickedCount }} remaining)
        </span>
      </div>
      <q-btn
        v-if="grocery.items.length > 0"
        flat
        round
        dense
        icon="content_copy"
        color="grey-6"
        @click="copyAsText"
      >
        <q-tooltip>Copy as text</q-tooltip>
      </q-btn>
      <q-btn
        v-if="grocery.items.length > 0 && tickedCount < grocery.items.length"
        flat
        no-caps
        icon="done_all"
        color="grey-6"
        label="Tick all"
        @click="tickAll"
      />
      <q-btn
        v-if="tickedCount > 0"
        flat
        no-caps
        icon="remove_done"
        color="grey-6"
        label="Clear ticked"
        @click="grocery.clearTicked()"
      />
      <q-btn
        v-if="grocery.items.length > 0"
        flat
        no-caps
        icon="delete_sweep"
        color="grey-6"
        label="Clear all"
        @click="grocery.clear()"
      />
    </div>

    <!-- Manual add -->
    <div class="row items-center q-gutter-sm q-mb-md">
      <q-input
        v-model="manualItem"
        outlined
        dense
        placeholder="Add item..."
        class="col"
        @keydown.enter="addManual"
      >
        <template #prepend><q-icon name="add_shopping_cart" /></template>
      </q-input>
      <q-btn
        unelevated
        color="primary"
        icon="add"
        :disable="!manualItem.trim()"
        @click="addManual"
      />
    </div>

    <div v-if="grocery.items.length === 0" class="text-center q-mt-xl text-grey-6">
      <q-icon name="shopping_cart" size="64px" />
      <div class="q-mt-sm">Your grocery list is empty.</div>
      <div class="text-body2 q-mt-xs">Missing ingredients are added from recipe pages.</div>
    </div>

    <!-- Grouped by recipe (F40) -->
    <div v-else>
      <div v-for="group in groupedItems" :key="group.recipe" class="q-mb-md">
        <div class="text-caption text-grey-6 text-uppercase q-mb-xs">
          {{ group.recipe }}
        </div>
        <q-card flat bordered>
          <q-list separator>
            <q-item
              v-for="item in group.items"
              :key="item.name"
              :class="grocery.isTicked(item.name) ? 'text-grey-4' : ''"
            >
              <q-item-section side>
                <q-checkbox
                  :model-value="grocery.isTicked(item.name)"
                  color="positive"
                  @update:model-value="grocery.toggle(item.name)"
                />
              </q-item-section>
              <q-item-section>
                <q-item-label
                  :style="grocery.isTicked(item.name) ? 'text-decoration: line-through' : ''"
                >
                  {{ item.name }}
                </q-item-label>
              </q-item-section>
              <q-item-section side>
                <q-btn
                  flat
                  round
                  dense
                  icon="close"
                  color="grey-5"
                  size="sm"
                  @click="grocery.remove(item.name)"
                />
              </q-item-section>
            </q-item>
          </q-list>
        </q-card>
      </div>

      <!-- All done banner -->
      <q-banner
        v-if="tickedCount === grocery.items.length && grocery.items.length > 0"
        class="bg-positive text-white rounded-borders q-mt-sm"
        dense
      >
        <template #avatar><q-icon name="check_circle" /></template>
        All done shopping!
        <template #action>
          <q-btn flat no-caps label="Clear ticked" @click="grocery.clearTicked()" />
        </template>
      </q-banner>

      <!-- Summary -->
      <div v-else class="text-caption text-grey-5 q-mt-sm">
        {{ grocery.items.length - tickedCount }} remaining · {{ tickedCount }} got it
      </div>
    </div>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { useQuasar } from 'quasar'
import { useGroceryStore } from '@/stores/groceryStore'

const $q = useQuasar()
const grocery = useGroceryStore()
const manualItem = ref('')

async function addManual(): Promise<void> {
  const name = manualItem.value.trim()
  if (!name) return
  await grocery.addMany([name], '')
  manualItem.value = ''
}

function tickAll(): void {
  grocery.items.forEach((item) => {
    if (!grocery.isTicked(item.name)) grocery.toggle(item.name)
  })
}

const tickedCount = computed(() => grocery.items.filter((i) => grocery.isTicked(i.name)).length)

const groupedItems = computed(() => {
  const map: Record<string, typeof grocery.items> = {}
  for (const item of grocery.items) {
    const key = item.fromVariant || 'Other'
    if (!map[key]) map[key] = []
    map[key]!.push(item)
  }
  return Object.entries(map).map(([recipe, items]) => ({
    recipe,
    items: [...items].sort((a, b) => {
      const aT = grocery.isTicked(a.name) ? 1 : 0
      const bT = grocery.isTicked(b.name) ? 1 : 0
      return aT - bT
    }),
  }))
})

function copyAsText(): void {
  const lines: string[] = []
  for (const group of groupedItems.value) {
    lines.push(`${group.recipe}:`)
    for (const item of group.items) {
      const done = grocery.isTicked(item.name) ? '✓ ' : '• '
      lines.push(`  ${done}${item.name}`)
    }
    lines.push('')
  }
  void navigator.clipboard.writeText(lines.join('\n').trim()).then(() => {
    $q.notify({ type: 'positive', message: 'Grocery list copied', icon: 'content_copy' })
  })
}
</script>
