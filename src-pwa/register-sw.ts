import { registerSW } from 'virtual:pwa-register'

registerSW({
  onOfflineReady() {
    // App is ready to work offline. The service worker has cached the app shell.
    console.log('[SW] App ready for offline use.')
  },
  onNeedRefresh() {
    // A new service worker is waiting. Reload to get the latest version.
    // For now we just log; a toast could be added here.
    console.log('[SW] New content available — reload to update.')
  },
})
