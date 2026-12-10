<template>
  <q-page class="q-pa-md">
    <!-- Loading skeleton -->
    <div v-if="loading" class="q-pa-xs">
      <q-skeleton type="text" width="30%" height="13px" class="q-mb-xs" animation="wave" />
      <q-skeleton type="text" width="70%" height="30px" class="q-mb-sm" animation="wave" />
      <div class="row q-gutter-xs q-mb-md">
        <q-skeleton v-for="n in 4" :key="n" type="QChip" width="62px" animation="wave" />
      </div>
      <q-skeleton type="text" width="40%" height="18px" class="q-mb-sm" animation="wave" />
      <q-list>
        <q-item v-for="n in 6" :key="n" class="q-px-none q-py-xs">
          <q-item-section side>
            <q-skeleton type="circle" size="20px" animation="wave" />
          </q-item-section>
          <q-item-section>
            <q-skeleton type="text" width="80%" height="16px" animation="wave" />
          </q-item-section>
        </q-item>
      </q-list>
      <q-skeleton type="text" width="40%" height="18px" class="q-mt-md q-mb-sm" animation="wave" />
      <q-skeleton
        v-for="n in 3"
        :key="n"
        type="text"
        width="95%"
        height="14px"
        class="q-mb-xs"
        animation="wave"
      />
    </div>

    <!-- Error -->
    <div v-else-if="error" class="text-center q-mt-xl text-negative">
      <q-icon name="error_outline" size="48px" />
      <div class="q-mt-sm">{{ error }}</div>
    </div>

    <template v-else-if="variant">
      <!-- Hero image -->
      <ImageUpload
        :model-value="variant.image_url"
        bucket="recipe-images"
        :storage-path="variantId"
        variant="hero"
        class="q-mb-md"
        @update:model-value="saveVariantImage"
      />

      <!-- Sibling variant switcher (F07) -->
      <div v-if="siblings.length > 1" class="q-mb-md q-gutter-xs">
        <q-chip
          v-for="s in siblings"
          :key="s.id"
          dense
          clickable
          :color="s.id === variantId ? 'primary' : undefined"
          :outline="s.id !== variantId"
          @click="switchVariant(s.id)"
        >
          {{ s.group_name ?? s.title }}
        </q-chip>
      </div>

      <!-- Dish + variant title -->
      <div class="q-mb-xs text-caption text-grey-6 text-uppercase">{{ variant.dish_name }}</div>
      <div class="text-h5 text-weight-bold q-mb-xs">{{ variant.title }}</div>

      <!-- Meta row -->
      <div class="row items-center q-gutter-sm q-mb-xs text-grey-7">
        <span v-if="variant.group_name">
          <q-icon name="place" size="14px" /> {{ variant.group_name }}
        </span>
        <span v-if="variant.time_mins">
          <q-icon name="schedule" size="14px" /> {{ variant.time_mins }} min
        </span>
        <span v-if="variant.technique">
          <q-icon name="local_fire_department" size="14px" /> {{ variant.technique }}
        </span>
        <StatusBadge :status="variant.status" />
        <q-badge v-if="variant.dish_category" color="grey-3" text-color="grey-7">
          {{ variant.dish_category }}
        </q-badge>
        <!-- Authenticity label (F34) — only shown when non-traditional -->
        <q-badge
          v-if="variant.authenticity && variant.authenticity !== 'traditional'"
          color="grey-3"
          text-color="grey-7"
          class="text-capitalize"
          >{{ variant.authenticity }}</q-badge
        >
        <!-- Favorite toggle (F31) -->
        <q-btn
          flat
          dense
          round
          :icon="isFav ? 'favorite' : 'favorite_border'"
          :color="isFav ? 'negative' : 'grey-5'"
          size="sm"
          @click="
            void haptics.impact('light')
            void toggleFav(variantId)
          "
        />
        <q-btn
          flat
          dense
          round
          icon="edit"
          color="grey-6"
          size="sm"
          @click="$router.push(`/variant/${variantId}/edit`)"
        />
      </div>

      <!-- Source URL -->
      <div v-if="variant.source_url" class="text-caption text-grey-6 q-mb-sm">
        Source:
        <a :href="variant.source_url" target="_blank" rel="noopener" class="text-primary">
          {{ variant.source_url }}
        </a>
      </div>

      <!-- Flavor tags -->
      <div v-if="variant.flavor_tags" class="q-mb-sm q-gutter-xs">
        <q-chip
          v-for="tag in variant.flavor_tags
            .split(',')
            .map((t) => t.trim())
            .filter(Boolean)"
          :key="tag"
          dense
          outline
          color="teal"
          size="sm"
        >
          {{ tag }}
        </q-chip>
      </div>

      <!-- Cultural context note (F47) — dish description -->
      <div v-if="variant.dish_description" class="text-body2 text-grey-7 q-mb-md">
        {{ variant.dish_description }}
      </div>

      <!-- Personal note (F32) — shown prominently -->
      <q-card v-if="noteBody" flat bordered class="bg-yellow-1 q-mb-md">
        <q-card-section class="q-py-sm">
          <div class="row items-start no-wrap q-gutter-xs">
            <q-icon name="sticky_note_2" color="warning" class="q-mt-xs" />
            <div class="text-body2 col cursor-pointer" @click="openNoteDialog">{{ noteBody }}</div>
            <q-btn
              flat
              dense
              round
              icon="check_circle_outline"
              color="positive"
              size="sm"
              @click="void resolveNoteAndClose()"
            >
              <q-tooltip>Mark as fixed</q-tooltip>
            </q-btn>
            <q-btn flat dense round icon="edit" color="grey-5" size="sm" @click="openNoteDialog" />
          </div>
        </q-card-section>
      </q-card>

      <!-- Why it matched (F05) -->
      <q-card v-if="matchResult" flat bordered class="bg-blue-1 q-mb-md">
        <q-card-section class="q-py-sm">
          <div class="text-caption text-weight-medium text-blue-9">Why it matched</div>
          <div class="text-body2 q-mt-xs">
            Have {{ haveCount }} of {{ totalRequired }} required ingredients
          </div>
          <!-- Missing chips — clickable to add to pantry (F17) -->
          <div v-if="matchResult.missing_names.length > 0" class="q-mt-xs">
            <span class="text-caption text-grey-7">Missing: </span>
            <q-chip
              v-for="name in matchResult.missing_names"
              :key="name"
              dense
              clickable
              color="negative"
              text-color="white"
              size="sm"
              @click="void addMissingToPantry(name)"
            >
              <q-icon name="add_circle" size="12px" class="q-mr-xs" />{{ name }}
            </q-chip>
          </div>
          <div v-if="matchResult.swap_names.length > 0" class="q-mt-xs">
            <span class="text-caption text-grey-7">Swaps used: </span>
            <q-chip
              v-for="name in matchResult.swap_names"
              :key="name"
              dense
              color="accent"
              text-color="white"
              size="sm"
              >{{ name }}</q-chip
            >
          </div>
        </q-card-section>
      </q-card>

      <!-- Cook history (F33) -->
      <q-expansion-item
        v-if="allCooks.length > 0"
        dense
        class="q-mb-md"
        header-class="q-px-none text-caption text-grey-6"
        :label="`Cooked ${allCooks.length}× — last ${lastCook?.cooked_on ?? ''}`"
        icon="restaurant"
      >
        <q-list dense class="q-pl-sm">
          <q-item v-for="cook in allCooks" :key="cook.id" class="q-px-none q-py-xs">
            <q-item-section>
              <div class="row items-center q-gutter-xs text-caption text-grey-7">
                <q-icon name="calendar_today" size="11px" />
                <span>{{ cook.cooked_on }}</span>
                <q-rating
                  v-if="cook.rating"
                  :model-value="cook.rating"
                  size="xs"
                  color="warning"
                  readonly
                />
                <span v-if="cook.note" class="text-italic text-grey-5">"{{ cook.note }}"</span>
              </div>
            </q-item-section>
            <q-item-section side>
              <q-btn
                flat
                round
                dense
                icon="close"
                color="grey-4"
                size="xs"
                @click="void deleteCook(cook.id)"
              >
                <q-tooltip>Remove this cook entry</q-tooltip>
              </q-btn>
            </q-item-section>
          </q-item>
        </q-list>
      </q-expansion-item>

      <!-- Servings stepper (F08) -->
      <div class="row items-center q-mb-md">
        <div class="text-subtitle2 col">Servings</div>
        <div class="row items-center q-gutter-sm">
          <q-btn round flat dense icon="remove" color="primary" @click="decrement" />
          <span class="text-h6" style="min-width: 32px; text-align: center">{{
            targetServings
          }}</span>
          <q-btn round flat dense icon="add" color="primary" @click="increment" />
        </div>
      </div>

      <!-- Segmented tabs -->
      <div class="q-pt-sm q-pb-xs">
        <div class="chef-segment">
          <button
            :class="['chef-seg-btn', { active: activeTab === 'ingredients' }]"
            @click="activeTab = 'ingredients'"
          >
            Ingredients
          </button>
          <button
            :class="['chef-seg-btn', { active: activeTab === 'steps' }]"
            @click="activeTab = 'steps'"
          >
            Steps
          </button>
        </div>
      </div>

      <transition name="fade" mode="out-in">
        <!-- Ingredients tab -->
        <div v-if="activeTab === 'ingredients'" key="ing">
          <q-banner
            v-if="outOfLinearRange"
            class="bg-orange-1 text-orange-9 q-mb-md rounded-borders"
            dense
          >
            <template #avatar><q-icon name="info" color="orange" /></template>
            Salt, spices, and cook time may not scale linearly at this ratio.
          </q-banner>

          <div class="row items-center q-mb-sm">
            <div class="text-subtitle1 text-weight-medium col">Ingredients</div>
            <q-btn
              v-if="anyPrepped"
              flat
              dense
              no-caps
              size="sm"
              color="grey-5"
              label="Reset"
              @click="preppedIds = []"
            />
            <!-- Unit guide (F41) -->
            <q-btn
              flat
              round
              dense
              icon="straighten"
              color="grey-5"
              size="sm"
              @click="unitGuideOpen = true"
            >
              <q-tooltip>Unit conversions</q-tooltip>
            </q-btn>
          </div>
          <div v-for="sec in ingredientSections" :key="sec.label ?? '_main'">
            <div
              v-if="sec.label"
              class="text-caption text-grey-6 text-uppercase q-mt-sm q-mb-xs q-pl-xs"
            >
              {{ sec.label }}
            </div>
            <q-list separator>
              <q-item v-for="ing in sec.items" :key="ing.id" class="q-px-none">
                <!-- Ingredient avatar -->
                <q-item-section side top style="padding-right: 4px; min-width: 36px">
                  <ImageUpload
                    :model-value="ing.image_url"
                    bucket="ingredient-images"
                    :storage-path="ing.id"
                    variant="avatar"
                    @update:model-value="url => saveIngredientImage(ing.id, url)"
                  />
                </q-item-section>

                <!-- Prep checkbox (F28) -->
                <q-item-section side top>
                  <q-checkbox
                    :model-value="preppedIds.includes(ing.id)"
                    color="positive"
                    dense
                    @update:model-value="togglePrepped(ing.id)"
                  />
                </q-item-section>

                <q-item-section :class="preppedIds.includes(ing.id) ? 'text-grey-4' : ''">
                  <q-item-label
                    :style="preppedIds.includes(ing.id) ? 'text-decoration: line-through' : ''"
                  >
                    <span class="text-weight-medium">{{ ing.display }}</span>
                    <span :class="appliedSwaps[ing.id] ? 'text-accent text-weight-medium' : ''">
                      {{ appliedSwaps[ing.id]?.name ?? ing.name }}
                    </span>
                    <span v-if="ing.prep_note" class="text-grey-6">, {{ ing.prep_note }}</span>
                    <q-badge
                      v-if="appliedSwaps[ing.id]"
                      color="accent"
                      text-color="white"
                      class="q-ml-xs"
                      size="xs"
                      >swap</q-badge
                    >
                    <!-- Saved swap indicator (F30) -->
                    <q-badge
                      v-if="appliedSwaps[ing.id] && savedSwaps[ing.id] === appliedSwaps[ing.id]?.id"
                      color="primary"
                      text-color="white"
                      class="q-ml-xs"
                      size="xs"
                      ><q-icon name="bookmark" size="10px"
                    /></q-badge>
                    <q-badge v-if="ing.optional" color="grey-4" text-color="grey-8" class="q-ml-xs"
                      >optional</q-badge
                    >
                  </q-item-label>
                  <q-item-label v-if="appliedSwaps[ing.id]" caption>
                    <span class="text-grey-6">original: {{ ing.name }}</span>
                    <q-btn
                      flat
                      dense
                      size="xs"
                      color="primary"
                      label="undo"
                      class="q-ml-xs"
                      @click="undoSwap(ing.id)"
                    />
                  </q-item-label>
                  <q-item-label v-if="ing.warn_linear" caption class="text-orange-8">
                    may not scale linearly
                  </q-item-label>
                  <!-- Where to find it (F27) -->
                  <q-item-label v-if="ing.where_to_find" caption class="text-grey-5">
                    <q-icon name="store" size="12px" /> {{ ing.where_to_find }}
                  </q-item-label>
                </q-item-section>

                <!-- Swap icon (F09) -->
                <q-item-section v-if="hasSwaps(ing.id)" side>
                  <q-btn
                    flat
                    round
                    dense
                    icon="swap_horiz"
                    :color="appliedSwaps[ing.id] ? 'accent' : 'grey-6'"
                    size="sm"
                    @click="openSwapDialog(ing.id, ing.name)"
                  />
                </q-item-section>
              </q-item>
            </q-list>
          </div>

          <!-- Add missing to grocery list (F29) -->
          <q-btn
            v-if="matchResult && matchResult.missing_names.length > 0"
            flat
            no-caps
            icon="add_shopping_cart"
            color="grey-7"
            label="Add missing to grocery list"
            class="q-mt-sm full-width"
            @click="addMissingToGrocery"
          />
        </div>

        <!-- Steps tab -->
        <div v-else key="steps">
          <div v-for="step in variant.steps" :key="step.step_order" class="row q-mb-md">
            <div class="text-h6 text-grey-5 q-mr-md" style="min-width: 28px">
              {{ step.step_order }}
            </div>
            <div class="col">
              <div class="text-body1">{{ step.body }}</div>
              <!-- Step timer (auto-detected duration) -->
              <div v-if="parsedStepDuration(step.body) !== null" class="chef-timer-card q-mt-xs">
                <div class="row items-center q-gutter-sm">
                  <span
                    class="text-h6 text-weight-bold"
                    :class="isStepTimerCritical(step.step_order) ? 'text-negative' : 'text-primary'"
                  >
                    {{ formatStepTimer(step.step_order, step.body) }}
                  </span>
                  <q-btn
                    v-if="!isStepTimerRunning(step.step_order)"
                    flat
                    dense
                    round
                    icon="play_arrow"
                    color="primary"
                    size="sm"
                    @click="startStepTimer(step.step_order, step.body)"
                  />
                  <q-btn
                    v-else
                    flat
                    dense
                    round
                    icon="pause"
                    color="primary"
                    size="sm"
                    @click="pauseStepTimer(step.step_order)"
                  />
                  <q-btn
                    flat
                    dense
                    round
                    icon="restart_alt"
                    color="grey-5"
                    size="sm"
                    @click="resetStepTimer(step.step_order, step.body)"
                  />
                </div>
              </div>
            </div>
          </div>

          <!-- Cook FAB -->
          <div v-if="variant.steps.length > 0" class="row justify-center q-mt-md q-mb-lg">
            <q-btn
              unelevated
              rounded
              color="primary"
              icon="restaurant_menu"
              label="Cook"
              @click="enterCookMode()"
            />
          </div>
        </div>
      </transition>

      <!-- Action row -->
      <q-separator class="q-my-md" />
      <div class="row q-gutter-sm">
        <q-btn
          flat
          no-caps
          icon="check_circle"
          color="positive"
          label="Cooked!"
          class="col"
          @click="void quickLogCook()"
        >
          <q-tooltip>Log today's cook with no details</q-tooltip>
        </q-btn>
        <q-btn
          flat
          no-caps
          icon="restaurant"
          color="grey-7"
          label="Log cook"
          class="col"
          @click="openLogDialog"
        />
        <q-btn
          flat
          no-caps
          :icon="noteBody ? 'edit_note' : 'note_add'"
          color="grey-7"
          :label="noteBody ? 'Note' : 'Note'"
          class="col"
          @click="openNoteDialog"
        />
        <!-- Collections (F44) -->
        <q-btn
          flat
          no-caps
          icon="folder_special"
          :color="inAnyCollection ? 'accent' : 'grey-7'"
          label="Collect"
          class="col"
          @click="collectionPickerOpen = true"
        />
        <!-- Planner (F51) -->
        <q-btn
          flat
          no-caps
          icon="event_note"
          color="grey-7"
          label="Plan"
          class="col"
          @click="plannerDialogOpen = true"
        />
        <q-btn-dropdown flat no-caps icon="download" color="grey-7" label="Export">
          <q-list>
            <q-item clickable v-close-popup @click="exportJson">
              <q-item-section><q-item-label>JSON file</q-item-label></q-item-section>
            </q-item>
            <q-item clickable v-close-popup @click="exportMarkdown">
              <q-item-section><q-item-label>Markdown (copy)</q-item-label></q-item-section>
            </q-item>
          </q-list>
        </q-btn-dropdown>
      </div>

      <!-- Attribution (F25) -->
      <div class="text-caption text-grey-5 q-mt-md">
        Regional attribution is approximate where cultures overlap.
      </div>

      <!-- Similar recipes (F23) -->
      <div v-if="similarVariants.length > 0" class="q-mt-lg">
        <div class="text-subtitle2 q-mb-sm">More like this</div>
        <q-card
          v-for="sv in similarVariants"
          :key="sv.id"
          flat
          bordered
          clickable
          class="q-mb-sm cursor-pointer"
          @click="goToVariant(sv.id)"
        >
          <q-card-section class="q-py-sm">
            <div class="row items-center justify-between no-wrap">
              <div class="col">
                <div class="text-weight-medium">{{ sv.dish_name }}</div>
                <div class="text-caption text-grey-6">{{ sv.title }}</div>
                <div v-if="sv.group_name" class="text-caption text-grey-5">
                  <q-icon name="place" size="11px" /> {{ sv.group_name }}
                </div>
              </div>
              <q-chip dense color="grey-2" text-color="grey-7" size="sm">
                {{ sv.overlap }} shared
              </q-chip>
            </div>
          </q-card-section>
        </q-card>
      </div>
    </template>

    <!-- Collection picker dialog (F44) -->
    <q-dialog v-model="collectionPickerOpen" position="bottom">
      <q-card style="min-width: 300px; max-width: 480px; width: 100%">
        <q-card-section class="q-pb-xs">
          <div class="text-subtitle1 text-weight-medium">Save to collection</div>
        </q-card-section>
        <q-list>
          <q-item v-if="collectionsStore.collections.length === 0" class="text-grey-6">
            <q-item-section>No collections yet. Create one below.</q-item-section>
          </q-item>
          <q-item
            v-for="col in collectionsStore.collections"
            :key="col.id"
            clickable
            @click="toggleCollection(col.id)"
          >
            <q-item-section avatar>
              <q-icon
                :name="collectionsStore.hasVariant(col.id, variantId) ? 'folder_special' : 'folder'"
                :color="collectionsStore.hasVariant(col.id, variantId) ? 'accent' : 'grey-5'"
              />
            </q-item-section>
            <q-item-section>{{ col.name }}</q-item-section>
            <q-item-section side>
              <q-icon
                v-if="collectionsStore.hasVariant(col.id, variantId)"
                name="check"
                color="positive"
              />
            </q-item-section>
          </q-item>
        </q-list>
        <q-card-actions class="q-pa-sm">
          <q-input
            v-model="newCollectionName"
            outlined
            dense
            placeholder="Create new collection..."
            class="col"
            @keydown.enter="createAndAdd"
          />
          <q-btn
            flat
            dense
            no-caps
            icon="add"
            color="primary"
            :disable="!newCollectionName.trim()"
            @click="createAndAdd"
          />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Planner day picker dialog (F51) -->
    <q-dialog v-model="plannerDialogOpen" position="bottom">
      <q-card style="width: 100%; max-width: 480px">
        <q-card-section class="q-pb-sm">
          <div class="text-h6">Add to meal planner</div>
        </q-card-section>
        <q-list>
          <q-item
            v-for="(label, idx) in plannerStore.dayLabels"
            :key="label"
            clickable
            @click="addToPlanner(idx)"
          >
            <q-item-section avatar>
              <q-icon name="event" color="primary" />
            </q-item-section>
            <q-item-section>{{ label }}</q-item-section>
            <q-item-section side>
              <q-badge v-if="plannerStore.getMeals(idx).length > 0" color="grey-5">
                {{ plannerStore.getMeals(idx).length }}
              </q-badge>
            </q-item-section>
          </q-item>
        </q-list>
        <q-card-actions align="right">
          <q-btn flat no-caps label="Cancel" v-close-popup />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Cook mode overlay (F39) -->
    <div
      v-if="cookMode && variant"
      class="fixed-full column items-center justify-center q-pa-xl"
      style="z-index: 100; overflow-y: auto; background: #1c1410; color: #f5ede0"
    >
      <div class="text-caption q-mb-sm" style="color: rgba(245, 237, 224, 0.6)">
        Step {{ currentStep + 1 }} of {{ variant.steps.length }}
      </div>
      <q-linear-progress
        :value="(currentStep + 1) / variant.steps.length"
        color="primary"
        size="6px"
        class="q-mb-xl"
        style="max-width: 480px; width: 100%"
      />
      <div class="text-h5 text-center q-mb-xl" style="max-width: 600px">
        {{ variant.steps[currentStep]?.body }}
      </div>

      <!-- Cook timer -->
      <div class="q-mb-lg text-center">
        <div v-if="timerSecs > 0" class="q-mb-sm">
          <div
            class="text-h4 text-weight-bold"
            :class="timerSecs <= 10 ? 'text-negative' : 'text-primary'"
          >
            {{ timerDisplay }}
          </div>
          <div class="q-gutter-sm q-mt-xs">
            <q-btn
              flat
              dense
              no-caps
              size="sm"
              :icon="timerRunning ? 'pause' : 'play_arrow'"
              :label="timerRunning ? 'Pause' : 'Resume'"
              color="primary"
              @click="toggleTimer"
            />
            <q-btn
              flat
              dense
              no-caps
              size="sm"
              icon="stop"
              label="Stop"
              color="grey-4"
              @click="stopTimer"
            />
          </div>
        </div>
        <div v-else class="q-gutter-xs">
          <div class="text-caption q-mb-xs" style="color: rgba(245, 237, 224, 0.6)">Set timer:</div>
          <q-btn
            v-for="mins in [5, 10, 15, 30]"
            :key="mins"
            outline
            dense
            no-caps
            size="sm"
            color="primary"
            :label="`${mins}m`"
            @click="startTimer(mins * 60)"
          />
          <q-btn
            outline
            dense
            no-caps
            size="sm"
            color="grey-7"
            label="Custom"
            @click="timerPickerOpen = true"
          />
        </div>
      </div>

      <div class="row q-gutter-md">
        <q-btn v-if="currentStep > 0" flat icon="arrow_back" label="Prev" @click="prevStep" />
        <q-btn
          v-if="currentStep < variant.steps.length - 1"
          unelevated
          color="primary"
          icon-right="arrow_forward"
          label="Next step"
          @click="nextStep"
        />
        <q-btn
          v-else
          unelevated
          color="positive"
          icon="check_circle"
          label="All done!"
          @click="
            cookMode = false
            stopTimer()
            wl.release()
            openLogDialog()
          "
        />
      </div>
      <q-btn
        flat
        dense
        size="sm"
        color="grey-3"
        label="Exit cook mode"
        class="q-mt-xl"
        @click="
          cookMode = false
          stopTimer()
          wl.release()
        "
      />

      <!-- Custom timer dialog -->
      <q-dialog v-model="timerPickerOpen">
        <q-card style="min-width: 240px">
          <q-card-section class="q-pb-xs">
            <div class="text-subtitle1">Set timer</div>
          </q-card-section>
          <q-card-section>
            <div class="row q-gutter-sm items-center">
              <q-input
                v-model.number="customMinutes"
                outlined
                dense
                type="number"
                min="1"
                max="120"
                label="Minutes"
                class="col"
              />
            </div>
          </q-card-section>
          <q-card-actions align="right">
            <q-btn flat label="Cancel" v-close-popup />
            <q-btn
              flat
              label="Start"
              color="primary"
              v-close-popup
              @click="startTimer((customMinutes || 1) * 60)"
            />
          </q-card-actions>
        </q-card>
      </q-dialog>
    </div>

    <!-- ── Dialogs ─────────────────────────────────────────────────────────── -->

    <!-- Swap dialog (F09 + F30 saved swaps) -->
    <q-dialog v-model="swapDialog.open" position="bottom">
      <q-card style="width: 100%; border-radius: 16px 16px 0 0">
        <q-card-section class="q-pb-sm">
          <div class="text-h6">Swap {{ swapDialog.ingredientName }}</div>
          <div class="text-caption text-grey-6">Tap to use · bookmark to save as default (F30)</div>
        </q-card-section>
        <q-list separator>
          <q-item
            v-for="opt in swapDialog.options"
            :key="opt.substitute_id"
            clickable
            @click="
              applySwap(swapDialog.ingredientId, opt)
              swapDialog.open = false
            "
          >
            <q-item-section>
              <q-item-label class="text-weight-medium">{{ opt.substitute_name }}</q-item-label>
              <q-item-label v-if="opt.effect_note" caption>{{ opt.effect_note }}</q-item-label>
              <q-item-label v-if="opt.ratio && opt.ratio !== 1" caption>
                Use {{ opt.ratio }}x the amount
              </q-item-label>
            </q-item-section>
            <q-item-section side>
              <div class="column items-end q-gutter-xs">
                <q-badge :color="qualityColor(opt.quality)" :label="opt.quality" />
                <q-btn
                  flat
                  round
                  dense
                  size="xs"
                  :icon="
                    savedSwaps[swapDialog.ingredientId] === opt.substitute_id
                      ? 'bookmark'
                      : 'bookmark_border'
                  "
                  :color="
                    savedSwaps[swapDialog.ingredientId] === opt.substitute_id ? 'primary' : 'grey-5'
                  "
                  @click.stop="void toggleSavedSwap(swapDialog.ingredientId, opt)"
                />
              </div>
            </q-item-section>
          </q-item>
        </q-list>
        <q-card-actions>
          <q-btn flat label="Cancel" v-close-popup class="full-width" />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Unit guide dialog (F41) -->
    <q-dialog v-model="unitGuideOpen">
      <q-card style="min-width: 280px">
        <q-card-section>
          <div class="text-h6">Unit Guide</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <div class="text-caption text-grey-6 q-mb-xs">Volume</div>
          <q-list dense>
            <q-item v-for="row in unitGuide.volume" :key="row.from" class="q-px-none">
              <q-item-section>
                <q-item-label class="text-weight-medium">{{ row.from }}</q-item-label>
              </q-item-section>
              <q-item-section side>
                <q-item-label caption>{{ row.to }}</q-item-label>
              </q-item-section>
            </q-item>
          </q-list>
          <q-separator class="q-my-sm" />
          <div class="text-caption text-grey-6 q-mb-xs">Weight</div>
          <q-list dense>
            <q-item v-for="row in unitGuide.weight" :key="row.from" class="q-px-none">
              <q-item-section>
                <q-item-label class="text-weight-medium">{{ row.from }}</q-item-label>
              </q-item-section>
              <q-item-section side>
                <q-item-label caption>{{ row.to }}</q-item-label>
              </q-item-section>
            </q-item>
          </q-list>
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat label="Close" v-close-popup />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Log cook dialog (F33) -->
    <q-dialog v-model="logDialog.open" position="bottom">
      <q-card style="width: 100%; max-width: 480px">
        <q-card-section>
          <div class="text-h6">Log a cook</div>
        </q-card-section>
        <q-card-section class="q-pt-none">
          <q-input
            v-model="logDialog.date"
            outlined
            dense
            label="Date"
            type="date"
            class="q-mb-sm"
          />
          <div class="q-mb-sm">
            <div class="text-caption text-grey-6 q-mb-xs">Rating (optional)</div>
            <q-rating v-model="logDialog.rating" size="sm" color="warning" :max="5" />
          </div>
          <q-input
            v-model="logDialog.note"
            outlined
            dense
            label="Note (optional)"
            type="textarea"
            autogrow
          />
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat label="Cancel" v-close-popup />
          <q-btn flat label="Save" color="primary" @click="void saveLog()" />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <!-- Notes dialog (F32) -->
    <q-dialog v-model="noteDialog.open" position="bottom">
      <q-card style="width: 100%; max-width: 480px">
        <q-card-section class="q-pb-xs">
          <div class="text-h6">Your note</div>
        </q-card-section>
        <q-card-section class="q-py-xs">
          <div class="text-caption text-grey-6 q-mb-xs">What went wrong? (optional)</div>
          <div class="q-gutter-xs">
            <q-chip
              v-for="chip in NOTE_CHIPS"
              :key="chip.kind"
              dense
              clickable
              :color="noteDialog.kind === chip.kind ? 'warning' : undefined"
              :outline="noteDialog.kind !== chip.kind"
              @click="selectNoteChip(chip.kind)"
            >
              {{ chip.label }}
            </q-chip>
          </div>
        </q-card-section>
        <q-card-section class="q-pt-xs">
          <q-input
            v-model="noteDialog.text"
            outlined
            type="textarea"
            autogrow
            label="Details (optional)"
            hint="Shown at the top next time you open this recipe"
          />
        </q-card-section>
        <q-card-actions>
          <q-btn
            v-if="noteId"
            flat
            label="Delete"
            color="negative"
            @click="void deleteNoteAndClose()"
          />
          <q-space />
          <q-btn flat label="Cancel" v-close-popup />
          <q-btn
            flat
            label="Save"
            color="primary"
            :disable="!noteDialog.text.trim() && noteDialog.kind === 'general'"
            @click="void saveNoteAndClose()"
          />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup lang="ts">
