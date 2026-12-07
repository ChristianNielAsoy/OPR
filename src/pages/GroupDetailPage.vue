<template>
  <q-page class="q-pa-md">
    <div v-if="loading" class="flex flex-center q-mt-xl">
      <q-spinner-dots color="primary" size="48px" />
    </div>

    <template v-else>
      <div class="text-h5 text-weight-bold q-mb-xs">{{ groupName }}</div>
      <div class="text-caption text-grey-6 q-mb-lg">{{ variants.length }} recipes</div>

      <div v-if="variants.length === 0" class="text-center text-grey-6 q-mt-xl">
        <q-icon name="no_meals" size="48px" />
        <div class="q-mt-sm">No recipes for this group yet.</div>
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
              <div class="row items-center q-gutter-xs q-mt-xs text-grey-6 text-caption">
                <span v-if="v.time_mins"
                  ><q-icon name="schedule" size="12px" /> {{ v.time_mins }}m</span
                >
                <span v-if="v.technique"
                  ><q-icon name="local_fire_department" size="12px" /> {{ v.technique }}</span
                >
                <q-badge :color="statusColor(v.status)" size="xs" class="text-capitalize">{{
                  v.status
                }}</q-badge>
              </div>
            </div>
            <q-icon name="chevron_right" color="grey-5" class="q-mt-xs" />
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

interface VariantRow {
  id: string
  title: string
  dish_name: string
  time_mins: number | null
  technique: string | null
  status: string
}

const route = useRoute()
const groupId = route.params['id'] as string

const loading = ref(true)
const groupName = ref('')
const variants = ref<VariantRow[]>([])

function statusColor(s: string): string {
  return s === 'tested' ? 'positive' : s === 'sourced' ? 'info' : 'grey'
}

onMounted(async () => {
  const [gRes, vRes] = await Promise.all([
    supabase.from('groups').select('name').eq('id', groupId).single(),
    supabase
      .from('variants')
      .select('id, title, time_mins, technique, status, dish:dishes!dish_id(name)')
      .eq('group_id', groupId)
      .order('title'),
  ])

  groupName.value = (gRes.data as { name: string } | null)?.name ?? ''

  variants.value = ((vRes.data ?? []) as any[]).map((v) => ({
    id: v.id as string,
    title: v.title as string,
    dish_name: (v.dish as { name: string } | null)?.name ?? '',
    time_mins: v.time_mins as number | null,
    technique: v.technique as string | null,
    status: v.status as string,
  }))

  loading.value = false
})
</script>
