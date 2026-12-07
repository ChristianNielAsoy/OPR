<template>
  <q-page class="q-pa-md">
    <div class="text-h5 text-weight-bold q-mb-lg">Favorites</div>

    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <div v-else-if="items.length === 0" class="text-center q-mt-xl text-grey-6">
      <q-icon name="favorite_border" size="64px" />
      <div class="q-mt-sm">No favorites yet.</div>
      <div class="text-body2 q-mt-xs">Tap the ♡ on any recipe to save it here.</div>
    </div>

    <div v-else>
      <q-card
        v-for="item in items"
        :key="item.variant_id"
        flat
        bordered
        clickable
        class="q-mb-sm cursor-pointer"
        @click="$router.push(`/variant/${item.variant_id}`)"
      >
        <q-card-section class="q-py-sm">
          <div class="row items-start justify-between no-wrap">
            <div class="col">
              <div class="text-subtitle2 text-weight-medium">{{ item.dish_name }}</div>
              <div class="text-body2 text-grey-7">{{ item.variant_title }}</div>
              <div v-if="item.group_name" class="text-caption text-grey-6 q-mt-xs">
                <q-icon name="place" size="12px" /> {{ item.group_name }}
              </div>
            </div>
            <q-icon name="chevron_right" color="grey-5" class="q-mt-xs" />
          </div>
        </q-card-section>
      </q-card>
    </div>
  </q-page>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { supabase } from '@/boot/supabase'

interface FavItem {
  variant_id: string
  dish_name: string
  variant_title: string
  group_name: string | null
}

const loading = ref(true)
const items = ref<FavItem[]>([])

onMounted(async () => {
  const { data } = await supabase.from('favorites').select(`
      variant_id,
      variant:variants!variant_id (
        title,
        dish:dishes!dish_id ( name ),
        grp:groups!group_id ( name )
      )
    `)
  loading.value = false
  items.value = ((data ?? []) as any[]).map((row) => ({
    variant_id: row.variant_id as string,
    dish_name: (row.variant?.dish as { name: string } | null)?.name ?? '',
    variant_title: (row.variant as { title: string } | null)?.title ?? '',
    group_name: (row.variant?.grp as { name: string } | null)?.name ?? null,
  }))
})
</script>
