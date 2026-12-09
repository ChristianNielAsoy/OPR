<template>
  <div>
    <!-- Section header -->
    <div class="row items-center q-mb-sm">
      <q-icon :name="icon" :color="color" size="20px" class="q-mr-xs" />
      <span class="text-subtitle1 text-weight-medium">{{ label }}</span>
      <q-badge :color="color" class="q-ml-sm">{{ cards.length }}</q-badge>
    </div>

    <!-- Result cards (F02, F05) -->
    <q-card
      v-for="card in cards"
      :key="card.variant_id"
      clickable
      bordered
      flat
      class="q-mb-sm cursor-pointer"
      @click="$emit('open', card)"
    >
      <q-card-section class="q-py-sm">
        <div class="row items-start justify-between no-wrap">
          <div class="col">
            <div class="text-subtitle2 text-weight-medium">{{ card.dish_name }}</div>
            <div class="text-body2 text-grey-7">{{ card.variant_title }}</div>
            <div class="row items-center q-gutter-xs q-mt-xs">
              <span v-if="card.group_name" class="text-caption text-grey-6">
                <q-icon name="place" size="12px" /> {{ card.group_name }}
              </span>
              <span v-if="card.time_mins" class="text-caption text-grey-6">
                <q-icon name="schedule" size="12px" /> {{ card.time_mins }} min
              </span>
              <q-badge v-if="card.category" color="grey-3" text-color="grey-7" size="xs">
                {{ card.category }}
              </q-badge>
              <q-badge :color="statusColor(card.status)" size="xs" class="text-capitalize">
                {{ card.status }}
              </q-badge>
              <span v-if="card.cooked_count && card.cooked_count > 0" class="text-positive">
                <q-icon name="restaurant" size="11px" /> {{ card.cooked_count }}×
              </span>
            </div>
            <!-- F19: Same dish cooked in other cultures -->
            <div v-if="card.sibling_groups?.length" class="text-caption text-grey-5 q-mt-xs">
              <q-icon name="public" size="11px" />
              Also: {{ card.sibling_groups.join(', ') }}
            </div>
          </div>
          <q-icon name="chevron_right" color="grey-5" class="q-mt-xs" />
        </div>

        <!-- Why it matched (F05) -->
        <div class="q-mt-xs text-caption text-grey-7" v-if="card.total_main > 0">
          Have {{ card.have_main }} of {{ card.total_main }} main ingredients
        </div>
        <div class="q-mt-xs">
          <!-- Missing items — tap to add to grocery -->
          <q-chip
            v-for="name in card.missing_names"
            :key="name"
            dense
            clickable
            color="negative"
            text-color="white"
            icon="add_shopping_cart"
            class="q-mr-xs"
            @click.stop="addToGrocery(name, card.variant_title)"
          >
            {{ name }}
            <q-tooltip>Add to grocery list</q-tooltip>
          </q-chip>

          <!-- Swap items -->
          <q-chip
            v-for="name in card.swap_names"
            :key="name"
            dense
            color="accent"
            text-color="white"
            icon="swap_horiz"
            class="q-mr-xs"
          >
            swap: {{ name }}
          </q-chip>
        </div>
      </q-card-section>
    </q-card>
  </div>
</template>

<script setup lang="ts">
import { useQuasar } from 'quasar'
import type { MatchResult } from '@/composables/useMatchVariants'
import { useGroceryStore } from '@/stores/groceryStore'

defineProps<{
  label: string
  icon: string
  color: string
  cards: MatchResult[]
}>()

defineEmits<{
  open: [card: MatchResult]
}>()

const $q = useQuasar()
const grocery = useGroceryStore()

function statusColor(status: string): string {
  switch (status) {
    case 'tested':
      return 'positive'
    case 'sourced':
      return 'info'
    default:
      return 'grey'
  }
}

function addToGrocery(name: string, fromVariant: string): void {
  grocery.addMany([name], fromVariant)
  $q.notify({ type: 'positive', message: `${name} added to grocery`, icon: 'shopping_cart' })
}
</script>
