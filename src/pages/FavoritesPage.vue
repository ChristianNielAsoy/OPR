<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <div class="text-h5 text-weight-bold col">
        Favorites
        <span v-if="items.length > 0" class="text-caption text-grey-6 q-ml-xs">
          ({{ items.length }})
        </span>
      </div>
      <q-btn
        v-if="items.length > 1"
        flat
        dense
        no-caps
        icon="casino"
        color="grey-6"
        label="Surprise me"
        size="sm"
        @click="surpriseMe"
      />
    </div>

    <div v-if="loading" class="q-pa-xs">
      <SkeletonCard v-for="n in 5" :key="n" />
    </div>

    <template v-else>
      <!-- Group filter chips -->
      <div v-if="groupOptions.length > 1" class="q-mb-xs q-gutter-xs">
        <q-chip
          v-for="g in groupOptions"
          :key="g"
          clickable
          dense
          :color="filterGroup === g ? 'primary' : undefined"
          :outline="filterGroup !== g"
          @click="filterGroup = filterGroup === g ? null : g"
        >
          {{ g }}
        </q-chip>
      </div>

      <!-- Sort control -->
      <div v-if="items.length > 1" class="row items-center q-mb-md q-mt-xs">
        <div class="text-caption text-grey-6 q-mr-sm">Sort:</div>
        <q-btn-toggle
          v-model="sortKey"
          flat
          no-caps
          dense
          size="sm"
          :options="[
            { label: 'Name', value: 'name' },
            { label: 'Most cooked', value: 'cooked' },
            { label: 'Status', value: 'status' },
          ]"
          toggle-color="primary"
        />
      </div>

      <!-- Favorites -->
      <EmptyState
        v-if="filteredItems.length === 0 && items.length === 0"
        icon="bookmark_border"
        title="No saved recipes"
        subtitle="Tap the bookmark on any recipe to save it here"
      />

      <div v-else-if="filteredItems.length === 0" class="text-center q-mt-xl text-grey-6">
        No favorites in this group.
        <q-btn
          flat
          dense
          no-caps
          size="sm"
          color="primary"
          label="Clear filter"
          @click="filterGroup = null"
        />
      </div>

      <!-- Daily pick (F54) -->
      <div v-else>
        <q-card
          v-if="dailyPick"
          flat
          bordered
          clickable
          class="q-mb-md cursor-pointer bg-primary text-white"
          @click="$router.push(`/variant/${dailyPick.variant_id}`)"
        >
          <q-card-section class="q-py-sm">
            <div class="row items-center no-wrap">
              <div class="col">
                <div class="text-caption opacity-80 q-mb-xs">
                  <q-icon name="wb_sunny" size="12px" /> Today's pick
                </div>
                <div class="text-subtitle2 text-weight-medium">{{ dailyPick.dish_name }}</div>
                <div class="text-body2 opacity-80">{{ dailyPick.variant_title }}</div>
              </div>
              <q-icon name="chevron_right" color="white" class="q-ml-sm" />
            </div>
          </q-card-section>
        </q-card>

        <q-slide-item
          v-for="item in filteredItems"
          :key="item.variant_id"
          right-color="negative"
          class="q-mb-sm"
          @right="({ reset }) => onSlideDelete(item, reset)"
        >
          <template #right>
            <div class="row items-center q-pr-md">
              <q-icon name="delete" size="24px" />
            </div>
          </template>
          <q-card
            flat
            bordered
            clickable
            class="full-width cursor-pointer"
            @click="$router.push(`/variant/${item.variant_id}`)"
          >
            <q-card-section class="q-py-sm">
              <div class="row items-start justify-between no-wrap">
                <div class="col">
                  <div class="text-subtitle2 text-weight-medium">{{ item.dish_name }}</div>
                  <div class="text-body2 text-grey-7">{{ item.variant_title }}</div>
                  <div class="row items-center q-gutter-xs q-mt-xs text-caption text-grey-6">
                    <span v-if="item.group_name">
                      <q-icon name="place" size="12px" /> {{ item.group_name }}
                    </span>
                    <span v-if="item.time_mins">
                      <q-icon name="schedule" size="12px" /> {{ item.time_mins }}m
                    </span>
                    <StatusBadge :status="item.status" />
                    <span v-if="item.cooked_count > 0" class="text-positive">
                      <q-icon name="restaurant" size="11px" /> {{ item.cooked_count }}×
                    </span>
                  </div>
                </div>
                <q-img
                  v-if="item.image_url"
                  :src="item.image_url"
                  width="52px"
                  height="52px"
                  fit="cover"
                  class="rounded-borders q-ml-sm"
                  style="flex-shrink: 0"
                />
                <q-icon name="chevron_right" color="grey-5" class="q-mt-xs q-ml-xs" />
              </div>
            </q-card-section>
          </q-card>
        </q-slide-item>
      </div>

      <!-- Recently cooked (F45) -->
      <div v-if="recentlyCooked.length > 0" class="q-mt-lg">
        <div class="text-subtitle2 q-mb-sm row items-center q-gutter-xs">
          <q-icon name="restaurant" color="grey-6" />
          <span>Recently cooked</span>
        </div>
        <q-card
          v-for="cook in recentlyCooked"
          :key="cook.id"
          flat
          bordered
          clickable
          class="q-mb-sm cursor-pointer"
          @click="$router.push(`/variant/${cook.variant_id}`)"
        >
          <q-card-section class="q-py-sm">
            <div class="row items-start justify-between no-wrap">
              <div class="col">
                <div class="text-subtitle2 text-weight-medium">{{ cook.dish_name }}</div>
                <div class="text-body2 text-grey-7">{{ cook.variant_title }}</div>
                <div class="text-caption text-grey-6 q-mt-xs row items-center q-gutter-xs">
                  <q-icon name="schedule" size="11px" />
                  <span>{{ cook.cooked_on }}</span>
                  <q-rating
                    v-if="cook.rating"
                    :model-value="cook.rating"
                    size="xs"
                    color="warning"
                    readonly
                  />
                </div>
              </div>
              <q-icon name="chevron_right" color="grey-5" class="q-mt-xs" />
            </div>
          </q-card-section>
        </q-card>
      </div>
      <!-- Collections shortcut (F44) -->
      <q-separator class="q-mt-lg q-mb-sm" />
      <q-item clickable class="rounded-borders" @click="$router.push('/collections')">
        <q-item-section avatar>
          <q-icon name="folder_special" color="accent" />
        </q-item-section>
        <q-item-section>
          <q-item-label class="text-weight-medium">Collections</q-item-label>
          <q-item-label caption>Handaan, Merienda, and your own groups</q-item-label>
        </q-item-section>
        <q-item-section side>
          <q-icon name="chevron_right" color="grey-5" />
        </q-item-section>
      </q-item>
    </template>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import SkeletonCard from '@/components/SkeletonCard.vue'
