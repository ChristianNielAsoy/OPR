<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <div class="text-h5 text-weight-bold col">Grocery List</div>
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

      <!-- Summary -->
      <div class="text-caption text-grey-5 q-mt-sm">
        {{ grocery.items.length - tickedCount }} remaining · {{ tickedCount }} got it
      </div>
    </div>
  </q-page>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useGroceryStore } from '@/stores/groceryStore'

const grocery = useGroceryStore()

const tickedCount = computed(() => grocery.items.filter((i) => grocery.isTicked(i.name)).length)

const groupedItems = computed(() => {
  const map: Record<string, typeof grocery.items> = {}
  for (const item of grocery.items) {
    const key = item.fromVariant || 'Other'
    if (!map[key]) map[key] = []
    map[key]!.push(item)
  }
  return Object.entries(map).map(([recipe, items]) => ({ recipe, items }))
})
</script>
