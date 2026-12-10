export function useHaptics() {
  async function impact(style: 'light' | 'medium' | 'heavy' = 'light') {
    try {
      const { Capacitor } = await import('@capacitor/core')
      if (!Capacitor.isNativePlatform()) return
      const { Haptics, ImpactStyle } = await import('@capacitor/haptics')
      const map = {
        light: ImpactStyle.Light,
        medium: ImpactStyle.Medium,
        heavy: ImpactStyle.Heavy,
      }
      await Haptics.impact({ style: map[style] })
    } catch {
      // package not installed or not on native platform — silent no-op
    }
  }

  return { impact }
}
