package app.spendly.spendly

import android.content.Intent
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.spendly/screen_protection",
        ).setMethodCallHandler { call, result ->
            if (call.method == "setSecure") {
                if (call.argument<Boolean>("secure") == true) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.spendly/notification_import",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasPermission" -> result.success(
                    NotificationManagerCompat.getEnabledListenerPackages(this)
                        .contains(packageName),
                )
                "requestPermission" -> {
                    startActivity(
                        Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(null)
                }
                "setPackages" -> {
                    NotificationQueue.setPackages(
                        this,
                        call.argument<List<String>>("packages") ?: emptyList(),
                    )
                    result.success(null)
                }
                "drain" -> result.success(NotificationQueue.drain(this))
                else -> result.notImplemented()
            }
        }
    }
}
