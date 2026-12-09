<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <div class="text-h5 text-weight-bold col">Browse by Group</div>
      <q-chip
        v-if="newGroups.length > 0"
        dense
        clickable
        :color="onlyNew ? 'accent' : undefined"
        :outline="!onlyNew"
        icon="explore"
        size="sm"
        class="q-mr-xs"
        @click="onlyNew = !onlyNew"
      >
        Uncooked
      </q-chip>
      <q-btn-toggle
        v-model="viewMode"
        flat
        no-caps
        dense
        size="sm"
        :options="[
          { label: 'Tier', value: 'tier', icon: 'layers' },
          { label: 'Region', value: 'region', icon: 'map' },
        ]"
        toggle-color="primary"
      />
    </div>

    <SkeletonList v-if="loading" :count="6" />

    <q-pull-to-refresh v-else @refresh="onRefresh">
      <!-- Group search — shown when there are many groups -->
      <q-input
        v-if="groups.length > 5"
        v-model="groupSearch"
        outlined
        dense
        clearable
        placeholder="Filter groups…"
        class="q-mb-sm"
      >
        <template #prepend><q-icon name="filter_list" size="16px" /></template>
      </q-input>

      <!-- Summary -->
      <div v-if="totalGroupsWithRecipes > 0" class="text-caption text-grey-6 q-mb-sm">
        {{ totalVariants }} recipes across {{ totalGroupsWithRecipes }} group{{
          totalGroupsWithRecipes !== 1 ? 's' : ''
        }}
      </div>

      <!-- Cook-the-region progress (F49) -->
      <div v-if="totalGroupsWithRecipes > 0" class="q-mb-lg">
        <div class="row items-center q-mb-xs">
          <div class="text-caption text-grey-6 col">
            Explored {{ cookedGroupsCount }} of {{ totalGroupsWithRecipes }} groups
          </div>
          <div class="text-caption text-grey-5">{{ progressPct }}%</div>
        </div>
        <q-linear-progress
          :value="cookedGroupsCount / totalGroupsWithRecipes"
          color="positive"
          track-color="grey-3"
          size="6px"
          rounded
        />
      </div>

      <!-- Empty state -->
      <EmptyState
        v-if="groups.length === 0"
        icon="explore"
        title="No groups yet"
        subtitle="Groups will appear here as recipes are added"
      />

      <!-- Try something new (F22) — groups with no cooked recipes -->
      <div v-if="newGroups.length > 0" class="q-mb-lg">
        <div class="row items-center q-mb-sm q-gutter-xs">
          <q-icon name="explore" color="accent" />
          <span class="text-subtitle2">Try something new</span>
        </div>
        <div class="q-gutter-xs">
          <q-chip
            v-for="g in newGroups"
            :key="g.id"
            clickable
            color="accent"
            text-color="white"
            icon="arrow_forward"
            @click="$router.push(`/groups/${g.id}`)"
          >
            {{ g.name }}
          </q-chip>
        </div>
      </div>

      <!-- Tier view -->
      <template v-if="viewMode === 'tier'">
        <div v-for="tier in [1, 2, 3]" :key="tier">
          <div v-if="byTier(tier).length > 0">
            <div class="text-caption text-grey-6 text-uppercase q-mb-xs q-mt-md">
              Tier {{ tier === 1 ? 'A' : tier === 2 ? 'B' : 'C' }} groups
            </div>
            <q-card
              v-for="g in byTier(tier)"
              :key="g.id"
              flat
              bordered
              clickable
              class="q-mb-sm cursor-pointer"
              @click="$router.push(`/groups/${g.id}`)"
            >
              <q-card-section class="q-py-sm">
                <div class="row items-center justify-between no-wrap">
                  <div class="col">
                    <div class="text-subtitle2">{{ g.name }}</div>
                    <div class="text-caption text-grey-6">
                      {{ g.variant_count }} recipe{{ g.variant_count !== 1 ? 's' : '' }}
                      <span v-if="g.cooked_count > 0" class="q-ml-sm text-positive">
                        <q-icon name="restaurant" size="12px" /> cooked {{ g.cooked_count }}x
                      </span>
                    </div>
                    <q-linear-progress
                      v-if="g.cooked_count > 0"
                      :value="g.cooked_count / g.variant_count"
                      color="positive"
                      size="3px"
                      class="q-mt-xs"
                    />
                  </div>
                  <q-icon name="chevron_right" color="grey-5" />
                </div>
              </q-card-section>
            </q-card>
          </div>
        </div>
      </template>

      <!-- Region view (F38) -->
      <template v-else>
        <div v-for="section in byIslandGroup" :key="section.label" class="q-mb-md">
          <div
            class="text-caption text-grey-6 text-uppercase q-mb-xs q-mt-md row items-center q-gutter-xs"
          >
            <q-icon name="terrain" size="12px" />
            <span class="col">{{ section.label }}</span>
            <span class="text-grey-5 text-lowercase">
              {{ section.items.filter((g) => g.cooked_count > 0).length }}/{{
                section.items.filter((g) => g.variant_count > 0).length
              }}
              explored
            </span>
          </div>
          <q-card
            v-for="g in section.items"
            :key="g.id"
            flat
            bordered
            clickable
            class="q-mb-sm cursor-pointer"
            @click="$router.push(`/groups/${g.id}`)"
          >
            <q-card-section class="q-py-sm">
              <div class="row items-center justify-between no-wrap">
                <div class="col">
                  <div class="text-subtitle2">{{ g.name }}</div>
                  <div class="text-caption text-grey-6">
                    {{ g.variant_count }} recipe{{ g.variant_count !== 1 ? 's' : '' }}
                    <span v-if="g.cooked_count > 0" class="q-ml-sm text-positive">
                      <q-icon name="restaurant" size="12px" /> cooked {{ g.cooked_count }}x
                    </span>
                  </div>
                  <q-linear-progress
                    v-if="g.cooked_count > 0"
                    :value="g.cooked_count / g.variant_count"
                    color="positive"
                    size="3px"
                    class="q-mt-xs"
                  />
                </div>
                <q-icon name="chevron_right" color="grey-5" />
              </div>
            </q-card-section>
          </q-card>
        </div>
      </template>
    </q-pull-to-refresh>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { supabase } from '@/boot/supabase'
