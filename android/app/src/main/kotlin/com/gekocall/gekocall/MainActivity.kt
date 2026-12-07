package com.gekocall.gekocall

import android.Manifest
import android.app.role.RoleManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Puente nativo de GekoCall: identificador de llamadas, incógnito,
/// números bloqueados y ajustes persistentes.
class MainActivity : FlutterActivity() {
    private val channelName = "gekocall/device"
    private val prefsName = "gekocall_prefs"
    private var pendingPermissionResult: MethodChannel.Result? = null

    private fun prefs() = getSharedPreferences(prefsName, MODE_PRIVATE)


    private fun blockedSet(): MutableSet<String> =
        prefs().getStringSet("blocked", emptySet())?.toMutableSet() ?: mutableSetOf()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openCallScreeningSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                val rm = getSystemService(RoleManager::class.java)
                                if (rm != null && !rm.isRoleHeld(RoleManager.ROLE_CALL_SCREENING)) {
                                    startActivity(rm.createRequestRoleIntent(RoleManager.ROLE_CALL_SCREENING))
                                    result.success(true)
                                    return@setMethodCallHandler
                                }
                            }
                            startActivity(Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS))
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "openNotificationSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "getCapturedNotifications" -> {
                        result.success(GekoNotificationListener.captured())
                    }
                    "getCallHistory" -> {
                        try {
                            val items = mutableListOf<Map<String, Any?>>()
                            val cursor = contentResolver.query(
                                android.provider.CallLog.Calls.CONTENT_URI,
                                null, null, null,
                                android.provider.CallLog.Calls.DATE + " DESC"
                            )
                            cursor?.use {
                                val numIdx = it.getColumnIndex(android.provider.CallLog.Calls.NUMBER)
                                val nameIdx = it.getColumnIndex(android.provider.CallLog.Calls.CACHED_NAME)
                                val typeIdx = it.getColumnIndex(android.provider.CallLog.Calls.TYPE)
                                val dateIdx = it.getColumnIndex(android.provider.CallLog.Calls.DATE)
                                val durIdx = it.getColumnIndex(android.provider.CallLog.Calls.DURATION)
                                var count = 0
                                while (it.moveToNext() && count < 300) {
                                    items.add(
                                        mapOf(
                                            "number" to it.getString(numIdx),
                                            "name" to it.getString(nameIdx),
                                            "type" to it.getInt(typeIdx),
                                            "time" to it.getLong(dateIdx),
                                            "duration" to it.getInt(durIdx)
                                        )
                                    )
                                    count++
                                }
                            }
                            result.success(items)
                        } catch (e: Exception) {
                            result.success(emptyList<Map<String, Any?>>())
                        }
                    }
                    "requestCallLogPermission" -> {
                        if (checkSelfPermission(Manifest.permission.READ_CALL_LOG) ==
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            pendingPermissionResult = result
                            requestPermissions(arrayOf(Manifest.permission.READ_CALL_LOG), 1001)
                        }
                    }
                    "getBlockedNumbers" -> {
                        result.success(blockedSet().sorted())
                    }
                    "blockNumber" -> {
                        val number = call.argument<String>("number") ?: ""
                        if (number.isBlank()) {
                            result.success(false)
                        } else {
                            val set = blockedSet()
                            set.add(number)
                            prefs().edit().putStringSet("blocked", set).apply()
                            result.success(true)
                        }
                    }
                    "unblockNumber" -> {
                        val number = call.argument<String>("number") ?: ""
                        val set = blockedSet()
                        set.remove(number)
                        prefs().edit().putStringSet("blocked", set).apply()
                        result.success(true)
                    }
                    "getBoolSetting" -> {
                        val key = call.argument<String>("key") ?: ""
                        result.success(prefs().getBoolean(key, false))
                    }
                    "setBoolSetting" -> {
                        val key = call.argument<String>("key") ?: ""
                        val value = call.argument<Boolean>("value") ?: false
                        prefs().edit().putBoolean(key, value).apply()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1001) {
            pendingPermissionResult?.success(
                grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            )
            pendingPermissionResult = null
        }
    }
}
