package com.gekocall.gekocall

import android.Manifest
import android.app.role.RoleManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.CallLog
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Puente nativo de GekoCall: identificador de llamadas, incógnito y permisos.
class MainActivity : FlutterActivity() {
    private val channelName = "gekocall/device"
    private var pendingPermissionResult: MethodChannel.Result? = null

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
                        result.success(queryCallLog())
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
                    else -> result.notImplemented()
                }
            }
    }

    /// Historial real de llamadas (content provider CallLog.Calls).
    private fun queryCallLog(): List<Map<String, Any?>> {
        val items = mutableListOf<Map<String, Any?>>()
        if (checkSelfPermission(Manifest.permission.READ_CALL_LOG) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return items
        }
        val cursor = contentResolver.query(
            CallLog.Calls.CONTENT_URI,
            arrayOf(CallLog.Calls.NUMBER, CallLog.Calls.CACHED_NAME, CallLog.Calls.TYPE, CallLog.Calls.DATE, CallLog.Calls.DURATION),
            null,
            null,
            CallLog.Calls.DATE + " DESC"
        )
        cursor?.use {
            val idxNumber = it.getColumnIndex(CallLog.Calls.NUMBER)
            val idxName = it.getColumnIndex(CallLog.Calls.CACHED_NAME)
            val idxType = it.getColumnIndex(CallLog.Calls.TYPE)
            val idxDate = it.getColumnIndex(CallLog.Calls.DATE)
            val idxDur = it.getColumnIndex(CallLog.Calls.DURATION)
            var count = 0
            while (it.moveToNext() && count < 200) {
                val type = it.getInt(idxType)
                items.add(
                    mapOf(
                        "name" to if (idxName >= 0) it.getString(idxName) else null,
                        "number" to it.getString(idxNumber),
                        "type" to when (type) {
                            CallLog.Calls.MISSED_TYPE -> "missed"
                            CallLog.Calls.OUTGOING_TYPE -> "outgoing"
                            else -> "incoming"
                        },
                        "time" to it.getLong(idxDate),
                        "duration" to it.getLong(idxDur)
                    )
                )
                count++
            }
        }
        return items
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
