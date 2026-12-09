<template>
  <div class="chef-card q-pa-md q-mb-sm">
    <q-skeleton type="rect" height="3px" class="full-width q-mb-sm" animation="wave" />
    <div class="row items-center justify-between q-mb-xs">
      <q-skeleton type="text" width="55%" height="18px" animation="wave" />
      <q-skeleton type="circle" size="28px" animation="wave" />
    </div>
    <q-skeleton type="text" width="40%" height="14px" class="q-mb-sm" animation="wave" />
    <div class="row q-gutter-xs q-mb-sm">
      <q-skeleton v-for="n in 3" :key="n" type="QChip" width="58px" animation="wave" />
    </div>
    <div class="row q-gutter-xs">
      <q-skeleton type="QChip" width="45px" animation="wave" />
      <q-skeleton type="QChip" width="52px" animation="wave" />
    </div>
  </div>
</template>
