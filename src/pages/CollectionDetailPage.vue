<template>
  <q-page class="q-pa-md">
    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <template v-else>
      <div class="row items-center q-mb-xs">
        <div v-if="!renaming" class="text-h5 text-weight-bold col">{{ collection?.name }}</div>
        <q-input
          v-else
          v-model="renameText"
          outlined
          dense
          autofocus
          class="col"
          @keydown.enter="saveRename"
          @keydown.escape="renaming = false"
        />
        <q-btn
          v-if="variants.length > 1"
          flat
          dense
          no-caps
          icon="casino"
          color="grey-6"
          label="Surprise"
          size="sm"
          @click="surpriseMe"
        />
        <q-btn
          flat
          round
          dense
          :icon="renaming ? 'check' : 'edit'"
          color="grey-5"
          size="sm"
          class="q-ml-xs"
          @click="renaming ? saveRename() : startRename()"
        />
      </div>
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
              <div class="row items-center q-gutter-xs q-mt-xs text-caption text-grey-6">
                <span v-if="v.group_name">
                  <q-icon name="place" size="12px" /> {{ v.group_name }}
                </span>
                <span v-if="v.time_mins">
                  <q-icon name="schedule" size="12px" /> {{ v.time_mins }}m
                </span>
                <q-badge :color="statusColor(v.status)" size="xs" class="text-capitalize">
                  {{ v.status }}
                </q-badge>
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
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '@/boot/supabase'
import { useCollectionsStore } from '@/stores/collectionsStore'

interface VariantRow {
  id: string
  title: string
  dish_name: string
  group_name: string | null
  time_mins: number | null
  status: string
}

const route = useRoute()
const router = useRouter()
const collectionId = route.params['id'] as string
const cols = useCollectionsStore()

const loading = ref(true)
const variants = ref<VariantRow[]>([])
const renaming = ref(false)
const renameText = ref('')

const collection = computed(() => cols.collections.find((c) => c.id === collectionId))

function statusColor(s: string): string {
  return s === 'tested' ? 'positive' : s === 'sourced' ? 'info' : 'grey'
}

function startRename(): void {
  renameText.value = collection.value?.name ?? ''
  renaming.value = true
}

function saveRename(): void {
  const name = renameText.value.trim()
  if (name && collection.value) {
    cols.rename(collectionId, name)
  }
  renaming.value = false
}

onMounted(async () => {
  if (!collection.value || !collection.value.variant_ids.length) {
    loading.value = false
    return
  }

  const { data } = await supabase
    .from('variants')
    .select('id, title, time_mins, status, dish:dishes!dish_id(name), grp:groups!group_id(name)')
    .in('id', collection.value.variant_ids)

  variants.value = ((data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    group_name: (v.grp as { name: string } | null)?.name ?? null,
    time_mins: v.time_mins as number | null,
    status: v.status as string,
  }))

  loading.value = false
})

function removeVariant(variantId: string): void {
  cols.removeVariant(collectionId, variantId)
  variants.value = variants.value.filter((v) => v.id !== variantId)
}

function surpriseMe(): void {
  if (!variants.value.length) return
  const pick = variants.value[Math.floor(Math.random() * variants.value.length)]!
  void router.push(`/variant/${pick.id}`)
}
</script>
