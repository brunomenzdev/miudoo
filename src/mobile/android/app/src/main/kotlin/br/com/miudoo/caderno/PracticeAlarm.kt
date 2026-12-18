package br.com.miudoo.caderno

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.AtomicFile
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

// Debug-only receiver. Delivery goes to an in-app inbox, never to the system tray.
class PracticeAlarm : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        MainActivity.writer.execute {
            try {
                configure(context, null)
            } finally {
                pending.finish()
            }
        }
    }

    companion object {
        fun allowed(context: Context): Boolean =
            context.getSystemService(NotificationManager::class.java).areNotificationsEnabled()

        fun configure(context: Context, raw: String?): String {
            val prefs = context.getSharedPreferences("test-reminders", Context.MODE_PRIVATE)
            val alarm = context.getSystemService(AlarmManager::class.java)
            val token = PendingIntent.getBroadcast(context, 701, Intent(context, PracticeAlarm::class.java),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            val book = AtomicFile(File(context.noBackupFilesDir, "book-v2.json"))
            val profile = if (book.baseFile.exists()) JSONObject(book.readFully().decodeToString()) else null
            val events = profile?.optJSONArray("events")
            if (profile == null || profile.optBoolean("draft")) {
                alarm.cancel(token)
                check(prefs.edit().clear().commit())
                return "{}"
            }
            if (raw != null) {
                val input = JSONObject(raw)
                val time = input.getInt("minute")
                val mask = input.getInt("mask")
                val enabled = input.getBoolean("enabled")
                require(time in 0..1439 && mask in 1..127)
                if (enabled) require(allowed(context) && events != null && events.length() > 0)
                check(prefs.edit().putBoolean("enabled", enabled).putInt("minute", time).putInt("mask", mask).commit())
            }
            val now = Calendar.getInstance()
            val date = SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(now.time)
            val minute = prefs.getInt("minute", 1080)
            val mask = prefs.getInt("mask", 127)
            val enabled = prefs.getBoolean("enabled", false) && allowed(context)
            val practiced = (0 until (events?.length() ?: 0)).any { events!!.getJSONObject(it).getString("day") == date }
            val weekday = (now.get(Calendar.DAY_OF_WEEK) + 5) % 7
            val local = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
            val last = prefs.getString("last", "") ?: ""
            val due = enabled && !practiced && last < date && mask and (1 shl weekday) != 0 &&
                local - minute in 0..29 && local in 420..1259 && minute in 420..1259
            if (due) check(prefs.edit().putString("last", date).commit())
            alarm.cancel(token)
            if (enabled) {
                val next = Calendar.getInstance().apply {
                    set(Calendar.HOUR_OF_DAY, minute / 60)
                    set(Calendar.MINUTE, minute % 60)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                    if (!after(now)) add(Calendar.DAY_OF_YEAR, 1)
                }
                alarm.set(AlarmManager.RTC, next.timeInMillis, token)
            }
            return JSONObject().put("mask", mask).put("minute", minute).put("enabled", enabled)
                .put("delivered", enabled && !practiced && (last == date || due)).toString()
        }
    }
}