import SkeletonList from '@/components/SkeletonList.vue'
import EmptyState from '@/components/EmptyState.vue'

interface GroupItem {
  id: string
  name: string
  tier: number
  variant_count: number
  cooked_count: number
  island_group: string
}

const loading = ref(true)
const groups = ref<GroupItem[]>([])
const viewMode = ref<'tier' | 'region'>('tier')
const onlyNew = ref(false)
const groupSearch = ref('')

const ISLAND_GROUPS: { label: string; prefixes: string[] }[] = [
  { label: 'Luzon', prefixes: ['01', '02', '03', '04', '05', '13', '14', '17'] },
  { label: 'Visayas', prefixes: ['06', '07', '08'] },
  { label: 'Mindanao', prefixes: ['09', '10', '11', '12', '16', '19'] },
]

function islandGroupFromCode(code: string | null): string {
  if (!code) return 'Unknown'
  const prefix = code.slice(0, 2)
  return ISLAND_GROUPS.find((ig) => ig.prefixes.includes(prefix))?.label ?? 'Unknown'
}

const newGroups = computed(() =>
  groups.value.filter((g) => g.variant_count > 0 && g.cooked_count === 0),
)

const visibleGroups = computed(() => {
  const base = onlyNew.value ? newGroups.value : groups.value
  const q = groupSearch.value.trim().toLowerCase()
  return q ? base.filter((g) => g.name.toLowerCase().includes(q)) : base
})

const totalGroupsWithRecipes = computed(
  () => groups.value.filter((g) => g.variant_count > 0).length,
)
const totalVariants = computed(() => groups.value.reduce((sum, g) => sum + g.variant_count, 0))
const cookedGroupsCount = computed(() => groups.value.filter((g) => g.cooked_count > 0).length)
const progressPct = computed(() =>
  totalGroupsWithRecipes.value
    ? Math.round((cookedGroupsCount.value / totalGroupsWithRecipes.value) * 100)
    : 0,
)

function byTier(tier: number): GroupItem[] {
  return visibleGroups.value.filter((g) => g.tier === tier)
}

const byIslandGroup = computed(() => {
  const sections: { label: string; items: GroupItem[] }[] = []
  for (const ig of ISLAND_GROUPS) {
    const items = visibleGroups.value.filter((g) => g.island_group === ig.label)
    if (items.length > 0) sections.push({ label: ig.label, items })
  }
  const unknowns = visibleGroups.value.filter((g) => g.island_group === 'Unknown')
  if (unknowns.length > 0) sections.push({ label: 'Other', items: unknowns })
  return sections
})

async function fetchGroups(): Promise<void> {
  loading.value = true
  const { data: gData } = await supabase
    .from('groups')
    .select('id, name, tier')
    .order('tier')
    .order('name')

  if (!gData) {
    loading.value = false
    return
  }

  const [{ data: vData }, { data: cData }, { data: aData }] = await Promise.all([
    supabase.from('variants').select('group_id'),
    supabase.from('cooked_log').select('variant:variants!variant_id(group_id)'),
    supabase.from('group_areas').select('group_id, area_code').eq('is_primary', true),
  ])

  const primaryAreaByGroup: Record<string, string> = {}
  for (const a of (aData ?? []) as { group_id: string; area_code: string }[]) {
    primaryAreaByGroup[a.group_id] = a.area_code
  }

  const variantsByGroup: Record<string, number> = {}
  for (const v of (vData ?? []) as { group_id: string | null }[]) {
    if (v.group_id) variantsByGroup[v.group_id] = (variantsByGroup[v.group_id] ?? 0) + 1
  }

  const cookedByGroup: Record<string, number> = {}
  for (const c of (cData ?? []) as any[]) {
    const gid = c.variant?.group_id as string | null
    if (gid) cookedByGroup[gid] = (cookedByGroup[gid] ?? 0) + 1
  }

  groups.value = (gData as { id: string; name: string; tier: number }[]).map((g) => ({
    id: g.id,
    name: g.name,
    tier: g.tier,
    variant_count: variantsByGroup[g.id] ?? 0,
    cooked_count: cookedByGroup[g.id] ?? 0,
    island_group: islandGroupFromCode(primaryAreaByGroup[g.id] ?? null),
  }))

  loading.value = false
}

onMounted(() => void fetchGroups())

async function onRefresh(done: () => void): Promise<void> {
  await fetchGroups()
  done()
}
</script>
