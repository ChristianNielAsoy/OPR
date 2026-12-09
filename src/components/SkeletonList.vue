<template>
  <q-list>
    <q-item v-for="n in count" :key="n" class="q-py-sm">
      <q-item-section>
        <q-skeleton type="text" width="60%" height="16px" animation="wave" class="q-mb-xs" />
        <q-skeleton type="text" width="40%" height="12px" animation="wave" />
      </q-item-section>
      <q-item-section side>
        <q-skeleton type="QChip" width="48px" animation="wave" />
      </q-item-section>
    </q-item>
  </q-list>
</template>

<script setup lang="ts">
withDefaults(defineProps<{ count?: number }>(), { count: 5 })
</script>
