<template>
  <q-chip dense :color="chipColor" text-color="white" size="sm">
    {{ label }}
  </q-chip>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{ status: string }>()

const chipColor = computed(() =>
  props.status === 'tested' ? 'positive' : props.status === 'sourced' ? 'info' : 'warning',
)

const label = computed(() =>
  props.status === 'tested' ? 'Tested' : props.status === 'sourced' ? 'Sourced' : 'Draft',
)
</script>
