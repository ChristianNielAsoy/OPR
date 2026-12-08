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

function loadFromStorage(): { week: string; plan: WeekPlan } {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (!raw) return { week: '', plan: {} }
    return JSON.parse(raw) as { week: string; plan: WeekPlan }
  } catch {
    return { week: '', plan: {} }
  }
}

export const usePlannerStore = defineStore('planner', () => {
  const currentWeek = getISOWeek(new Date())
  const saved = loadFromStorage()
  // Reset if stored week differs from current week
  const plan = ref<WeekPlan>(saved.week === currentWeek ? saved.plan : {})
  const week = ref(currentWeek)

  const dayLabels = DAY_LABELS

  function persist(): void {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ week: week.value, plan: plan.value }))
  }

  function getMeals(day: number): PlannedMeal[] {
    return plan.value[day] ?? []
  }

  function addMeal(day: number, meal: PlannedMeal): void {
    if (!plan.value[day]) plan.value[day] = []
    plan.value[day]!.push(meal)
    persist()
  }

  function removeMeal(day: number, index: number): void {
    plan.value[day]?.splice(index, 1)
    persist()
  }

  function clearDay(day: number): void {
    delete plan.value[day]
    persist()
  }

  function clearAll(): void {
    plan.value = {}
    persist()
  }

  const totalMeals = computed(() =>
    Object.values(plan.value).reduce((acc, meals) => acc + meals.length, 0),
  )

  // e.g. "Dec 9–15"
  const weekRange = computed(() => {
    const [yearStr, wStr] = week.value.split('-W')
    if (!yearStr || !wStr) return week.value
    const y = parseInt(yearStr, 10)
    const w = parseInt(wStr, 10)
    const jan4 = new Date(y, 0, 4)
    const startOfWeek1 = new Date(jan4)
    startOfWeek1.setDate(jan4.getDate() - ((jan4.getDay() + 6) % 7))
    const monday = new Date(startOfWeek1)
    monday.setDate(startOfWeek1.getDate() + (w - 1) * 7)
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
    week,
    weekRange,
    dayLabels,
    getMeals,
    addMeal,
    removeMeal,
    clearDay,
    clearAll,
    totalMeals,
    allVariantIds,
  }
})