import { ref, computed, reactive, watch, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import { supabase } from '@/boot/supabase'
import { useMatchStore } from '@/stores/matchStore'
import { useGroceryStore } from '@/stores/groceryStore'
import { usePantryStore } from '@/stores/pantryStore'
import { useFavorites } from '@/composables/useFavorites'
import { useCookedLog } from '@/composables/useCookedLog'
import { useVariantNotes } from '@/composables/useVariantNotes'
import { useSavedSwaps } from '@/composables/useSavedSwaps'
import { useCollectionsStore } from '@/stores/collectionsStore'
import { usePlannerStore } from '@/stores/plannerStore'
import { scaleIngredient } from '@/composables/useServingsScaler'
import type { ScalableIngredient, ScaledIngredient } from '@/composables/useServingsScaler'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'
import StatusBadge from '@/components/StatusBadge.vue'
import ImageUpload from '@/components/ImageUpload.vue'
import { useWakeLock } from '@/composables/useWakeLock'
import { useHaptics } from '@/composables/useHaptics'

type FullScaledIngredient = ScaledIngredient & {
  prep_note: string | null
  optional: boolean
  where_to_find: string | null
  section: string | null
  image_url: string | null
}

// ── Types ─────────────────────────────────────────────────────────────────────

interface VariantIngredient extends ScalableIngredient {
  prep_note: string | null
  optional: boolean
  where_to_find: string | null
  section: string | null
  image_url: string | null
}

interface VariantDetail {
  id: string
  title: string
  dish_name: string
  dish_description: string | null
  dish_category: string | null
  dish_id: string
  group_name: string | null
  base_servings: number
  time_mins: number | null
  technique: string | null
  status: string
  authenticity: string | null
  source_url: string | null
  flavor_tags: string | null
  image_url: string | null
  ingredients: VariantIngredient[]
  steps: { step_order: number; body: string }[]
}

interface Sibling {
  id: string
  title: string
  group_name: string | null
}

interface SwapOption {
  substitute_id: string
  substitute_name: string
  ratio: number | null
  quality: string
  effect_note: string | null
}

interface AppliedSwap {
  id: string
  name: string
  ratio: number | null
}

interface SimilarVariant {
  id: string
  title: string
  dish_name: string
  group_name: string | null
  overlap: number
}

// ── Setup ─────────────────────────────────────────────────────────────────────

const $q = useQuasar()
const route = useRoute()
const router = useRouter()
const matchStore = useMatchStore()
const grocery = useGroceryStore()
const pantry = usePantryStore()

const collectionsStore = useCollectionsStore()
const { isFav, fetchFav, toggleFav } = useFavorites()
const { lastCook, allCooks, fetchAllCooks, logCook, deleteCook } = useCookedLog()
const { noteBody, noteId, noteKind, fetchNote, saveNote, resolveNote, deleteNote } =
  useVariantNotes()
const { savedSwaps, fetchSavedSwaps, saveSwap, removeSavedSwap } = useSavedSwaps()

const variantId = computed(() => route.params['id'] as string)

// ── State ─────────────────────────────────────────────────────────────────────

const variant = ref<VariantDetail | null>(null)
const siblings = ref<Sibling[]>([])
const loading = ref(true)
const error = ref<string | null>(null)
const similarVariants = ref<SimilarVariant[]>([])
const activeTab = ref<'ingredients' | 'steps'>('ingredients')

// Step timers (steps tab inline timers)
interface StepTimerState {
  durationSecs: number
  remaining: number
  running: boolean
}
const stepTimers = ref<Record<number, StepTimerState>>({})
const stepTimerIntervals: Record<number, ReturnType<typeof setInterval>> = {}

const swapsMap = reactive<Record<string, SwapOption[]>>({})
const appliedSwaps = reactive<Record<string, AppliedSwap>>({})
const swapDialog = reactive({
  open: false,
  ingredientId: '',
  ingredientName: '',
  options: [] as SwapOption[],
})

// Prep checklist (F28) — resets on variant load
const preppedIds = ref<string[]>([])
const anyPrepped = computed(() => preppedIds.value.length > 0)

function togglePrepped(id: string): void {
  const idx = preppedIds.value.indexOf(id)
  if (idx === -1) preppedIds.value.push(id)
  else preppedIds.value.splice(idx, 1)
}

// Log cook dialog (F33)
const logDialog = reactive({
  open: false,
  date: new Date().toISOString().slice(0, 10),
  rating: 0,
  note: '',
})

// Notes dialog (F32)
const noteDialog = reactive({ open: false, text: '', kind: 'general' })

const NOTE_CHIPS: { kind: string; label: string }[] = [
  { kind: 'too_salty', label: 'Too salty' },
  { kind: 'too_sour', label: 'Too sour' },
  { kind: 'too_sweet', label: 'Too sweet' },
  { kind: 'too_spicy', label: 'Too spicy' },
  { kind: 'bland', label: 'Bland' },
  { kind: 'overcooked', label: 'Overcooked' },
  { kind: 'undercooked', label: 'Undercooked' },
  { kind: 'too_much', label: 'Too much of…' },
]

function selectNoteChip(kind: string): void {
  noteDialog.kind = noteDialog.kind === kind ? 'general' : kind
}

// Planner (F51)
const plannerStore = usePlannerStore()
const plannerDialogOpen = ref(false)
const wl = useWakeLock()
const haptics = useHaptics()

function addToPlanner(dayIndex: number): void {
  if (!variant.value) return
  plannerStore.addMeal(dayIndex, {
    variant_id: variantId.value,
    dish_name: variant.value.dish_name,
    variant_title: variant.value.title,
  })
  plannerDialogOpen.value = false
  $q.notify({
    type: 'positive',
    message: `Added to ${plannerStore.dayLabels[dayIndex]}`,
    icon: 'event_note',
  })
}

// Collections (F44)
const collectionPickerOpen = ref(false)
const newCollectionName = ref('')
const inAnyCollection = computed(
  () => collectionsStore.collectionsForVariant(variantId.value).length > 0,
)

async function toggleCollection(colId: string): Promise<void> {
  if (collectionsStore.hasVariant(colId, variantId.value)) {
    await collectionsStore.removeVariant(colId, variantId.value)
  } else {
    await collectionsStore.addVariant(colId, variantId.value)
  }
}

async function createAndAdd(): Promise<void> {
  if (!newCollectionName.value.trim()) return
  const col = await collectionsStore.create(newCollectionName.value)
  await collectionsStore.addVariant(col.id, variantId.value)
  newCollectionName.value = ''
}

// Cook mode (F39)
const cookMode = ref(false)

// Cook timer
const timerSecs = ref(0)
const timerRunning = ref(false)
const timerPickerOpen = ref(false)
const customMinutes = ref(5)
let timerInterval: ReturnType<typeof setInterval> | null = null

const timerDisplay = computed(() => {
  const m = Math.floor(timerSecs.value / 60)
  const s = timerSecs.value % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
})

function startTimer(seconds: number): void {
  stopTimer()
  timerSecs.value = seconds
  timerRunning.value = true
  timerInterval = setInterval(() => {
    if (timerSecs.value <= 0) {
      stopTimer()
      void haptics.impact('medium')
      $q.notify({ type: 'positive', message: 'Timer done!', icon: 'alarm', timeout: 5000 })
      return
    }
    timerSecs.value--
  }, 1000)
}

function toggleTimer(): void {
  if (timerRunning.value) {
    clearInterval(timerInterval!)
    timerInterval = null
    timerRunning.value = false
  } else if (timerSecs.value > 0) {
    timerRunning.value = true
    timerInterval = setInterval(() => {
      if (timerSecs.value <= 0) {
        stopTimer()
        $q.notify({ type: 'positive', message: 'Timer done!', icon: 'alarm', timeout: 5000 })
        return
      }
      timerSecs.value--
    }, 1000)
  }
}

function stopTimer(): void {
  if (timerInterval) clearInterval(timerInterval)
  timerInterval = null
  timerRunning.value = false
  timerSecs.value = 0
}

function nextStep(): void {
  currentStep.value++
  stopTimer()
}

function prevStep(): void {
  currentStep.value--
  stopTimer()
}

// Step timers (steps tab)
function parsedStepDuration(body: string): number | null {
  const match = /(\d+)\s*(?:min(?:ute)?s?)/i.exec(body)
  return match ? parseInt(match[1]!) * 60 : null
}

function isStepTimerRunning(stepOrder: number): boolean {
  return stepTimers.value[stepOrder]?.running ?? false
}

function isStepTimerCritical(stepOrder: number): boolean {
  const t = stepTimers.value[stepOrder]
  return t ? t.remaining <= 10 && t.remaining > 0 : false
}

function formatStepTimer(stepOrder: number, body: string): string {
  const t = stepTimers.value[stepOrder]
  const secs = t ? t.remaining : (parsedStepDuration(body) ?? 0)
  const m = Math.floor(secs / 60)
  const s = secs % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function startStepTimer(stepOrder: number, body: string): void {
  if (stepTimerIntervals[stepOrder]) {
    clearInterval(stepTimerIntervals[stepOrder])
    delete stepTimerIntervals[stepOrder]
  }
  const duration = parsedStepDuration(body) ?? 0
  const existing = stepTimers.value[stepOrder]
  const remaining = existing && existing.remaining > 0 ? existing.remaining : duration
  stepTimers.value = {
    ...stepTimers.value,
    [stepOrder]: { durationSecs: duration, remaining, running: true },
  }
  stepTimerIntervals[stepOrder] = setInterval(() => {
    const t = stepTimers.value[stepOrder]
    if (!t) return
    if (t.remaining <= 0) {
      pauseStepTimer(stepOrder)
      void haptics.impact('medium')
      $q.notify({
        type: 'positive',
        message: `Step ${stepOrder} timer done!`,
        icon: 'alarm',
        timeout: 5000,
      })
      return
    }
    stepTimers.value = { ...stepTimers.value, [stepOrder]: { ...t, remaining: t.remaining - 1 } }
  }, 1000)
  void wl.request()
}

function pauseStepTimer(stepOrder: number): void {
  if (stepTimerIntervals[stepOrder]) {
    clearInterval(stepTimerIntervals[stepOrder])
    delete stepTimerIntervals[stepOrder]
  }
  const t = stepTimers.value[stepOrder]
  if (t) stepTimers.value = { ...stepTimers.value, [stepOrder]: { ...t, running: false } }
}

function resetStepTimer(stepOrder: number, body: string): void {
  if (stepTimerIntervals[stepOrder]) {
    clearInterval(stepTimerIntervals[stepOrder])
    delete stepTimerIntervals[stepOrder]
  }
  const duration = parsedStepDuration(body) ?? 0
  stepTimers.value = {
    ...stepTimers.value,
    [stepOrder]: { durationSecs: duration, remaining: duration, running: false },
  }
}

// Unit guide (F41)
const unitGuideOpen = ref(false)
const unitGuide = {
  volume: [
    { from: '1 cup', to: '240 ml · 16 tbsp · 48 tsp' },
    { from: '1 tbsp', to: '15 ml · 3 tsp' },
    { from: '1 tsp', to: '5 ml' },
    { from: '1 liter', to: '1000 ml · ~4 cups' },
  ],
  weight: [
    { from: '1 kg', to: '1000 g · 2.2 lbs' },
    { from: '1 lb', to: '454 g · 16 oz' },
    { from: '1 oz', to: '28 g' },
    { from: '100 g rice', to: '~½ cup (raw)' },
    { from: '100 g flour', to: '~¾ cup' },
  ],
}
const currentStep = ref(0)

function enterCookMode(): void {
  currentStep.value = 0
  cookMode.value = true
  void wl.request()
}

// ── Scaling (F08) ─────────────────────────────────────────────────────────────

const targetServings = ref(4)
const multiplier = computed(() =>
  variant.value ? targetServings.value / variant.value.base_servings : 1,
)
const outOfLinearRange = computed(() => multiplier.value < 0.5 || multiplier.value > 2)
function increment(): void {
  targetServings.value++
}
function decrement(): void {
  if (targetServings.value > 1) targetServings.value--
}

const scaledIngredients = computed((): FullScaledIngredient[] => {
  if (!variant.value) return []
  return variant.value.ingredients.map((ing) => {
    const swap = appliedSwaps[ing.id]
    const effective =
      swap && swap.ratio != null && ing.qty != null ? { ...ing, qty: ing.qty * swap.ratio } : ing
    return {
      ...(scaleIngredient(effective, multiplier.value, outOfLinearRange.value) as ScaledIngredient),
      prep_note: ing.prep_note,
      optional: ing.optional,
      where_to_find: ing.where_to_find,
      section: ing.section,
      image_url: ing.image_url,
    }
  })
})

const ingredientSections = computed(
  (): { label: string | null; items: FullScaledIngredient[] }[] => {
    const list = scaledIngredients.value
    const hasSection = list.some((i) => i.section)
    if (!hasSection) return [{ label: null, items: list }]
    const map = new Map<string | null, FullScaledIngredient[]>()
    for (const ing of list) {
      const key = ing.section ?? null
      if (!map.has(key)) map.set(key, [])
      map.get(key)!.push(ing)
    }
    return [...map.entries()].map(([label, items]) => ({ label, items }))
  },
)

// ── Match result (F05) ───────────────────────────────────────────────────────

const matchResult = computed(() => matchStore.getByVariantId(variantId.value))
const totalRequired = computed(
  () => variant.value?.ingredients.filter((i) => !i.optional).length ?? 0,
)
const haveCount = computed(() => {
  if (!matchResult.value) return 0
  return totalRequired.value - matchResult.value.missing_count
})

// ── Sibling switcher (F07) ───────────────────────────────────────────────────

function switchVariant(id: string): void {
  if (id !== variantId.value) void router.replace(`/variant/${id}`)
}

function goToVariant(id: string): void {
  void router.push(`/variant/${id}`)
}

// ── Swap helpers (F09 + F30) ─────────────────────────────────────────────────

function hasSwaps(id: string): boolean {
  return (swapsMap[id]?.length ?? 0) > 0
}

function openSwapDialog(id: string, name: string): void {
  swapDialog.ingredientId = id
  swapDialog.ingredientName = name
  swapDialog.options = swapsMap[id] ?? []
  swapDialog.open = true
}

function applySwap(ingredientId: string, opt: SwapOption): void {
  appliedSwaps[ingredientId] = {
    id: opt.substitute_id,
    name: opt.substitute_name,
    ratio: opt.ratio,
  }
}

function undoSwap(ingredientId: string): void {
  delete appliedSwaps[ingredientId]
}

function qualityColor(q: string): string {
  return q === 'exact' ? 'positive' : q === 'good' ? 'primary' : 'warning'
}

async function toggleSavedSwap(ingredientId: string, opt: SwapOption): Promise<void> {
  if (savedSwaps.value[ingredientId] === opt.substitute_id) {
    await removeSavedSwap(ingredientId)
  } else {
    await saveSwap(ingredientId, opt.substitute_id)
    $q.notify({
      type: 'positive',
      message: `${opt.substitute_name} saved as default`,
      icon: 'bookmark',
    })
  }
}

// ── "I have it" — add missing ingredient to pantry (F17) ─────────────────────

async function addMissingToPantry(name: string): Promise<void> {
  const ing = variant.value?.ingredients.find((i) => i.name === name)
  if (!ing) return
  await pantry.addItem({ id: ing.id, name: ing.name } as IngredientSearchResult)
  $q.notify({ type: 'positive', message: `${name} added to pantry`, icon: 'check' })
}

// ── Grocery list (F29) ───────────────────────────────────────────────────────

function addMissingToGrocery(): void {
  if (!matchResult.value || !variant.value) return
  grocery.addMany(matchResult.value.missing_names, variant.value.title)
  void haptics.impact('light')
  $q.notify({ type: 'positive', message: 'Added to grocery list', icon: 'add_shopping_cart' })
}

// ── Image upload handlers ────────────────────────────────────────────────────

async function saveVariantImage(url: string): Promise<void> {
  if (!variant.value) return
  variant.value.image_url = url
  await supabase.from('variants').update({ image_url: url }).eq('id', variantId.value)
}

async function saveIngredientImage(ingredientId: string, url: string): Promise<void> {
  const ing = variant.value?.ingredients.find((i) => i.id === ingredientId)
  if (ing) ing.image_url = url
  await supabase.from('ingredient_master').update({ image_url: url }).eq('id', ingredientId)
}

// ── Cooked log actions (F33) ─────────────────────────────────────────────────

function openLogDialog(): void {
  logDialog.date = new Date().toISOString().slice(0, 10)
  logDialog.rating = 0
  logDialog.note = ''
  logDialog.open = true
}

async function saveLog(): Promise<void> {
  const ok = await logCook(
    variantId.value,
    logDialog.date,
    logDialog.rating || null,
    logDialog.note,
  )
  if (ok) {
    logDialog.open = false
    $q.notify({ type: 'positive', message: 'Cook logged!' })
  }
}

async function quickLogCook(): Promise<void> {
  const today = new Date().toISOString().slice(0, 10)
  const ok = await logCook(variantId.value, today, null, '')
  if (ok)
    $q.notify({ type: 'positive', message: 'Cooked! Logged for today.', icon: 'check_circle' })
}

// ── Notes actions (F32) ──────────────────────────────────────────────────────

function openNoteDialog(): void {
  noteDialog.text = noteBody.value ?? ''
  noteDialog.kind = noteKind.value ?? 'general'
  noteDialog.open = true
}

async function saveNoteAndClose(): Promise<void> {
  if (!noteDialog.text.trim() && noteDialog.kind === 'general') return
  const body = noteDialog.text.trim()
  await saveNote(variantId.value, body, noteDialog.kind)
  noteDialog.open = false
}

async function resolveNoteAndClose(): Promise<void> {
  await resolveNote()
  $q.notify({ type: 'positive', message: 'Note marked as fixed.' })
}

async function deleteNoteAndClose(): Promise<void> {
  await deleteNote()
  noteDialog.open = false
}

// ── JSON export (F36) ────────────────────────────────────────────────────────

function exportJson(): void {
  if (!variant.value) return
  const blob = new Blob([JSON.stringify(variant.value, null, 2)], { type: 'application/json' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `${variant.value.title.replace(/\s+/g, '_')}.json`
  a.click()
  URL.revokeObjectURL(url)
}

function exportMarkdown(): void {
  if (!variant.value) return
  const v = variant.value
  const meta = [
    v.group_name ? `**Group:** ${v.group_name}` : '',
    v.time_mins ? `**Time:** ${v.time_mins} min` : '',
    v.technique ? `**Technique:** ${v.technique}` : '',
  ]
    .filter(Boolean)
    .join(' · ')
  const ings = scaledIngredients.value.map((ing) => {
    const name = appliedSwaps[ing.id] ? `~~${ing.name}~~ → ${appliedSwaps[ing.id]!.name}` : ing.name
    return `- ${ing.display} ${name}${ing.prep_note ? `, ${ing.prep_note}` : ''}`
  })
  const steps = v.steps.map((s, i) => `${i + 1}. ${s.body}`)
  const lines = [
    `# ${v.dish_name}: ${v.title}`,
    '',
    ...(meta ? [meta, ''] : []),
    `**Servings:** ${targetServings.value}`,
    ...(v.source_url ? ['', `*Source: ${v.source_url}*`] : []),
    ...(noteBody.value ? ['', `> ${noteBody.value}`] : []),
    '',
    '## Ingredients',
    '',
    ...ings,
    '',
    '## Steps',
    '',
    ...steps,
    '',
    '*Regional attribution is approximate.*',
  ]
  void navigator.clipboard.writeText(lines.join('\n')).then(() => {
    $q.notify({ type: 'positive', message: 'Copied as Markdown', icon: 'content_copy' })
  })
}

// ── Similar recipes (F23) ────────────────────────────────────────────────────

async function loadSimilar(id: string, ingredientIds: string[]): Promise<void> {
  if (ingredientIds.length < 2) return
  const { data: hits } = await supabase
    .from('variant_ingredients')
    .select('variant_id')
    .in('ingredient_id', ingredientIds)
    .neq('variant_id', id)
  if (!hits?.length) return
  const counts: Record<string, number> = {}
  for (const h of hits as { variant_id: string }[]) {
    counts[h.variant_id] = (counts[h.variant_id] ?? 0) + 1
  }
  const topIds = Object.entries(counts)
    .filter(([, n]) => n >= 2)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 5)
    .map(([vid]) => vid)
  if (!topIds.length) return
  const { data: varData } = await supabase
    .from('variants')
    .select('id, title, dish:dishes!dish_id(name), grp:groups!group_id(name)')
    .in('id', topIds)
  similarVariants.value = topIds
    .map((vid) => {
      const v = (varData ?? []).find((r) => (r as { id: string }).id === vid) as
        Record<string, unknown> | undefined
      if (!v) return null
      return {
        id: vid,
        title: v['title'] as string,
        dish_name: (v['dish'] as { name: string } | null)?.name ?? '',
        group_name: (v['grp'] as { name: string } | null)?.name ?? null,
        overlap: counts[vid]!,
      }
    })
    .filter(Boolean) as SimilarVariant[]
}

// ── Data loading ──────────────────────────────────────────────────────────────

async function loadVariant(id: string): Promise<void> {
  loading.value = true
  error.value = null
  variant.value = null
  siblings.value = []
  preppedIds.value = []
  similarVariants.value = []
  activeTab.value = 'ingredients'
  Object.values(stepTimerIntervals).forEach((id) => clearInterval(id))
  Object.keys(stepTimerIntervals).forEach((k) => {
    delete stepTimerIntervals[+k]
  })
  stepTimers.value = {}
  Object.keys(swapsMap).forEach((k) => {
    delete swapsMap[k]
  })
  Object.keys(appliedSwaps).forEach((k) => {
    delete appliedSwaps[k]
  })

  const { data, error: err } = await supabase
    .from('variants')
    .select(
      `
      id, title, base_servings, time_mins, technique, status, authenticity, source_url, flavor_tags, image_url,
      dish:dishes!dish_id ( id, name, description, category ),
      grp:groups!group_id ( name ),
      variant_ingredients (
        id, qty, unit, prep_note, section, role, optional, scalable,
        ingredient:ingredient_master!ingredient_id ( id, name, where_to_find, image_url )
      ),
      steps ( step_order, body )
    `,
    )
    .eq('id', id)
    .single()

  loading.value = false

  if (err || !data) {
    error.value = err?.message ?? 'Variant not found.'
    return
  }

  const raw = data as Record<string, unknown>
  const dish = raw['dish'] as {
    id: string
    name: string
    description: string | null
    category: string | null
  } | null
  const grp = raw['grp'] as { name: string } | null

  type RawVI = {
    id: string
    qty: number | null
    unit: string | null
    prep_note: string | null
    section: string | null
    role: string
    optional: boolean
    scalable: boolean
    ingredient: { id: string; name: string; where_to_find: string | null; image_url: string | null } | null
  }
  type RawStep = { step_order: number; body: string }

  const rawIngredients = (raw['variant_ingredients'] as RawVI[]) ?? []

  const ingredients: VariantIngredient[] = rawIngredients
    .filter((vi) => vi.ingredient !== null)
    .map((vi) => ({
      id: vi.ingredient!.id,
      name: vi.ingredient!.name,
      where_to_find: vi.ingredient!.where_to_find,
      image_url: vi.ingredient!.image_url,
      role: vi.role as ScalableIngredient['role'],
      qty: vi.qty,
      unit: vi.unit,
      scalable: vi.scalable,
      prep_note: vi.prep_note,
      optional: vi.optional,
      section: vi.section,
    }))

  variant.value = {
    id: data.id,
    title: data.title,
    dish_name: dish?.name ?? 'Unknown',
    dish_description: dish?.description ?? null,
    dish_category: dish?.category ?? null,
    dish_id: dish?.id ?? '',
    group_name: grp?.name ?? null,
    base_servings: data.base_servings,
    time_mins: data.time_mins,
    technique: data.technique,
    status: data.status,
    authenticity: data.authenticity as string | null,
    source_url: data.source_url,
    flavor_tags: data.flavor_tags as string | null,
    image_url: (raw['image_url'] as string | null) ?? null,
    ingredients,
    steps: [...((raw['steps'] as RawStep[]) ?? [])].sort((a, b) => a.step_order - b.step_order),
  }

  targetServings.value = data.base_servings

  const ingredientIds = ingredients.map((i) => i.id)

  await Promise.all([
    dish?.id ? loadSiblings(dish.id) : Promise.resolve(),
    ingredientIds.length > 0 ? loadSwaps(ingredientIds) : Promise.resolve(),
    fetchFav(id),
    fetchAllCooks(id),
    fetchNote(id),
    ingredientIds.length > 0 ? fetchSavedSwaps(ingredientIds) : Promise.resolve(),
    loadSimilar(id, ingredientIds),
  ])

  // Auto-apply saved swaps after both swapsMap and savedSwaps are ready (F30)
  for (const ing of ingredients) {
    const savedSubId = savedSwaps.value[ing.id]
    if (savedSubId) {
      const opt = (swapsMap[ing.id] ?? []).find((o) => o.substitute_id === savedSubId)
      if (opt) applySwap(ing.id, opt)
    }
  }
}

async function loadSiblings(dishId: string): Promise<void> {
  const { data } = await supabase
    .from('variants')
    .select('id, title, grp:groups!group_id(name)')
    .eq('dish_id', dishId)
    .order('title')
  siblings.value = ((data ?? []) as Record<string, unknown>[]).map((v) => ({
    id: v['id'] as string,
    title: v['title'] as string,
    group_name: (v['grp'] as { name: string } | null)?.name ?? null,
  }))
}

async function loadSwaps(ingredientIds: string[]): Promise<void> {
  const { data } = await supabase
    .from('substitutions')
    .select(
      'ingredient_id, substitute_id, ratio, quality, effect_note, sub:ingredient_master!substitute_id(name)',
    )
    .in('ingredient_id', ingredientIds)
    .in('quality', ['exact', 'good', 'acceptable'])
  for (const row of (data ?? []) as Record<string, unknown>[]) {
    const sub = row['sub'] as { name: string } | null
    if (!sub) continue
    const ingId = row['ingredient_id'] as string
    if (!swapsMap[ingId]) swapsMap[ingId] = []
    swapsMap[ingId]!.push({
      substitute_id: row['substitute_id'] as string,
      substitute_name: sub.name,
      ratio: row['ratio'] as number | null,
      quality: row['quality'] as string,
      effect_note: row['effect_note'] as string | null,
    })
  }
}

watch(variantId, (newId) => {
  if (newId) void loadVariant(newId)
})
onMounted(() => void loadVariant(variantId.value))
onUnmounted((): void => {
  stopTimer()
  wl.release()
  Object.values(stepTimerIntervals).forEach((id) => clearInterval(id))
})
</script>

<style scoped>
.chef-segment {
  display: flex;
  background: rgba(0, 0, 0, 0.06);
  border-radius: var(--chef-radius-pill, 100px);
  padding: 2px;
}
.chef-seg-btn {
  flex: 1;
  padding: 6px 16px;
  border: none;
  border-radius: var(--chef-radius-pill, 100px);
  background: transparent;
  font-weight: 600;
  font-size: 14px;
  cursor: pointer;
  transition:
    background 150ms,
    color 150ms;
  color: inherit;
}
.chef-seg-btn.active {
  background: #fff;
  color: #c0581a;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.12);
}
.chef-timer-card {
  display: inline-flex;
  align-items: center;
  background: rgba(192, 88, 26, 0.08);
  border-radius: var(--chef-radius-sm, 8px);
  padding: 4px 10px;
}
</style>
