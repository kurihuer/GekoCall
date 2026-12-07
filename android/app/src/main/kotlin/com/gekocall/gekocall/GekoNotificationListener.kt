package com.gekocall.gekocall

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/// Modo incógnito REAL: captura los mensajes que llegan por notificación
/// (WhatsApp, Telegram, Messenger, Instagram) sin abrir las apps originales.
/// El remitente nunca ve "visto", "en línea" ni "escribiendo".
class GekoNotificationListener : NotificationListenerService() {

    companion object {
        private const val MAX = 60

        private val appLabels = mapOf(
            "com.whatsapp" to "WhatsApp",
            "com.whatsapp.w4b" to "WhatsApp Business",
            "org.telegram.messenger" to "Telegram",
            "org.telegram.messenger.web" to "Telegram",
            "com.facebook.orca" to "Messenger",
            "com.instagram.android" to "Instagram"
        )

        private val items = mutableListOf<Map<String, Any?>>()

        @Synchronized
        fun add(item: Map<String, Any?>) {
            items.add(0, item)
            while (items.size > MAX) {
                items.removeAt(items.size - 1)
            }
        }

        @Synchronized
        fun captured(): List<Map<String, Any?>> = ArrayList(items)
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val posted = sbn ?: return
        val label = appLabels[posted.packageName] ?: return
        if (posted.isOngoing) return
        val extras = posted.notification.extras ?: return
        val title = extras.getCharSequence("android.title")?.toString() ?: return
        val text = extras.getCharSequence("android.text")?.toString() ?: ""
        add(
            mapOf(
                "app" to label,
                "title" to title,
                "text" to text,
                "time" to posted.postTime
            )
        )
    }
}
