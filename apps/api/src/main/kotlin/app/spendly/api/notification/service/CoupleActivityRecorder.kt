package app.spendly.api.notification.service

import org.springframework.stereotype.Component
import org.springframework.transaction.support.TransactionSynchronization
import org.springframework.transaction.support.TransactionSynchronizationManager

@Component
class CoupleActivityRecorder(private val dispatcher: CoupleAlertDispatcher) {

    fun record(activity: CoupleActivity) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            dispatcher.dispatch(listOf(activity))
            return
        }
        @Suppress("UNCHECKED_CAST")
        val pending = TransactionSynchronizationManager.getResource(PENDING_KEY) as MutableList<CoupleActivity>?
        if (pending != null) {
            pending += activity
            return
        }
        val activities = mutableListOf(activity)
        TransactionSynchronizationManager.bindResource(PENDING_KEY, activities)
        TransactionSynchronizationManager.registerSynchronization(
            object : TransactionSynchronization {
                override fun afterCommit() = dispatcher.dispatch(activities.toList())

                override fun afterCompletion(status: Int) {
                    TransactionSynchronizationManager.unbindResourceIfPossible(PENDING_KEY)
                }
            },
        )
    }

    private companion object {
        val PENDING_KEY = Any()
    }
}
