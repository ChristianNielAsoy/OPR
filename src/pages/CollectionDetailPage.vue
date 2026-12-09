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
      <div class="text-caption text-grey-6 q-mb-xs row items-center q-gutter-xs">
        <span>{{ variants.length }} recipe{{ variants.length !== 1 ? 's' : '' }}</span>
        <span v-if="cookedCount > 0" class="text-positive">
          <q-icon name="restaurant" size="12px" /> {{ cookedCount }} cooked
        </span>
      </div>
      <q-btn
        v-if="variants.length > 0"
        flat
        no-caps
        dense
        size="sm"
        icon="add_shopping_cart"
        color="grey-6"
        label="Add all ingredients to grocery"
        class="q-mb-md"
        :loading="groceryLoading"
        @click="addAllToGrocery"
      />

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
                <span v-if="v.cooked_count > 0" class="text-positive">
                  <q-icon name="restaurant" size="11px" /> {{ v.cooked_count }}×
                </span>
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
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useCollectionsStore } from '@/stores/collectionsStore'
import { useGroceryStore } from '@/stores/groceryStore'

interface VariantRow {
  id: string
  title: string
  dish_name: string
  group_name: string | null
  time_mins: number | null
  status: string
  cooked_count: number
}

const route = useRoute()
const router = useRouter()
const $q = useQuasar()
const cols = useCollectionsStore()
const grocery = useGroceryStore()
const collectionId = route.params['id'] as string

const loading = ref(true)
const groceryLoading = ref(false)
const variants = ref<VariantRow[]>([])
const renaming = ref(false)
const renameText = ref('')

const cookedCount = computed(() => variants.value.filter((v) => v.cooked_count > 0).length)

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
  await cols.fetchCollections()
  if (!collection.value || !collection.value.variant_ids.length) {
    loading.value = false
    return
  }

  const { data } = await supabase
    .from('variants')
    .select('id, title, time_mins, status, dish:dishes!dish_id(name), grp:groups!group_id(name)')
    .in('id', collection.value.variant_ids)

  const rawVariants = ((data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    group_name: (v.grp as { name: string } | null)?.name ?? null,
    time_mins: v.time_mins as number | null,
    status: v.status as string,
    cooked_count: 0,
  }))

  if (rawVariants.length > 0) {
    const { data: cData } = await supabase
      .from('cooked_log')
      .select('variant_id')
      .in(
        'variant_id',
        rawVariants.map((v) => v.id),
      )
    for (const row of (cData ?? []) as { variant_id: string }[]) {
      const v = rawVariants.find((r) => r.id === row.variant_id)
      if (v) v.cooked_count++
    }
  }

  variants.value = rawVariants
  loading.value = false
})

async function addAllToGrocery(): Promise<void> {
  if (!variants.value.length) return
  groceryLoading.value = true
  const ids = variants.value.map((v) => v.id)
  const { data } = await supabase
    .from('variant_ingredients')
    .select('variant_id, ingredient:ingredient_master!ingredient_id(name)')
    .in('variant_id', ids)
    .eq('optional', false)
  const titleById: Record<string, string> = {}
  for (const v of variants.value) titleById[v.id] = v.dish_name
  const byVariant: Record<string, string[]> = {}
  for (const row of (data ?? []) as any[]) {
    const name = (row.ingredient as { name: string } | null)?.name
    if (!name) continue
    if (!byVariant[row.variant_id as string]) byVariant[row.variant_id as string] = []
    byVariant[row.variant_id as string]!.push(name)
  }
  for (const [vid, names] of Object.entries(byVariant)) {
    grocery.addMany(names, titleById[vid] ?? '')
  }
  groceryLoading.value = false
  $q.notify({
    type: 'positive',
    message: 'All ingredients added to grocery',
    icon: 'add_shopping_cart',
  })
}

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
