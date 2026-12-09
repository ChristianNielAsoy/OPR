<template>
  <q-page class="q-pa-md">
    <div v-if="loading" class="q-pa-xs">
      <q-skeleton type="text" width="45%" height="28px" class="q-mb-xs" animation="wave" />
      <q-skeleton type="text" width="30%" height="14px" class="q-mb-md" animation="wave" />
      <SkeletonList :count="5" />
    </div>

    <q-pull-to-refresh v-else @refresh="onRefresh">
      <div class="row items-center q-mb-xs">
        <div class="text-h5 text-weight-bold col">{{ groupName }}</div>
        <q-btn
          flat
          dense
          no-caps
          icon="kitchen"
          color="primary"
          size="sm"
          label="From pantry"
          @click="$router.push(`/results?group=${encodeURIComponent(groupName)}`)"
        >
          <q-tooltip>Find cookable recipes from this group</q-tooltip>
        </q-btn>
        <q-btn
          flat
          round
          dense
          icon="add"
          color="primary"
          size="sm"
          @click="$router.push(`/add?group=${groupId}`)"
        >
          <q-tooltip>Add recipe to this group</q-tooltip>
        </q-btn>
        <q-btn
          v-if="variants.length > 0"
          flat
          dense
          no-caps
          icon="casino"
          color="grey-6"
          size="sm"
          label="Surprise"
          @click="cookRandom"
        />
      </div>
      <div class="text-caption text-grey-6 q-mb-xs row items-center q-gutter-xs">
        <span>{{ variants.length }} recipes</span>
        <span v-if="primaryArea">
          <q-icon name="place" size="12px" />
          {{ primaryArea.name }}
          <span class="text-grey-5">({{ primaryArea.level }})</span>
        </span>
        <span v-if="cookedCount > 0" class="text-positive q-ml-xs">
          <q-icon name="restaurant" size="12px" /> {{ cookedCount }} cooked
        </span>
      </div>
      <!-- Cook progress for this group -->
      <q-linear-progress
        v-if="variants.length > 0 && cookedCount > 0"
        :value="cookedCount / variants.length"
        color="positive"
        track-color="grey-3"
        size="4px"
        rounded
        class="q-mb-md"
      />

      <!-- Signature ingredients (F26) -->
      <div v-if="signatureIngredients.length > 0" class="q-mb-md">
        <div class="text-caption text-grey-6 q-mb-xs">Signature ingredients</div>
        <div class="q-gutter-xs">
          <q-chip
            v-for="name in signatureIngredients"
            :key="name"
            dense
            outline
            color="primary"
            size="sm"
          >
            {{ name }}
          </q-chip>
        </div>
      </div>

      <div v-if="variants.length === 0" class="text-center text-grey-6 q-mt-xl">
        <q-icon name="no_meals" size="48px" />
        <div class="q-mt-sm">No recipes for this group yet.</div>
        <q-btn
          flat
          no-caps
          icon="add"
          color="primary"
          label="Add recipe"
          class="q-mt-sm"
          @click="$router.push(`/add?group=${groupId}`)"
        />
      </div>

      <div v-if="variants.length > 1" class="row items-center q-mb-sm">
        <div class="text-caption text-grey-6 q-mr-sm">Sort:</div>
        <q-btn-toggle
          v-model="sortKey"
          flat
          no-caps
          dense
          size="sm"
          :options="[
            { label: 'Name', value: 'name' },
            { label: 'Time', value: 'time' },
            { label: 'Status', value: 'status' },
            { label: 'New', value: 'new' },
          ]"
          toggle-color="primary"
        />
      </div>
      <!-- Status filter -->
      <div v-if="hasTestedVariants" class="q-mb-sm q-gutter-xs">
        <q-chip
          clickable
          dense
          :color="filterStatus === 'tested' ? 'positive' : undefined"
          :outline="filterStatus !== 'tested'"
          @click="filterStatus = filterStatus === 'tested' ? null : 'tested'"
        >
          tested only
        </q-chip>
        <q-chip
          v-if="filterStatus"
          clickable
          dense
          outline
          color="grey-6"
          icon="close"
          @click="filterStatus = null"
        >
          clear
        </q-chip>
      </div>

      <q-card
        v-for="v in visibleVariants"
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
              <div class="row items-center q-gutter-xs q-mt-xs text-grey-6 text-caption">
                <span v-if="v.time_mins"
                  ><q-icon name="schedule" size="12px" /> {{ v.time_mins }}m</span
                >
                <span v-if="v.technique"
                  ><q-icon name="local_fire_department" size="12px" /> {{ v.technique }}</span
                >
                <StatusBadge :status="v.status" />
                <span v-if="v.cooked_count > 0" class="text-positive">
                  <q-icon name="restaurant" size="11px" /> cooked {{ v.cooked_count }}×
                </span>
              </div>
            </div>
            <div class="column items-center q-gutter-xs">
              <q-icon name="chevron_right" color="grey-5" />
              <q-btn
                flat
                round
                dense
                icon="add_shopping_cart"
                color="grey-5"
                size="xs"
                @click.stop="void addToGrocery(v.id, v.dish_name)"
              >
                <q-tooltip>Add ingredients to grocery list</q-tooltip>
              </q-btn>
            </div>
          </div>
        </q-card-section>
      </q-card>
    </q-pull-to-refresh>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useGroceryStore } from '@/stores/groceryStore'