import EmptyState from '@/components/EmptyState.vue'
import StatusBadge from '@/components/StatusBadge.vue'
import { useHaptics } from '@/composables/useHaptics'

const router = useRouter()
const $q = useQuasar()
const haptics = useHaptics()

interface FavItem {
  variant_id: string
  dish_name: string
  variant_title: string
  group_name: string | null
  time_mins: number | null
  status: string
  cooked_count: number
  image_url: string | null
}

interface CookEntry {
  id: string
  variant_id: string
  dish_name: string
  variant_title: string
  cooked_on: string
  rating: number | null
}

const loading = ref(true)
const items = ref<FavItem[]>([])
const recentlyCooked = ref<CookEntry[]>([])
const filterGroup = ref<string | null>(null)
const sortKey = ref<'name' | 'cooked' | 'status'>('name')

const dailyPick = computed(() => {
  if (items.value.length === 0) return null
  const today = new Date()
  const dayIndex =
    Math.floor((today.getTime() - new Date(today.getFullYear(), 0, 0).getTime()) / 86400000) %
    items.value.length
  return items.value[dayIndex] ?? items.value[0]!
})

const groupOptions = computed(() => {
  const names = [...new Set(items.value.map((i) => i.group_name).filter(Boolean))] as string[]
  return names.sort()
})

