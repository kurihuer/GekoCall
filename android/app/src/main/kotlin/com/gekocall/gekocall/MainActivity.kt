package com.gekocall.gekocall

import android.Manifest
import android.app.role.RoleManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.provider.CallLog
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Puente nativo de GekoCall: permisos, identificador de llamadas, incógnito,
/// números bloqueados y ajustes persistentes.
class MainActivity : FlutterActivity() {
    private val channelName = "gekocall/device"
    private val prefsName = "gekocall_prefs"
    private val callLogRequestCode = 1001
    private val notificationRequestCode = 1002
    private val pendingResults = mutableMapOf<Int, MethodChannel.Result>()

    private fun prefs() = getSharedPreferences(prefsName, MODE_PRIVATE)

    private fun blockedSet(): MutableSet<String> =
        prefs().getStringSet("blocked", emptySet())?.toMutableSet() ?: mutableSetOf()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecureFlag(prefs().getBoolean("capturas", false))
    }

    override fun onResume() {
        super.onResume()
        applySecureFlag(prefs().getBoolean("capturas", false))
    }

    private fun applySecureFlag(enabled: Boolean) {
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private fun hasCallScreeningRole(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val rm = getSystemService(RoleManager::class.java) ?: return false
        return rm.isRoleHeld(RoleManager.ROLE_CALL_SCREENING)
    }

    private fun hasNotificationAccess(): Boolean {
        val enabled = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        ) ?: return false
        val full = "$packageName/${GekoNotificationListener::class.java.name}"
        val short = "$packageName/.GekoNotificationListener"
        return enabled.split(":").any {
            it.equals(full, ignoreCase = true) || it.equals(short, ignoreCase = true)
        }
    }

    private fun requestPermission(permission: String, code: Int, result: MethodChannel.Result) {
        pendingResults[code]?.success(false)
        pendingResults[code] = result
        requestPermissions(arrayOf(permission), code)
    }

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
                    "hasCallScreeningRole" -> result.success(hasCallScreeningRole())
                    "hasNotificationAccess" -> result.success(hasNotificationAccess())
                    "hasCallLogPermission" -> result.success(
                        checkSelfPermission(Manifest.permission.READ_CALL_LOG) ==
                            PackageManager.PERMISSION_GRANTED
                    )
                    "hasContactsPermission" -> result.success(
                        checkSelfPermission(Manifest.permission.READ_CONTACTS) ==
                            PackageManager.PERMISSION_GRANTED
                    )
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            requestPermission(
                                Manifest.permission.POST_NOTIFICATIONS,
                                notificationRequestCode,
                                result
                            )
                        }
                    }
                    "getCapturedNotifications" -> {
                        result.success(GekoNotificationListener.captured(this))
                    }
                    "clearCapturedNotifications" -> {
                        GekoNotificationListener.clearAll(this)
                        result.success(true)
                    }
                    "removeCapturedNotification" -> {
                        val id = call.argument<String>("id") ?: ""
                        GekoNotificationListener.remove(this, id)
                        result.success(true)
                    }
                    "getCallHistory" -> {
                        try {
                            val items = mutableListOf<Map<String, Any?>>()
                            val projection = arrayOf(
                                CallLog.Calls.NUMBER,
                                CallLog.Calls.CACHED_NAME,
                                CallLog.Calls.TYPE,
                                CallLog.Calls.DATE,
                                CallLog.Calls.DURATION
                            )
                            val cursor = contentResolver.query(
                                CallLog.Calls.CONTENT_URI,
                                projection, null, null,
                                CallLog.Calls.DATE + " DESC"
                            )
                            cursor?.use {
                                val numIdx = it.getColumnIndexOrThrow(CallLog.Calls.NUMBER)
                                val nameIdx = it.getColumnIndexOrThrow(CallLog.Calls.CACHED_NAME)
                                val typeIdx = it.getColumnIndexOrThrow(CallLog.Calls.TYPE)
                                val dateIdx = it.getColumnIndexOrThrow(CallLog.Calls.DATE)
                                val durIdx = it.getColumnIndexOrThrow(CallLog.Calls.DURATION)
                                var count = 0
                                while (it.moveToNext() && count < 300) {
                                    items.add(
                                        mapOf(
                                            "number" to (it.getString(numIdx) ?: ""),
                                            "name" to (it.getString(nameIdx) ?: ""),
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
                            requestPermission(
                                Manifest.permission.READ_CALL_LOG,
                                callLogRequestCode,
                                result
                            )
                        }
                    }
                    "getBlockedNumbers" -> {
                        result.success(blockedSet().sorted())
                    }
                    "blockNumber" -> {
                        val number = (call.argument<String>("number") ?: "").trim()
                        if (NumberUtils.digits(number).length < 3) {
                            result.success(false)
                        } else {
                            val set = blockedSet()
                            set.add(number)
                            prefs().edit().putStringSet("blocked", set).apply()
                            result.success(true)
                        }
                    }
                    "unblockNumber" -> {
                        val number = (call.argument<String>("number") ?: "").trim()
                        val set = blockedSet()
                        set.remove(number)
                        prefs().edit().putStringSet("blocked", set).apply()
                        result.success(true)
                    }
                    "getBoolSetting" -> {
                        val key = call.argument<String>("key") ?: ""
                        val default = call.argument<Boolean>("defaultValue") ?: false
                        result.success(prefs().getBoolean(key, default))
                    }
                    "setBoolSetting" -> {
                        val key = call.argument<String>("key") ?: ""
                        val value = call.argument<Boolean>("value") ?: false
                        prefs().edit().putBoolean(key, value).apply()
                        result.success(true)
                    }
                    "setSecureScreen" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        prefs().edit().putBoolean("capturas", enabled).apply()
                        applySecureFlag(enabled)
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
        val pending = pendingResults.remove(requestCode) ?: return
        pending.success(
            grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        )
    }

    override fun onDestroy() {
        pendingResults.values.forEach { it.success(false) }
        pendingResults.clear()
        super.onDestroy()
    }
}
