import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export interface PlannedMeal {
  variant_id: string
  dish_name: string
  variant_title: string
}

// Day keys: 0=Mon…6=Sun
const DAY_LABELS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
const STORAGE_KEY = 'chef_weekly_plan'

type WeekPlan = Record<number, PlannedMeal[]>

function getISOWeek(d: Date): string {
  const date = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()))
  const day = date.getUTCDay()
  date.setUTCDate(date.getUTCDate() + 4 - (day || 7))
  const yearStart = new Date(Date.UTC(date.getUTCFullYear(), 0, 1))
  const weekNo = Math.ceil(((date.valueOf() - yearStart.valueOf()) / 86400000 + 1) / 7)
  return `${date.getUTCFullYear()}-W${String(weekNo).padStart(2, '0')}`
}

function mondayOfISOWeek(weekStr: string): Date {
  const [yearStr, wStr] = weekStr.split('-W')
  if (!yearStr || !wStr) return new Date()
  const y = parseInt(yearStr, 10)
  const w = parseInt(wStr, 10)
  const jan4 = new Date(y, 0, 4)
  const dow = (jan4.getDay() + 6) % 7
  const monday = new Date(jan4)
  monday.setDate(jan4.getDate() - dow + (w - 1) * 7)
  return monday
}

interface StoredData {
  week: string
  // new format: map from ISO week string to its plan
  plans?: Record<string, WeekPlan>
  // old format (single plan) — migrated on load
  plan?: WeekPlan
}

function loadFromStorage(): { week: string; plans: Record<string, WeekPlan> } {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (!raw) return { week: '', plans: {} }
    const stored = JSON.parse(raw) as StoredData
    if (stored.plans) return { week: stored.week, plans: stored.plans }
    // Migrate old single-week format
    if (stored.plan && stored.week) {
      return { week: stored.week, plans: { [stored.week]: stored.plan } }
    }
    return { week: '', plans: {} }
  } catch {
    return { week: '', plans: {} }
  }
}

export const usePlannerStore = defineStore('planner', () => {
  const currentWeek = getISOWeek(new Date())
  const saved = loadFromStorage()
  const plans = ref<Record<string, WeekPlan>>(saved.plans)
  const week = ref(saved.week || currentWeek)

  const dayLabels = DAY_LABELS

  function persist(): void {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ week: week.value, plans: plans.value }))
  }

  const plan = computed(() => plans.value[week.value] ?? {})

  function getMeals(day: number): PlannedMeal[] {
    return plan.value[day] ?? []
  }

  function addMeal(day: number, meal: PlannedMeal): void {
    if (!plans.value[week.value]) plans.value[week.value] = {}
    if (!plans.value[week.value]![day]) plans.value[week.value]![day] = []
    plans.value[week.value]![day]!.push(meal)
    persist()
  }

  function removeMeal(day: number, index: number): void {
    plans.value[week.value]?.[day]?.splice(index, 1)
    persist()
  }

  function clearDay(day: number): void {
    if (plans.value[week.value]) delete plans.value[week.value]![day]
    persist()
  }

  function clearAll(): void {
    plans.value[week.value] = {}
    persist()
  }

  function offsetWeek(delta: number): void {
    const monday = mondayOfISOWeek(week.value)
    monday.setDate(monday.getDate() + delta * 7)
    week.value = getISOWeek(monday)
    persist()
  }

  function prevWeek(): void {
    offsetWeek(-1)
  }

  function nextWeek(): void {
    offsetWeek(1)
  }

  function goToCurrentWeek(): void {
    week.value = currentWeek
    persist()
  }

  const isCurrentWeek = computed(() => week.value === currentWeek)

  const totalMeals = computed(() =>
    Object.values(plan.value).reduce((acc, meals) => acc + meals.length, 0),
  )

  // e.g. "Dec 9–15"
  const weekRange = computed(() => {
    const monday = mondayOfISOWeek(week.value)
    const sunday = new Date(monday)
    sunday.setDate(monday.getDate() + 6)
    const fmt = new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric' })
    const startFmt = fmt.format(monday)
    const endFmt =
      sunday.getMonth() === monday.getMonth() ? String(sunday.getDate()) : fmt.format(sunday)
    return `${startFmt}–${endFmt}`
  })

  const allVariantIds = computed(() =>
    Object.values(plan.value)
      .flat()
      .map((m) => m.variant_id),
  )

  return {
    plan,
    plans,
    week,
    weekRange,
    isCurrentWeek,
    dayLabels,
    getMeals,
    addMeal,
    removeMeal,
    clearDay,
    clearAll,
    prevWeek,
    nextWeek,
    goToCurrentWeek,
    totalMeals,
    allVariantIds,
  }
})
