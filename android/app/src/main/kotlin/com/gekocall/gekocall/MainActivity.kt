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
                        try {
                            result.success(queryCallLog())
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
                    else -> result.notImplemented()
                }
            }
    }

    /// Historial real de llamadas del sistema (CallLog).
    private fun queryCallLog(): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        if (checkSelfPermission(Manifest.permission.READ_CALL_LOG) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return out
        }
        val cursor = contentResolver.query(
            android.provider.CallLog.Calls.CONTENT_URI,
            arrayOf(
                android.provider.CallLog.Calls.CACHED_NAME,
                android.provider.CallLog.Calls.NUMBER,
                android.provider.CallLog.Calls.TYPE,
                android.provider.CallLog.Calls.DATE,
                android.provider.CallLog.Calls.DURATION
            ),
            null,
            null,
            android.provider.CallLog.Calls.DATE + " DESC"
        )
        cursor?.use {
            val nameIdx = it.getColumnIndex(android.provider.CallLog.Calls.CACHED_NAME)
            val numIdx = it.getColumnIndex(android.provider.CallLog.Calls.NUMBER)
            val typeIdx = it.getColumnIndex(android.provider.CallLog.Calls.TYPE)
            val dateIdx = it.getColumnIndex(android.provider.CallLog.Calls.DATE)
            val durIdx = it.getColumnIndex(android.provider.CallLog.Calls.DURATION)
            var count = 0
            while (it.moveToNext() && count < 300) {
                out.add(
                    mapOf(
                        "name" to it.getString(nameIdx),
                        "number" to it.getString(numIdx),
                        "type" to it.getInt(typeIdx),
                        "time" to it.getLong(dateIdx),
                        "duration" to it.getLong(durIdx)
                    )
                )
                count++
            }
        }
        return out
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
