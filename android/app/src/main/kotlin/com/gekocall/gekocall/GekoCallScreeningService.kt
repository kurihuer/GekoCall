package com.gekocall.gekocall

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.ContactsContract
import android.telecom.Call
import android.telecom.CallScreeningService

/// Identificador de llamadas REAL (rol "Call screening" de Android):
/// - identifica al llamante con la agenda del teléfono
/// - bloquea números marcados como spam
class GekoCallScreeningService : CallScreeningService() {

    companion object {
        private const val CHANNEL_ID = "gekocall_caller_id"
        private const val CHANNEL_NAME = "Identificador de llamadas"

        // Lista de spam conocida (en producción: base de datos / API de reputación).
        private val spamNumbers = setOf(
            "+34655120004",
            "+34910555901"
        )

        private fun normalize(number: String): String =
            number.filter { it.isDigit() || it == '+' }
    }

    override fun onScreenCall(callDetails: Call.Details) {
        val rawNumber = callDetails.handle?.schemeSpecificPart ?: ""
        val number = normalize(rawNumber)
        if (number.isEmpty()) {
            respondToCall(callDetails, CallResponse.Builder().build())
            return
        }

        val incoming = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            callDetails.callDirection == Call.Details.DIRECTION_INCOMING
        } else {
            true
        }

        if (incoming && isSpam(number)) {
            respondToCall(
                callDetails,
                CallResponse.Builder()
                    .setDisallowCall(true)
                    .setRejectCall(true)
                    .setSkipCallLog(false)
                    .setSkipNotification(false)
                    .build()
            )
            notifyUser("Llamada bloqueada por GekoCall", "$rawNumber · reportado como spam")
            return
        }

        respondToCall(callDetails, CallResponse.Builder().build())

        if (incoming) {
            val name = lookupName(number)
            if (name != null) {
                notifyUser(name, "$rawNumber · identificado por GekoCall")
            } else {
                notifyUser("Llamada entrante", "$rawNumber · no está en tu agenda")
            }
        }
    }

    private fun isSpam(number: String): Boolean {
        val digits = number.filter { it.isDigit() }
        if (digits.isEmpty()) return false
        val matches: (String) -> Boolean = { candidate ->
            val c = candidate.filter { it.isDigit() }
            c.isNotEmpty() && (digits == c || digits.endsWith(c.takeLast(9)))
        }
        if (spamNumbers.any(matches)) return true
        // Números bloqueados por el usuario desde la app.
        val blocked = getSharedPreferences("gekocall_prefs", MODE_PRIVATE)
            .getStringSet("blocked", emptySet()) ?: emptySet()
        return blocked.any(matches)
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
            .setAutoCancel(true)
            .build()
        manager.notify((title + text).hashCode(), notification)
    }
}
