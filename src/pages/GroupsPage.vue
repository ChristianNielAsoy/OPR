<template>
  <q-page class="q-pa-md">
    <div class="text-h5 text-weight-bold q-mb-lg">Browse by Group</div>

    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <template v-else>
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

      <!-- All groups by tier -->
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
                  <!-- Cook-the-region progress (F49) -->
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
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { supabase } from '@/boot/supabase'

interface GroupItem {
  id: string
  name: string
  tier: number
  variant_count: number
  cooked_count: number
}

const loading = ref(true)
const groups = ref<GroupItem[]>([])

const newGroups = computed(() =>
  groups.value.filter((g) => g.variant_count > 0 && g.cooked_count === 0),
)

function byTier(tier: number): GroupItem[] {
  return groups.value.filter((g) => g.tier === tier)
}

onMounted(async () => {
  // Fetch groups with variant counts
  const { data: gData } = await supabase
    .from('groups')
    .select('id, name, tier')
    .order('tier')
    .order('name')

  if (!gData) {
    loading.value = false
    return
  }

  // Fetch variant counts per group
  const { data: vData } = await supabase.from('variants').select('group_id')

  // Fetch cooked counts per group (via variant)
  const { data: cData } = await supabase
    .from('cooked_log')
    .select('variant:variants!variant_id(group_id)')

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
  }))

  loading.value = false
})
</script>
