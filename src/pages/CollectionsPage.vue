<template>
  <q-page class="q-pa-md">
    <div class="row items-center q-mb-lg">
      <div class="text-h5 text-weight-bold col">Collections</div>
      <q-btn flat no-caps icon="add" color="primary" label="New collection" @click="openCreate" />
    </div>

    <div v-if="cols.collections.length === 0" class="text-center q-mt-xl text-grey-6">
      <q-icon name="folder_open" size="64px" />
      <div class="q-mt-sm">No collections yet.</div>
      <div class="text-body2 q-mt-xs">Add a recipe to a collection from its recipe page.</div>
    </div>

    <q-card
      v-for="col in cols.collections"
      :key="col.id"
      flat
      bordered
      class="q-mb-sm cursor-pointer"
      @click="$router.push(`/collections/${col.id}`)"
    >
      <q-card-section class="q-py-sm">
        <div class="row items-center justify-between no-wrap">
          <div class="col">
            <div class="text-subtitle2 text-weight-medium">{{ col.name }}</div>
            <div class="text-caption text-grey-6">
              {{ col.variant_ids.length }} recipe{{ col.variant_ids.length !== 1 ? 's' : '' }}
            </div>
          </div>
          <q-btn
            flat
            round
            dense
            icon="more_vert"
            color="grey-5"
            size="sm"
            @click.stop="openMenu(col)"
          />
        </div>
      </q-card-section>
    </q-card>

    <!-- Create dialog -->
    <q-dialog v-model="createDialog.open">
      <q-card style="min-width: 280px">
        <q-card-section>
          <div class="text-subtitle1 text-weight-medium">New collection</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <q-input
            v-model="createDialog.name"
            outlined
            autofocus
            label="Collection name"
            placeholder="e.g. Handaan, Merienda, Quick meals"
            @keydown.enter="confirmCreate"
          />
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat no-caps label="Cancel" @click="createDialog.open = false" />
          <q-btn
            flat
            no-caps
            color="primary"
            label="Create"
            :disable="!createDialog.name.trim()"
            @click="confirmCreate"
          />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Edit/delete menu dialog -->
    <q-dialog v-model="menuDialog.open">
      <q-card style="min-width: 240px">
        <q-card-section class="q-pb-xs">
          <div class="text-subtitle2">{{ menuDialog.col?.name }}</div>
        </q-card-section>
        <q-list>
          <q-item clickable v-close-popup @click="openRename">
            <q-item-section avatar><q-icon name="edit" /></q-item-section>
            <q-item-section>Rename</q-item-section>
          </q-item>
          <q-item clickable v-close-popup class="text-negative" @click="confirmDelete">
            <q-item-section avatar><q-icon name="delete" color="negative" /></q-item-section>
            <q-item-section>Delete</q-item-section>
          </q-item>
        </q-list>
      </q-card>
    </q-dialog>

    <!-- Rename dialog -->
    <q-dialog v-model="renameDialog.open">
      <q-card style="min-width: 280px">
        <q-card-section>
          <div class="text-subtitle1 text-weight-medium">Rename collection</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <q-input
            v-model="renameDialog.name"
            outlined
            autofocus
            label="Name"
            @keydown.enter="confirmRename"
          />
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat no-caps label="Cancel" @click="renameDialog.open = false" />
          <q-btn
            flat
            no-caps
            color="primary"
            label="Save"
            :disable="!renameDialog.name.trim()"
            @click="confirmRename"
          />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { reactive } from 'vue'
import { useCollectionsStore } from '@/stores/collectionsStore'
import type { Collection } from '@/stores/collectionsStore'

const cols = useCollectionsStore()

// ── Create ────────────────────────────────────────────────────────────────────

const createDialog = reactive({ open: false, name: '' })

function openCreate(): void {
  createDialog.name = ''
  createDialog.open = true
}

async function confirmCreate(): Promise<void> {
  if (!createDialog.name.trim()) return
  await cols.create(createDialog.name)
  createDialog.open = false
}

// ── Menu ──────────────────────────────────────────────────────────────────────

const menuDialog = reactive({ open: false, col: null as Collection | null })

function openMenu(col: Collection): void {
  menuDialog.col = col
  menuDialog.open = true
}

// ── Rename ────────────────────────────────────────────────────────────────────

const renameDialog = reactive({ open: false, name: '' })

function openRename(): void {
  if (!menuDialog.col) return
  renameDialog.name = menuDialog.col.name
  renameDialog.open = true
}

function confirmRename(): void {
  if (!menuDialog.col || !renameDialog.name.trim()) return
  cols.rename(menuDialog.col.id, renameDialog.name)
  renameDialog.open = false
}

// ── Delete ────────────────────────────────────────────────────────────────────

function confirmDelete(): void {
  if (!menuDialog.col) return
  cols.remove(menuDialog.col.id)
}
</script>
