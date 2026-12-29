package com.example.dekaza_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat
import java.util.Calendar
import java.util.Locale
import java.util.UUID

/**
 * Ana ekrandan tek dokunuşla gelir/gider ekler. Kayıtlar `w_pending` kuyruğuna yazılır;
 * uygulama açıldığında veritabanına aktarılır (bkz. lib/controller/widget_bridge.dart).
 */
class QuickEntryWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { id ->
            val height = manager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            manager.updateAppWidget(id, render(context, compact = height in 1..139))
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        onUpdate(context, manager, intArrayOf(id))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val prefs = prefs(context)
        when (intent.action) {
            SELECT -> prefs.edit().putInt("w_selected", intent.getIntExtra(EXTRA, 0)).commit()
            ADD -> {
                val queue = pending(prefs)
                queue.put(
                    JSONObject()
                        .put("id", UUID.randomUUID().toString())
                        .put("k", amounts(prefs)[selected(prefs)] * 100L)
                        .put("in", intent.getBooleanExtra(EXTRA, false))
                        .put("t", System.currentTimeMillis())
                )
                prefs.edit().putString(PENDING, queue.toString()).commit()
            }
            UNDO -> {
                val queue = pending(prefs)
                if (queue.length() > 0) queue.remove(queue.length() - 1)
                prefs.edit().putString(PENDING, queue.toString()).commit()
            }
            else -> return
        }
        val manager = AppWidgetManager.getInstance(context)
        onUpdate(context, manager, manager.getAppWidgetIds(ComponentName(context, javaClass)))
    }

    private fun render(context: Context, compact: Boolean): RemoteViews {
        val prefs = prefs(context)
        val queue = pending(prefs)
        val now = Calendar.getInstance()
        val month = "${now.get(Calendar.YEAR)}-${now.get(Calendar.MONTH) + 1}"

        var balance = long(prefs, "w_balance")
        var spent = if (prefs.getString("w_month", null) == month) long(prefs, "w_spent") else 0L
        for (i in 0 until queue.length()) {
            val item = queue.getJSONObject(i)
            val amount = item.getLong("k")
            if (item.getBoolean("in")) {
                balance += amount
            } else {
                balance -= amount
                val at = Calendar.getInstance().apply { timeInMillis = item.getLong("t") }
                if ("${at.get(Calendar.YEAR)}-${at.get(Calendar.MONTH) + 1}" == month) spent += amount
            }
        }
        val budget = long(prefs, "w_budget")

        val views = RemoteViews(context.packageName, R.layout.quick_entry_widget)
        val (label, value) = when {
            budget <= 0 -> "Toplam bakiye" to balance
            spent <= budget -> "Bütçenden kalan" to budget - spent
            else -> "Bütçeni aştın" to spent - budget
        }
        // Dokunuşun işlendiği, etiketteki son kayıttan anlaşılır.
        val last = if (queue.length() > 0) queue.getJSONObject(queue.length() - 1) else null
        views.setTextViewText(
            R.id.label,
            if (last == null) label
            else "${if (last.getBoolean("in")) "+" else "−"}${money(last.getLong("k"))} eklendi"
        )
        views.setTextViewText(R.id.value, money(value))
        // Alçak widget'ta iki satır sığmaz; tutar kalır.
        views.setViewVisibility(R.id.label, if (compact) View.GONE else View.VISIBLE)

        val selected = selected(prefs)
        val chips = intArrayOf(R.id.chip0, R.id.chip1, R.id.chip2, R.id.chip3)
        amounts(prefs).forEachIndexed { i, amount ->
            val on = i == selected
            views.setTextViewText(chips[i], format.format(amount))
            views.setTextColor(chips[i], if (on) 0xFF4A1022.toInt() else 0xFFFFFFFF.toInt())
            views.setInt(chips[i], "setBackgroundResource", if (on) R.drawable.widget_chip_on else R.drawable.widget_chip)
            views.setOnClickPendingIntent(chips[i], broadcast(context, 10 + i, SELECT) { putExtra(EXTRA, i) })
        }
        views.setOnClickPendingIntent(R.id.expense, broadcast(context, 1, ADD) { putExtra(EXTRA, false) })
        views.setOnClickPendingIntent(R.id.income, broadcast(context, 2, ADD) { putExtra(EXTRA, true) })
        views.setViewVisibility(R.id.undo, if (queue.length() > 0) View.VISIBLE else View.GONE)
        views.setOnClickPendingIntent(R.id.undo, broadcast(context, 3, UNDO) {})
        views.setOnClickPendingIntent(
            R.id.open,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("dekaza://add"))
        )
        views.setOnClickPendingIntent(
            R.id.summary,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("dekaza://home"))
        )
        return views
    }

    private fun broadcast(context: Context, code: Int, action: String, extras: Intent.() -> Unit): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            code,
            Intent(context, javaClass).setAction(action).apply(extras),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private companion object {
        const val SELECT = "com.example.dekaza_app.SELECT"
        const val ADD = "com.example.dekaza_app.ADD"
        const val UNDO = "com.example.dekaza_app.UNDO"
        const val EXTRA = "value"
        const val PENDING = "w_pending"
        val format: NumberFormat = NumberFormat.getIntegerInstance(Locale("tr", "TR"))

        /** home_widget eklentisinin Flutter tarafıyla paylaştığı alan. */
        fun prefs(context: Context): SharedPreferences =
            context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

        fun long(prefs: SharedPreferences, key: String) = prefs.getString(key, null)?.toLongOrNull() ?: 0L

        fun pending(prefs: SharedPreferences): JSONArray =
            runCatching { JSONArray(prefs.getString(PENDING, null) ?: "[]") }.getOrDefault(JSONArray())

        fun amounts(prefs: SharedPreferences): List<Int> =
            prefs.getString("w_presets", null)?.split(",")?.mapNotNull { it.toIntOrNull() }?.takeIf { it.size == 4 }
                ?: listOf(50, 100, 250, 500)

        fun selected(prefs: SharedPreferences) = prefs.getInt("w_selected", 1).coerceIn(0, 3)

        fun money(kurus: Long): String {
            val lira = Math.round(Math.abs(kurus) / 100.0)
            return (if (kurus < 0 && lira > 0) "−" else "") + format.format(lira) + " ₺"
        }
    }
}