import SkeletonList from '@/components/SkeletonList.vue'
import StatusBadge from '@/components/StatusBadge.vue'
import { useHaptics } from '@/composables/useHaptics'

interface VariantRow {
  id: string
  title: string
  dish_name: string
  time_mins: number | null
  technique: string | null
  status: string
  cooked_count: number
}

const route = useRoute()
const router = useRouter()
const $q = useQuasar()
const grocery = useGroceryStore()
const haptics = useHaptics()
const groupId = route.params['id'] as string

const loading = ref(true)
const groupName = ref('')
const variants = ref<VariantRow[]>([])
const signatureIngredients = ref<string[]>([])
const primaryArea = ref<{ name: string; level: string } | null>(null)
const sortKey = ref<'name' | 'time' | 'status' | 'new'>('name')
const filterStatus = ref<'tested' | null>(null)

const statusOrder: Record<string, number> = { tested: 0, sourced: 1, draft: 2 }

const cookedCount = computed(() => variants.value.filter((v) => v.cooked_count > 0).length)
const hasTestedVariants = computed(() => variants.value.some((v) => v.status === 'tested'))

const sortedVariants = computed(() => {
  const list = [...variants.value]
  if (sortKey.value === 'time') {
    return list.sort((a, b) => {
      if (a.time_mins === null && b.time_mins === null) return 0
      if (a.time_mins === null) return 1
      if (b.time_mins === null) return -1
      return a.time_mins - b.time_mins
    })
  }
  if (sortKey.value === 'status') {
    return list.sort((a, b) => (statusOrder[a.status] ?? 3) - (statusOrder[b.status] ?? 3))
  }
  if (sortKey.value === 'new') {
    return list.sort((a, b) => {
      const aNew = a.cooked_count === 0 ? 0 : 1
      const bNew = b.cooked_count === 0 ? 0 : 1
      if (aNew !== bNew) return aNew - bNew
      return a.dish_name.localeCompare(b.dish_name)
    })
  }
  return list.sort((a, b) => a.dish_name.localeCompare(b.dish_name))
})

const visibleVariants = computed(() =>
  filterStatus.value
    ? sortedVariants.value.filter((v) => v.status === filterStatus.value)
    : sortedVariants.value,
)

function cookRandom(): void {
  const pool = visibleVariants.value
  if (!pool.length) return
  const pick = pool[Math.floor(Math.random() * pool.length)]!
  void router.push(`/variant/${pick.id}`)
}

async function addToGrocery(variantId: string, dishName: string): Promise<void> {
  const { data } = await supabase
    .from('variant_ingredients')
    .select('ingredient:ingredient_master!ingredient_id(name)')
    .eq('variant_id', variantId)
    .eq('optional', false)
  const names = ((data ?? []) as any[])
    .map((r) => (r.ingredient as { name: string } | null)?.name)
    .filter(Boolean) as string[]
  if (!names.length) return
  grocery.addMany(names, dishName)
  void haptics.impact('light')
  $q.notify({
    type: 'positive',
    message: `Added ${names.length} ingredients to grocery`,
    icon: 'add_shopping_cart',
  })
}

