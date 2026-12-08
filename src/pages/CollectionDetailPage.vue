<template>
  <q-page class="q-pa-md">
    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <template v-else>
      <div class="text-h5 text-weight-bold q-mb-xs">{{ collection?.name }}</div>
      <div class="text-caption text-grey-6 q-mb-lg">
        {{ variants.length }} recipe{{ variants.length !== 1 ? 's' : '' }}
      </div>

      <div v-if="variants.length === 0" class="text-center text-grey-6 q-mt-xl">
        <q-icon name="folder_open" size="48px" />
        <div class="q-mt-sm">No recipes in this collection yet.</div>
        <div class="text-body2 q-mt-xs">Add recipes from their recipe pages.</div>
      </div>

      <q-card
        v-for="v in variants"
        :key="v.id"
        flat
        bordered
        clickable
        class="q-mb-sm cursor-pointer"
        @click="$router.push(`/variant/${v.id}`)"
      >
        <q-card-section class="q-py-sm">
          <div class="row items-start justify-between no-wrap">
            <div class="col">
              <div class="text-subtitle2 text-weight-medium">{{ v.dish_name }}</div>
              <div class="text-body2 text-grey-7">{{ v.title }}</div>
              <div v-if="v.group_name" class="text-caption text-grey-6 q-mt-xs">
                <q-icon name="place" size="12px" /> {{ v.group_name }}
              </div>
            </div>
            <q-btn
              flat
              round
              dense
              icon="remove_circle_outline"
              color="grey-5"
              size="sm"
              @click.stop="removeVariant(v.id)"
            />
          </div>
        </q-card-section>
      </q-card>
    </template>
  </q-page>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { supabase } from '@/boot/supabase'
import { useCollectionsStore } from '@/stores/collectionsStore'

interface VariantRow {
  id: string
  title: string
  dish_name: string
  group_name: string | null
}

const route = useRoute()
const collectionId = route.params['id'] as string
const cols = useCollectionsStore()

const loading = ref(true)
const variants = ref<VariantRow[]>([])

const collection = cols.collections.find((c) => c.id === collectionId)

onMounted(async () => {
  if (!collection || !collection.variant_ids.length) {
    loading.value = false
    return
  }

  const { data } = await supabase
    .from('variants')
    .select('id, title, dish:dishes!dish_id(name), grp:groups!group_id(name)')
    .in('id', collection.variant_ids)

  variants.value = ((data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    group_name: (v.grp as { name: string } | null)?.name ?? null,
  }))

  loading.value = false
})

function removeVariant(variantId: string): void {
  cols.removeVariant(collectionId, variantId)
  variants.value = variants.value.filter((v) => v.id !== variantId)
}
</script>
