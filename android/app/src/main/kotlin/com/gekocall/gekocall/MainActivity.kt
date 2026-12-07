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
