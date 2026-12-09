<template>
  <div class="column items-center justify-center q-pa-xl text-center" style="min-height: 240px">
    <q-icon :name="icon" size="64px" color="grey-4" class="q-mb-md" />
    <div class="chef-page-title q-mb-xs" style="font-size: 18px">{{ title }}</div>
    <div class="chef-caption q-mb-lg">{{ subtitle }}</div>
    <q-btn
      v-if="actionLabel"
      unelevated
      color="primary"
      :label="actionLabel"
      style="border-radius: var(--chef-radius-pill)"
      @click="$emit('action')"
    />
  </div>
</template>

<script setup lang="ts">
defineProps<{
  icon: string
  title: string
  subtitle: string
  actionLabel?: string
}>()

defineEmits<{ action: [] }>()
</script>