const filteredItems = computed(() => {
  let list = filterGroup.value
    ? items.value.filter((i) => i.group_name === filterGroup.value)
    : [...items.value]
  if (sortKey.value === 'cooked') {
    list = list.sort((a, b) => b.cooked_count - a.cooked_count)
  } else if (sortKey.value === 'status') {
    const ord: Record<string, number> = { tested: 0, sourced: 1, draft: 2 }
    list = list.sort((a, b) => (ord[a.status] ?? 3) - (ord[b.status] ?? 3))
  } else {
    list = list.sort((a, b) => a.dish_name.localeCompare(b.dish_name))
  }
  return list
})

function surpriseMe(): void {
  const pool = filteredItems.value
  if (!pool.length) return
  const pick = pool[Math.floor(Math.random() * pool.length)]!
  void router.push(`/variant/${pick.variant_id}`)
}

function onSlideDelete(item: FavItem, reset: () => void): void {
  const idx = items.value.findIndex((i) => i.variant_id === item.variant_id)
  if (idx === -1) return
  items.value.splice(idx, 1)

  void haptics.impact('medium')
  let cancelled = false
  const timer = setTimeout(async () => {
    if (cancelled) return
    const { error } = await supabase.from('favorites').delete().eq('variant_id', item.variant_id)
    if (error) {
      items.value.splice(idx, 0, item)
      $q.notify({ type: 'negative', message: 'Failed to remove favorite', icon: 'error' })
    }
  }, 4000)

  $q.notify({
    message: `Removed "${item.dish_name}"`,
    timeout: 3800,
    actions: [
      {
        label: 'Undo',
        color: 'white',
        handler: () => {
          cancelled = true
          clearTimeout(timer)
          items.value.splice(idx, 0, item)
          reset()
        },
      },
    ],
  })
}

onMounted(async () => {
  const [favRes, cookRes] = await Promise.all([
    supabase.from('favorites').select(`
      variant_id,
      variant:variants!variant_id (
        title, time_mins, status, image_url,
        dish:dishes!dish_id ( name ),
        grp:groups!group_id ( name )
      )
    `),
    supabase
      .from('cooked_log')
      .select(
        `
        id, cooked_on, rating,
        variant:variants!variant_id (
          id, title,
          dish:dishes!dish_id ( name )
        )
      `,
      )
      .order('cooked_on', { ascending: false })
      .limit(8),
  ])

  const rawFavs = ((favRes.data ?? []) as any[]).map((row) => ({
    variant_id: row.variant_id as string,
    dish_name: (row.variant?.dish as { name: string } | null)?.name ?? '',
    variant_title: (row.variant as { title: string } | null)?.title ?? '',
    group_name: (row.variant?.grp as { name: string } | null)?.name ?? null,
    time_mins: (row.variant as { time_mins: number | null } | null)?.time_mins ?? null,
    status: (row.variant as { status: string } | null)?.status ?? 'draft',
    cooked_count: 0,
    image_url: (row.variant as { image_url: string | null } | null)?.image_url ?? null,
  }))

  // Enrich with cooked counts
  if (rawFavs.length > 0) {
    const { data: cData } = await supabase
      .from('cooked_log')
      .select('variant_id')
      .in(
        'variant_id',
        rawFavs.map((f) => f.variant_id),
      )
    for (const row of (cData ?? []) as { variant_id: string }[]) {
      const f = rawFavs.find((r) => r.variant_id === row.variant_id)
      if (f) f.cooked_count++
    }
  }
  items.value = rawFavs

  recentlyCooked.value = ((cookRes.data ?? []) as any[]).map((row) => ({
    id: row.id as string,
    variant_id: (row.variant as { id: string } | null)?.id ?? '',
    dish_name: (row.variant?.dish as { name: string } | null)?.name ?? '',
    variant_title: (row.variant as { title: string } | null)?.title ?? '',
    cooked_on: row.cooked_on as string,
    rating: row.rating as number | null,
  }))

  loading.value = false
})
</script>
