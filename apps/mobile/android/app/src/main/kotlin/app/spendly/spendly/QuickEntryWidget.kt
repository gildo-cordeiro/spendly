package app.spendly.spendly

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class QuickEntryWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val views = RemoteViews(context.packageName, R.layout.quick_entry_widget)
        views.setOnClickPendingIntent(
            R.id.quick_entry_expense,
            launch(context, QuickEntry.ACTION_EXPENSE, 1),
        )
        views.setOnClickPendingIntent(
            R.id.quick_entry_income,
            launch(context, QuickEntry.ACTION_INCOME, 2),
        )
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    private fun launch(context: Context, action: String, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(action)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
