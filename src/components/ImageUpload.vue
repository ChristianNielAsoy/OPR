<template>
  <div class="chef-img-upload" :class="`chef-img-upload--${variant}`" @click="trigger">
    <q-img
      v-if="modelValue"
      :src="modelValue"
      :ratio="variant === 'hero' ? 16 / 9 : 1"
      fit="cover"
      class="full-width full-height"
    >
      <template #error>
        <div class="chef-img-upload__empty full-width full-height row items-center justify-center">
          <q-icon name="broken_image" color="grey-4" size="sm" />
        </div>
      </template>
      <div v-if="variant === 'hero'" class="absolute-bottom-right q-pa-xs">
        <div class="chef-img-upload__cam-badge row items-center justify-center">
          <q-icon name="photo_camera" color="white" size="16px" />
        </div>
      </div>
    </q-img>

    <div
      v-else
      class="chef-img-upload__empty full-width full-height row items-center justify-center"
      :class="variant === 'hero' ? 'column q-gutter-xs' : ''"
    >
      <q-icon
        :name="variant === 'hero' ? 'add_photo_alternate' : 'photo_camera'"
        :size="variant === 'hero' ? '36px' : '14px'"
        color="grey-4"
      />
      <div v-if="variant === 'hero'" class="text-caption text-grey-5">Add cover photo</div>
    </div>

    <q-linear-progress
      v-if="uploading"
      indeterminate
      absolute
      top
      color="primary"
      size="3px"
    />

    <input ref="fileInputRef" type="file" accept="image/*" class="chef-img-upload__input" @change="onFileChange" />
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { supabase } from '@/boot/supabase'
import { useQuasar } from 'quasar'

const props = withDefaults(
  defineProps<{
    modelValue: string | null
    bucket: string
    storagePath: string
    variant?: 'hero' | 'avatar'
  }>(),
  { variant: 'hero' },
)

const emit = defineEmits<{
  'update:modelValue': [url: string]
}>()

const $q = useQuasar()
const fileInputRef = ref<HTMLInputElement | null>(null)
const uploading = ref(false)

function trigger(): void {
  fileInputRef.value?.click()
}

async function onFileChange(e: Event): Promise<void> {
  const file = (e.target as HTMLInputElement).files?.[0]
  if (!file) return

  uploading.value = true
  const { error } = await supabase.storage
    .from(props.bucket)
    .upload(props.storagePath, file, { upsert: true, contentType: file.type })
  uploading.value = false

  if (error) {
    $q.notify({ type: 'negative', message: 'Image upload failed', icon: 'error' })
    return
  }

  const { data } = supabase.storage.from(props.bucket).getPublicUrl(props.storagePath)
  emit('update:modelValue', data.publicUrl)

  if (fileInputRef.value) fileInputRef.value.value = ''
}
</script>

<style scoped>
.chef-img-upload {
  position: relative;
  cursor: pointer;
  overflow: hidden;
  border-radius: 8px;
}

.chef-img-upload--hero {
  min-height: 180px;
  background: #f0f0f0;
  width: 100%;
}

.chef-img-upload--avatar {
  width: 32px;
  height: 32px;
  border-radius: 4px;
  background: #f0f0f0;
  flex-shrink: 0;
}

.chef-img-upload__empty {
  cursor: pointer;
}

.chef-img-upload__cam-badge {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: rgba(0, 0, 0, 0.45);
}

.chef-img-upload__input {
  display: none;
}
</style>
