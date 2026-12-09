export function useWakeLock() {
  let wakeLock: WakeLockSentinel | null = null

  async function request() {
    if (!('wakeLock' in navigator)) return
    wakeLock = await (navigator as Navigator & { wakeLock: WakeLock }).wakeLock
      .request('screen')
      .catch(() => null)
  }

  function release() {
    wakeLock?.release()
    wakeLock = null
  }

  return { request, release }
}
