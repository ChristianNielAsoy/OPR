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

    <q-list v-else separator>
      <q-item
        v-for="item in grocery.items"
        :key="item.name"
        :class="grocery.isTicked(item.name) ? 'text-grey-4' : ''"
      >
        <q-item-section side>
          <q-checkbox
            :model-value="grocery.isTicked(item.name)"
            @update:model-value="grocery.toggle(item.name)"
            color="positive"
          />
        </q-item-section>
        <q-item-section>
          <q-item-label :style="grocery.isTicked(item.name) ? 'text-decoration: line-through' : ''">
            {{ item.name }}
          </q-item-label>
          <q-item-label caption class="text-grey-6">for {{ item.fromVariant }}</q-item-label>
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
  </q-page>
</template>

<script setup lang="ts">
import { useGroceryStore } from '@/stores/groceryStore'

const grocery = useGroceryStore()
</script>
