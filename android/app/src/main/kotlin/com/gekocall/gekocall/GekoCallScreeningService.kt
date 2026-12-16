package com.gekocall.gekocall

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.ContactsContract
import android.telecom.Call
import android.telecom.CallScreeningService

/// Identificador de llamadas REAL (rol "Call screening" de Android):
/// - identifica al llamante con la agenda del teléfono
/// - rechaza automáticamente los números bloqueados por el usuario
class GekoCallScreeningService : CallScreeningService() {

    companion object {
        private const val CHANNEL_ID = "gekocall_caller_id"
        private const val CHANNEL_NAME = "Identificador de llamadas"
        private const val PREFS = "gekocall_prefs"
    }

    override fun onScreenCall(callDetails: Call.Details) {
        val rawNumber = callDetails.handle?.schemeSpecificPart ?: ""
        val number = NumberUtils.digits(rawNumber)
        if (number.isEmpty()) {
            respondToCall(callDetails, CallResponse.Builder().build())
            return
        }
        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        val incoming = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            callDetails.callDirection == Call.Details.DIRECTION_INCOMING
        } else {
            true
        }
        val blockingEnabled = prefs.getBoolean("bloqueo", true)
        val alertsEnabled = prefs.getBoolean("alerta", true)

        if (incoming && blockingEnabled && isBlocked(number, prefs)) {
            respondToCall(
                callDetails,
                CallResponse.Builder()
                    .setDisallowCall(true)
                    .setRejectCall(true)
                    .setSkipCallLog(false)
                    .setSkipNotification(false)
                    .build()
            )
            if (alertsEnabled) {
                notifyUser("Llamada bloqueada por GekoCall", "$rawNumber · está en tu lista de bloqueados")
            }
            return
        }

        respondToCall(callDetails, CallResponse.Builder().build())

        if (incoming && alertsEnabled) {
            val name = lookupName(rawNumber)
            if (name != null) {
                notifyUser(name, "$rawNumber · identificado por GekoCall")
            } else {
                notifyUser("Llamada entrante", "$rawNumber · no está en tu agenda")
            }
        }
    }

    private fun isBlocked(number: String, prefs: SharedPreferences): Boolean {
        val blocked = prefs.getStringSet("blocked", emptySet()) ?: emptySet()
        return blocked.any { NumberUtils.sameNumber(number, it) }
    }

    private fun lookupName(number: String): String? {
        if (checkSelfPermission(Manifest.permission.READ_CONTACTS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return null
        }
        val uri = Uri.withAppendedPath(
            ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
            Uri.encode(number)
        )
        contentResolver.query(
            uri,
            arrayOf(ContactsContract.PhoneLookup.DISPLAY_NAME),
            null,
            null,
            null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                return cursor.getString(0)
            }
        }
        return null
    }

    private fun notifyUser(title: String, text: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val manager = getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(android.R.drawable.sym_call_incoming)
            .setContentTitle(title)
            .setContentText(text)
            .setCategory(Notification.CATEGORY_CALL)
            .setAutoCancel(true)
            .build()
        manager.notify((title + text).hashCode(), notification)
    }
}
