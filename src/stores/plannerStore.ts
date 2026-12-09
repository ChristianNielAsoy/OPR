import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { supabase } from '@/boot/supabase'

export interface PlannedMeal {
  id: string // meal_plan_meals.id — needed for deletion
  variant_id: string
  dish_name: string
  variant_title: string
}

// Day keys: 0=Mon…6=Sun
const DAY_LABELS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']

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

export const usePlannerStore = defineStore('planner', () => {
  const currentWeek = getISOWeek(new Date())
  const week = ref(currentWeek)
  const plan = ref<WeekPlan>({})

  const dayLabels = DAY_LABELS

  // ── Fetch ──────────────────────────────────────────────────────────────────

  async function fetchWeekMeals(weekStr: string): Promise<void> {
    const { data } = await supabase
      .from('meal_plan_meals')
      .select('id, day_of_week, variant_id, dish_name, variant_title')
      .eq('week_iso', weekStr)
      .order('id')

    const newPlan: WeekPlan = {}
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    for (const row of (data ?? []) as any[]) {
      const day = row.day_of_week as number
      if (!newPlan[day]) newPlan[day] = []
      newPlan[day]!.push({
        id: row.id as string,
        variant_id: row.variant_id as string,
        dish_name: row.dish_name as string,
        variant_title: row.variant_title as string,
      })
    }
    plan.value = newPlan
  }

  // ── Queries ────────────────────────────────────────────────────────────────

  function getMeals(day: number): PlannedMeal[] {
    return plan.value[day] ?? []
  }

  // ── Mutations ──────────────────────────────────────────────────────────────

  async function addMeal(day: number, meal: Omit<PlannedMeal, 'id'>): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return

    // Optimistic — use a temp UUID replaced after the insert completes.
    const tempId = crypto.randomUUID()
    if (!plan.value[day]) plan.value[day] = []
    plan.value[day]!.push({ id: tempId, ...meal })

    const { data, error } = await supabase
      .from('meal_plan_meals')
      .insert({
        user_id: user.id,
        week_iso: week.value,
        day_of_week: day,
        variant_id: meal.variant_id,
        dish_name: meal.dish_name,
        variant_title: meal.variant_title,
      })
      .select('id')
      .single()

    if (error) {
      plan.value[day] = plan.value[day]!.filter((m) => m.id !== tempId)
      return
    }
    const idx = plan.value[day]!.findIndex((m) => m.id === tempId)
    if (idx !== -1) plan.value[day]![idx]!.id = (data as { id: string }).id
  }

  async function removeMeal(day: number, idx: number): Promise<void> {
    const meals = plan.value[day]
    const meal = meals?.[idx]
    if (!meal) return
    plan.value[day] = meals.filter((_, i) => i !== idx) // optimistic
    await supabase.from('meal_plan_meals').delete().eq('id', meal.id)
  }

  async function clearDay(day: number): Promise<void> {
    if (!plan.value[day]?.length) return
    delete plan.value[day] // optimistic
    await supabase
      .from('meal_plan_meals')
      .delete()
      .eq('week_iso', week.value)
      .eq('day_of_week', day)
  }

  async function clearAll(): Promise<void> {
    plan.value = {} // optimistic
    await supabase.from('meal_plan_meals').delete().eq('week_iso', week.value)
  }

  // ── Week navigation ────────────────────────────────────────────────────────

  async function prevWeek(): Promise<void> {
    const monday = mondayOfISOWeek(week.value)
    monday.setDate(monday.getDate() - 7)
    week.value = getISOWeek(monday)
    await fetchWeekMeals(week.value)
  }

  async function nextWeek(): Promise<void> {
    const monday = mondayOfISOWeek(week.value)
    monday.setDate(monday.getDate() + 7)
    week.value = getISOWeek(monday)
    await fetchWeekMeals(week.value)
  }

  async function goToCurrentWeek(): Promise<void> {
    week.value = currentWeek
    await fetchWeekMeals(week.value)
  }

  // ── Import (SettingsPage restore) ─────────────────────────────────────────

  async function importPlan(
    weekStr: string,
    incomingPlan: Record<
      number,
      Array<{ variant_id: string; dish_name: string; variant_title: string }>
    >,
  ): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return

    await supabase.from('meal_plan_meals').delete().eq('week_iso', weekStr)

    const rows: object[] = []
    for (const [dayStr, meals] of Object.entries(incomingPlan)) {
      for (const meal of meals) {
        rows.push({
          user_id: user.id,
          week_iso: weekStr,
          day_of_week: parseInt(dayStr, 10),
          variant_id: meal.variant_id,
          dish_name: meal.dish_name,
          variant_title: meal.variant_title,
        })
      }
    }
    if (rows.length) await supabase.from('meal_plan_meals').insert(rows)

    if (week.value === weekStr) await fetchWeekMeals(weekStr)
  }

  // ── Computed ───────────────────────────────────────────────────────────────

  const isCurrentWeek = computed(() => week.value === currentWeek)

  const totalMeals = computed(() =>
    Object.values(plan.value).reduce((acc, meals) => acc + meals.length, 0),
  )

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

  // ── Auto-fetch current week on store creation ──────────────────────────────
  void fetchWeekMeals(currentWeek)

  return {
    plan,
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
    fetchWeekMeals,
    importPlan,
    totalMeals,
    allVariantIds,
  }
})
