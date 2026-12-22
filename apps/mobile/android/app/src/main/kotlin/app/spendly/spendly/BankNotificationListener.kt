package app.spendly.spendly

import android.app.Notification
import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

class BankNotificationListener : NotificationListenerService() {
    override fun onListenerConnected() {
        instance = this
    }

    override fun onListenerDisconnected() {
        if (instance === this) instance = null
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        NotificationQueue.add(applicationContext, sbn)
    }

    companion object {
        @Volatile
        var instance: BankNotificationListener? = null
    }
}

object NotificationQueue {
    private const val PREFS = "spendly_notification_import"
    private const val PACKAGES = "packages"
    private const val QUEUE = "queue"
    private const val MAX_SIZE = 200

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    @Synchronized
    fun setPackages(context: Context, packages: List<String>) {
        prefs(context).edit().putStringSet(PACKAGES, packages.toSet()).apply()
    }

    private fun packages(context: Context): Set<String> =
        prefs(context).getStringSet(PACKAGES, emptySet()) ?: emptySet()

    @Synchronized
    fun add(context: Context, sbn: StatusBarNotification) {
        val item = toJson(context, sbn) ?: return
        val queue = JSONArray(prefs(context).getString(QUEUE, "[]"))
        val key = item.getString("key")
        for (i in 0 until queue.length()) {
            if (queue.getJSONObject(i).getString("key") == key) return
        }
        queue.put(item)
        val trimmed = JSONArray()
        for (i in maxOf(0, queue.length() - MAX_SIZE) until queue.length()) {
            trimmed.put(queue.get(i))
        }
        prefs(context).edit().putString(QUEUE, trimmed.toString()).apply()
    }

    @Synchronized
    fun drain(context: Context): List<Map<String, Any?>> {
        val items = mutableListOf<JSONObject>()
        val queue = JSONArray(prefs(context).getString(QUEUE, "[]"))
        for (i in 0 until queue.length()) items.add(queue.getJSONObject(i))
        BankNotificationListener.instance?.activeNotifications?.forEach { sbn ->
            val item = toJson(context, sbn)
            if (item != null && items.none { it.getString("key") == item.getString("key") }) {
                items.add(item)
            }
        }
        prefs(context).edit().remove(QUEUE).apply()
        return items.map {
            mapOf(
                "packageName" to it.getString("packageName"),
                "title" to it.getString("title"),
                "text" to it.getString("text"),
                "postedAt" to it.getLong("postedAt"),
            )
        }
    }

    private fun toJson(context: Context, sbn: StatusBarNotification): JSONObject? {
        if (sbn.packageName !in packages(context)) return null
        if (sbn.notification.flags and Notification.FLAG_ONGOING_EVENT != 0) return null
        val extras = sbn.notification.extras
        val text = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString() ?: return null
        return JSONObject()
            .put("key", "${sbn.packageName}:${sbn.postTime}:${text.length}")
            .put("packageName", sbn.packageName)
            .put("title", extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: "")
            .put("text", text)
            .put("postedAt", sbn.postTime)
    }
}
