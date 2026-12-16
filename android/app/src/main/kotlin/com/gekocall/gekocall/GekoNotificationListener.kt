package com.gekocall.gekocall

import android.app.Notification
import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

/// Modo incógnito REAL: captura los mensajes que llegan por notificación
/// (WhatsApp, Telegram, Messenger, Instagram, Signal) sin abrir las apps.
/// El remitente nunca ve "visto", "en línea" ni "escribiendo".
/// Los mensajes se guardan en disco para que no se pierdan al cerrar la app.
class GekoNotificationListener : NotificationListenerService() {

    companion object {
        private const val PREFS = "gekocall_prefs"
        private const val KEY_ITEMS = "captured_notifications"
        private const val MAX = 100

        private val appLabels = mapOf(
            "com.whatsapp" to "WhatsApp",
            "com.whatsapp.w4b" to "WhatsApp Business",
            "org.telegram.messenger" to "Telegram",
            "org.telegram.messenger.web" to "Telegram",
            "org.thunderdog.challegram" to "Telegram X",
            "com.facebook.orca" to "Messenger",
            "com.facebook.mlite" to "Messenger Lite",
            "com.instagram.android" to "Instagram",
            "org.thoughtcrime.securesms" to "Signal"
        )

        private fun readItems(context: Context): JSONArray {
            val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(KEY_ITEMS, "[]") ?: "[]"
            return try {
                JSONArray(raw)
            } catch (e: Exception) {
                JSONArray()
            }
        }

        private fun writeItems(context: Context, items: JSONArray) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putString(KEY_ITEMS, items.toString()).apply()
        }

        private fun toMap(obj: JSONObject): Map<String, Any?> = mapOf(
            "id" to obj.optString("id"),
            "app" to obj.optString("app"),
            "title" to obj.optString("title"),
            "text" to obj.optString("text"),
            "time" to obj.optLong("time")
        )

        fun captured(context: Context): List<Map<String, Any?>> {
            val array = readItems(context)
            val out = mutableListOf<Map<String, Any?>>()
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                out.add(toMap(obj))
            }
            return out
        }

        private fun save(context: Context, item: Map<String, Any?>) {
            val array = readItems(context)
            val id = item["id"] as? String ?: return
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                if (obj.optString("id") == id) {
                    array.remove(i)
                    break
                }
            }
            val obj = JSONObject()
            obj.put("id", id)
            obj.put("app", item["app"] ?: "")
            obj.put("title", item["title"] ?: "")
            obj.put("text", item["text"] ?: "")
            obj.put("time", item["time"] ?: 0L)
            val next = JSONArray()
            next.put(obj)
            for (i in 0 until array.length()) {
                if (next.length() >= MAX) break
                next.put(array.get(i))
            }
            writeItems(context, next)
        }

        fun clearAll(context: Context) {
            writeItems(context, JSONArray())
        }

        fun remove(context: Context, id: String) {
            val array = readItems(context)
            val next = JSONArray()
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                if (obj.optString("id") != id) next.put(obj)
            }
            writeItems(context, next)
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val posted = sbn ?: return
        val label = appLabels[posted.packageName] ?: return
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!prefs.getBoolean("incognito", true)) return
        if (posted.isOngoing) return
        val notification = posted.notification
        if (notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        val extras = notification.extras ?: return
        val title = extras.getCharSequence("android.title")?.toString()?.trim() ?: return
        val text = extras.getCharSequence("android.text")?.toString()?.trim() ?: ""
        if (title.isEmpty() || text.isEmpty()) return
        val id = posted.key ?: (label + "|" + title + "|" + text)
        save(
            this,
            mapOf(
                "id" to id,
                "app" to label,
                "title" to title,
                "text" to text,
                "time" to posted.postTime
            )
        )
    }
}
