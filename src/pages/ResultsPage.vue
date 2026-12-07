<template>
  <q-page class="q-pa-md">
    <!-- Loading -->
    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <!-- No matches (F01.5 / F02) -->
    <div v-else-if="noMatches" class="text-center q-mt-xl text-grey-6">
      <q-icon name="no_meals" size="64px" />
      <div class="text-h6 q-mt-sm">No matches</div>
      <div class="text-body2 q-mt-xs">Try adding more ingredients.</div>
      <q-btn
        flat
        label="Back to pantry"
        icon="arrow_back"
        class="q-mt-md"
        @click="$router.back()"
      />
    </div>

    <template v-else>
      <!-- Cook Now -->
      <BucketSection
        v-if="buckets.cook_now.length > 0"
        label="Cook Now"
        icon="check_circle"
        color="positive"
        :cards="buckets.cook_now"
        @open="openVariant"
      />

      <!-- Missing 1-2 -->
      <BucketSection
        v-if="buckets.missing_few.length > 0"
        label="Missing 1–2"
        icon="shopping_cart"
        color="warning"
        :cards="buckets.missing_few"
        @open="openVariant"
        class="q-mt-lg"
      />

      <!-- Needs a Swap -->
      <BucketSection
        v-if="buckets.needs_swap.length > 0"
        label="Needs a Swap"
        icon="swap_horiz"
        color="info"
        :cards="buckets.needs_swap"
        @open="openVariant"
        class="q-mt-lg"
      />
    </template>
  </q-page>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useMatchVariants } from '@/composables/useMatchVariants'
import { usePantryStore } from '@/stores/pantryStore'
import { useMatchStore } from '@/stores/matchStore'
import BucketSection from '@/components/BucketSection.vue'
import type { MatchResult } from '@/composables/useMatchVariants'

const router = useRouter()
const pantry = usePantryStore()
const matchStore = useMatchStore()
const { buckets, loading, noMatches, match } = useMatchVariants()

onMounted(async () => {
  await pantry.fetchStaples()
  await match(pantry.pantryIdsForMatch, false)

  // Flatten into matchStore so VariantPage can read "why it matched"
  const all = [...buckets.value.cook_now, ...buckets.value.missing_few, ...buckets.value.needs_swap]
  matchStore.setResults(all)
})

function openVariant(card: MatchResult): void {
  void router.push(`/variant/${card.variant_id}`)
}
</script>