onMounted(async () => {
  const [gRes, vRes, aRes] = await Promise.all([
    supabase.from('groups').select('name').eq('id', groupId).single(),
    supabase
      .from('variants')
      .select('id, title, time_mins, technique, status, dish:dishes!dish_id(name)')
      .eq('group_id', groupId)
      .order('title'),
    supabase
      .from('group_areas')
      .select('area:areas!area_code(name, level)')
      .eq('group_id', groupId)
      .eq('is_primary', true)
      .limit(1)
      .maybeSingle(),
  ])

  groupName.value = (gRes.data as { name: string } | null)?.name ?? ''

  const areaRaw = (aRes.data as { area: { name: string; level: string } | null } | null)?.area
  primaryArea.value = areaRaw ? { name: areaRaw.name, level: areaRaw.level } : null

  const rawVariants = ((vRes.data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    time_mins: v.time_mins as number | null,
    technique: v.technique as string | null,
    status: v.status as string,
    cooked_count: 0,
  }))

  // Load cook counts per variant
  const variantIds = rawVariants.map((v) => v.id)
  if (variantIds.length > 0) {
    const { data: cData } = await supabase
      .from('cooked_log')
      .select('variant_id')
      .in('variant_id', variantIds)
    for (const row of (cData ?? []) as { variant_id: string }[]) {
      const v = rawVariants.find((r) => r.id === row.variant_id)
      if (v) v.cooked_count++
    }
  }
  variants.value = rawVariants

  // Signature ingredients (F26): top ingredients by occurrence across this group's recipes
  if (variantIds.length > 0) {
    const { data: ingData } = await supabase
      .from('variant_ingredients')
      .select('ingredient:ingredient_master!ingredient_id(name)')
      .in('variant_id', variantIds)
      .in('role', ['main', 'aromatic'])
      .eq('optional', false)

    const counts: Record<string, number> = {}
    for (const row of (ingData ?? []) as any[]) {
      const name = (row.ingredient as { name: string } | null)?.name
      if (name) counts[name] = (counts[name] ?? 0) + 1
    }
    signatureIngredients.value = Object.entries(counts)
      .filter(([, n]) => n >= 2)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 7)
      .map(([name]) => name)
  }

  loading.value = false
})

async function onRefresh(done: () => void): Promise<void> {
  loading.value = true
  variants.value = []
  signatureIngredients.value = []
  const [gRes, vRes, aRes] = await Promise.all([
    supabase.from('groups').select('name').eq('id', groupId).single(),
    supabase
      .from('variants')
      .select('id, title, time_mins, technique, status, dish:dishes!dish_id(name)')
      .eq('group_id', groupId)
      .order('title'),
    supabase
      .from('group_areas')
      .select('area:areas!area_code(name, level)')
      .eq('group_id', groupId)
      .eq('is_primary', true)
      .limit(1)
      .maybeSingle(),
  ])
  groupName.value = (gRes.data as { name: string } | null)?.name ?? ''
  const areaRaw = (aRes.data as { area: { name: string; level: string } | null } | null)?.area
  primaryArea.value = areaRaw ? { name: areaRaw.name, level: areaRaw.level } : null
  const rawVariants = ((vRes.data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    time_mins: v.time_mins as number | null,
    technique: v.technique as string | null,
    status: v.status as string,
    cooked_count: 0,
  }))
  const variantIds = rawVariants.map((v) => v.id)
  if (variantIds.length > 0) {
    const { data: cData } = await supabase
      .from('cooked_log')
      .select('variant_id')
      .in('variant_id', variantIds)
    for (const row of (cData ?? []) as { variant_id: string }[]) {
      const v = rawVariants.find((r) => r.id === row.variant_id)
      if (v) v.cooked_count++
    }
  }
  variants.value = rawVariants
  loading.value = false
  done()
}
</script>
