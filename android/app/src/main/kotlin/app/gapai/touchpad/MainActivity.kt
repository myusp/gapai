package app.gapai.touchpad

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> result.success(statusMap())
                "getSettings" -> result.success(PadSettings.load(this).toMap())
                "saveSettings" -> {
                    val args = call.arguments as? Map<*, *>
                    if (args == null) {
                        result.error("bad_args", "Pengaturan tidak valid", null)
                        return@setMethodCallHandler
                    }
                    val settings = PadSettings.fromLooseMap(args)
                    PadSettings.save(this, settings)
                    TouchpadOverlayService.reload(this)
                    result.success(null)
                }
                "start" -> {
                    if (!Settings.canDrawOverlays(this)) {
                        result.error("overlay", "Izin tampil di atas aplikasi belum diberikan", null)
                        return@setMethodCallHandler
                    }
                    if (!GapaiAccessibilityService.isEnabled(this)) {
                        result.error("a11y", "Layanan aksesibilitas Gapai belum aktif", null)
                        return@setMethodCallHandler
                    }
                    val intent = Intent(this, TouchpadOverlayService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "stop" -> {
                    if (TouchpadOverlayService.isRunning()) {
                        startService(
                            Intent(this, TouchpadOverlayService::class.java)
                                .setAction(TouchpadOverlayService.ACTION_STOP),
                        )
                    }
                    result.success(null)
                }
                "openAccessibilitySettings" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(null)
                }
                "requestOverlayPermission" -> {
                    startActivity(
                        Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName"),
                        ),
                    )
                    result.success(null)
                }
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= 33) {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 42)
                    }
                    result.success(null)
                }
                "requestIgnoreBattery" -> {
                    val intent = Intent(
                        Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                        Uri.parse("package:$packageName"),
                    )
                    startActivity(intent)
                    result.success(null)
                }
                "place" -> {
                    val anchor = call.argument<String>("anchor") ?: "bottom"
                    val current = PadSettings.load(this).copy(anchor = anchor)
                    PadSettings.save(this, current)
                    TouchpadOverlayService.place(this, anchor)
                    result.success(null)
                }
                "getMotions" -> result.success(MotionLibrary.load(this).map { it.toMap() })
                "saveMotions" -> {
                    MotionLibrary.save(this, MotionLibrary.fromArgs(call.arguments))
                    TouchpadOverlayService.reload(this)
                    result.success(null)
                }
                "playMotion" -> {
                    val id = call.argument<String>("id")
                    if (id.isNullOrBlank()) {
                        result.error("bad_args", "Gerak tidak dikenal", null)
                        return@setMethodCallHandler
                    }
                    if (!TouchpadOverlayService.isRunning()) {
                        result.error("stopped", "Nyalakan touchpad dulu", null)
                        return@setMethodCallHandler
                    }
                    TouchpadOverlayService.play(this, id)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun statusMap(): Map<String, Any> {
        val notifications = if (Build.VERSION.SDK_INT < 33) {
            true
        } else {
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        }
        val power = getSystemService(PowerManager::class.java)
        return mapOf(
            "overlayGranted" to Settings.canDrawOverlays(this),
            "accessibilityEnabled" to GapaiAccessibilityService.isEnabled(this),
            "notificationGranted" to notifications,
            "batteryIgnored" to power.isIgnoringBatteryOptimizations(packageName),
            "running" to TouchpadOverlayService.isRunning(),
        )
    }

    companion object {
        private const val CHANNEL = "app.gapai.touchpad/bridge"
    }
}
