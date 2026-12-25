package app.spendly.spendly

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var quickEntryChannel: MethodChannel? = null
    private var pendingQuickEntry: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) pendingQuickEntry = QuickEntry.kindOf(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val kind = QuickEntry.kindOf(intent) ?: return
        pendingQuickEntry = kind
        quickEntryChannel?.invokeMethod("opened", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        quickEntryChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.spendly/quick_entry",
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "consume" -> {
                        result.success(pendingQuickEntry)
                        pendingQuickEntry = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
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
