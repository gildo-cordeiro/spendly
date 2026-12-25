package app.spendly.spendly

import android.content.Intent

object QuickEntry {
    const val ACTION_EXPENSE = "app.spendly.action.NEW_EXPENSE"
    const val ACTION_INCOME = "app.spendly.action.NEW_INCOME"

    fun kindOf(intent: Intent?): String? = when (intent?.action) {
        ACTION_EXPENSE -> "expense"
        ACTION_INCOME -> "income"
        else -> null
    }
}
