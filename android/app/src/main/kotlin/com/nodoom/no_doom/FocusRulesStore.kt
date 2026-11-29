package com.nodoom.no_doom

import android.content.Context
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class RulesSnapshot(
    val monitoringEnabled: Boolean,
    val focusLockPaused: Boolean,
    val pausedUntilEpochMs: Long,
    val restrictedLimits: Map<String, Int>,
    val appNames: Map<String, String>,
    val activeUnlocks: Map<String, Long>,
    val enforcementOffsets: Map<String, Int> = emptyMap(),
    val offsetsDateKey: String = "",
    val notificationGraceEnabled: Boolean = true,
    val unlockKinds: Map<String, String> = emptyMap(),
    val isPipDead: Boolean = false,
    val pomodoroEndsAtMs: Long = 0L,
    val pomodoroBreakEndsAtMs: Long = 0L,
) {
    fun isPomodoroActive(nowMs: Long = System.currentTimeMillis()): Boolean =
        pomodoroEndsAtMs > nowMs

    fun isPomodoroBreakActive(nowMs: Long = System.currentTimeMillis()): Boolean =
        pomodoroBreakEndsAtMs > nowMs && !isPomodoroActive(nowMs)

    fun isNotificationGrace(packageName: String): Boolean =
        unlockKinds[packageName] == "notif_grace"
    fun offsetFor(packageName: String, todayKey: String = currentDateKey()): Int {
        if (offsetsDateKey != todayKey) return 0
        return enforcementOffsets[packageName] ?: 0
    }

    companion object {
        fun currentDateKey(): String =
            SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    }
    fun isEffectivelyPaused(nowMs: Long = System.currentTimeMillis()): Boolean {
        if (isPomodoroBreakActive(nowMs)) return true
        if (!focusLockPaused) return false
        return pausedUntilEpochMs <= 0L || nowMs < pausedUntilEpochMs
    }

    fun isRestricted(packageName: String): Boolean =
        restrictedLimits.containsKey(packageName)

    fun limitFor(packageName: String): Int =
        restrictedLimits[packageName] ?: 0

    fun isUnlockedNow(packageName: String, nowMs: Long = System.currentTimeMillis()): Boolean {
        val expiresAt = activeUnlocks[packageName] ?: return false
        return expiresAt > nowMs
    }

    fun activeUnlockEntries(nowMs: Long = System.currentTimeMillis()): List<Pair<String, Long>> {
        return activeUnlocks.entries
            .filter { it.value > nowMs }
            .map { it.key to it.value }
            .sortedBy { it.second }
    }
}

/**
 * Thread-safe, lock-free-read rule store mirrored from Flutter Drift into SharedPreferences
 * so AccessibilityService, ForegroundService, and BootCompletedReceiver enforce limits
 * even when the Flutter UI is closed.
 */
object FocusRulesStore {
    private const val PREFS_NAME = "nodoom_rules_prefs"
    private const val KEY_MONITORING = "monitoring_enabled"
    private const val KEY_PAUSED = "focus_lock_paused"
    private const val KEY_PAUSED_UNTIL = "focus_lock_paused_until_ms"
    private const val KEY_LIMITS_JSON = "restricted_limits_json"
    private const val KEY_NAMES_JSON = "app_names_json"
    private const val KEY_UNLOCKS_JSON = "active_unlocks_json"
    private const val KEY_OFFSETS_JSON = "enforcement_offsets_json"
    private const val KEY_OFFSETS_DATE = "enforcement_offsets_date_key"
    private const val KEY_NOTIF_GRACE = "notification_grace_enabled"
    private const val KEY_UNLOCK_KINDS_JSON = "unlock_kinds_json"
    private const val KEY_PIP_DEAD = "is_pip_dead"
    private const val KEY_POMODORO_ENDS = "pomodoro_ends_at_ms"
    private const val KEY_POMODORO_BREAK_ENDS = "pomodoro_break_ends_at_ms"

    @Volatile
    private var cachedSnapshot: RulesSnapshot? = null

    private val qualifyingNotifPackages = mutableSetOf<String>()

    fun markQualifyingNotification(packageName: String, active: Boolean) {
        synchronized(qualifyingNotifPackages) {
            if (active) {
                qualifyingNotifPackages.add(packageName)
            } else {
                qualifyingNotifPackages.remove(packageName)
            }
        }
    }

    fun setQualifyingNotificationPackages(packages: Set<String>) {
        synchronized(qualifyingNotifPackages) {
            qualifyingNotifPackages.clear()
            qualifyingNotifPackages.addAll(packages)
        }
    }

    fun hasQualifyingNotification(packageName: String): Boolean {
        synchronized(qualifyingNotifPackages) {
            return qualifyingNotifPackages.contains(packageName)
        }
    }

    fun snapshot(context: Context): RulesSnapshot {
        cachedSnapshot?.let { return it }
        synchronized(this) {
            cachedSnapshot?.let { return it }
            val loaded = loadFromPrefs(context.applicationContext)
            cachedSnapshot = loaded
            return loaded
        }
    }

    fun syncRules(
        context: Context,
        restrictedLimits: Map<String, Int>,
        appNames: Map<String, String>,
        focusLockPaused: Boolean,
        pausedUntilEpochMs: Long = 0L,
        enforcementOffsets: Map<String, Int> = emptyMap(),
        offsetsDateKey: String = "",
        notificationGraceEnabled: Boolean = true,
        isPipDead: Boolean = false,
        pomodoroEndsAtMs: Long = 0L,
        pomodoroBreakEndsAtMs: Long = 0L,
    ) {
        synchronized(this) {
            val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val limitsJson = JSONObject().apply {
                restrictedLimits.forEach { (k, v) -> put(k, v) }
            }.toString()
            val namesJson = JSONObject().apply {
                appNames.forEach { (k, v) -> put(k, v) }
            }.toString()
            val offsetsJson = JSONObject().apply {
                enforcementOffsets.forEach { (k, v) -> put(k, v) }
            }.toString()

            prefs.edit()
                .putBoolean(KEY_PAUSED, focusLockPaused)
                .putLong(KEY_PAUSED_UNTIL, pausedUntilEpochMs)
                .putString(KEY_LIMITS_JSON, limitsJson)
                .putString(KEY_NAMES_JSON, namesJson)
                .putString(KEY_OFFSETS_JSON, offsetsJson)
                .putString(KEY_OFFSETS_DATE, offsetsDateKey)
                .putBoolean(KEY_NOTIF_GRACE, notificationGraceEnabled)
                .putBoolean(KEY_PIP_DEAD, isPipDead)
                .putLong(KEY_POMODORO_ENDS, pomodoroEndsAtMs)
                .putLong(KEY_POMODORO_BREAK_ENDS, pomodoroBreakEndsAtMs)
                .apply()

            cachedSnapshot = loadFromPrefs(context.applicationContext)
        }
    }

    fun clearExpiredPauseIfNeeded(context: Context): Boolean {
        synchronized(this) {
            val current = cachedSnapshot ?: loadFromPrefs(context.applicationContext)
            val now = System.currentTimeMillis()
            if (current.focusLockPaused && current.pausedUntilEpochMs > 0L && now >= current.pausedUntilEpochMs) {
                val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                prefs.edit()
                    .putBoolean(KEY_PAUSED, false)
                    .putLong(KEY_PAUSED_UNTIL, 0L)
                    .apply()
                cachedSnapshot = loadFromPrefs(context.applicationContext)
                return true
            }
            return false
        }
    }

    fun setMonitoringEnabled(context: Context, enabled: Boolean) {
        synchronized(this) {
            val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putBoolean(KEY_MONITORING, enabled).apply()
            cachedSnapshot = loadFromPrefs(context.applicationContext)
        }
    }

    fun setUnlockExpiry(
        context: Context,
        packageName: String,
        expiresAtMs: Long,
        kind: String = "pass",
    ) {
        synchronized(this) {
            val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val current = parseLongMap(prefs.getString(KEY_UNLOCKS_JSON, null)).toMutableMap()
            val kinds = parseStringMap(prefs.getString(KEY_UNLOCK_KINDS_JSON, null)).toMutableMap()
            val now = System.currentTimeMillis()
            // Prune expired entries while adding the new one
            val expiredKeys = current.entries.filter { it.value <= now }.map { it.key }
            expiredKeys.forEach {
                current.remove(it)
                kinds.remove(it)
            }
            current[packageName] = expiresAtMs
            kinds[packageName] = kind

            val json = JSONObject().apply {
                current.forEach { (k, v) -> put(k, v) }
            }.toString()
            val kindsJson = JSONObject().apply {
                kinds.forEach { (k, v) -> put(k, v) }
            }.toString()
            prefs.edit()
                .putString(KEY_UNLOCKS_JSON, json)
                .putString(KEY_UNLOCK_KINDS_JSON, kindsJson)
                .apply()
            cachedSnapshot = loadFromPrefs(context.applicationContext)
        }
    }

    /**
     * Grants a 5-minute temporary reply grace window when the user taps a qualifying notification.
     * Never truncates an existing longer Break Pass unlock.
     */
    fun grantNotificationGrace(
        context: Context,
        packageName: String,
        durationMinutes: Int = 5,
    ) {
        synchronized(this) {
            val now = System.currentTimeMillis()
            val graceExpiryMs = now + durationMinutes * 60_000L
            val currentSnap = cachedSnapshot ?: loadFromPrefs(context.applicationContext)
            val existingExpiry = currentSnap.activeUnlocks[packageName] ?: 0L
            val existingKind = currentSnap.unlockKinds[packageName]
            if (existingKind == "pass" && existingExpiry > graceExpiryMs) {
                return
            }
            setUnlockExpiry(context, packageName, graceExpiryMs, kind = "notif_grace")
        }
    }

    fun pruneExpiredUnlocks(context: Context): List<String> {
        synchronized(this) {
            val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val current = parseLongMap(prefs.getString(KEY_UNLOCKS_JSON, null)).toMutableMap()
            val now = System.currentTimeMillis()
            val expired = current.entries.filter { it.value <= now }.map { it.key }
            if (expired.isNotEmpty()) {
                current.entries.removeIf { it.value <= now }
                val json = JSONObject().apply {
                    current.forEach { (k, v) -> put(k, v) }
                }.toString()
                prefs.edit().putString(KEY_UNLOCKS_JSON, json).apply()
                cachedSnapshot = loadFromPrefs(context.applicationContext)
            }
            return expired
        }
    }

    private fun loadFromPrefs(context: Context): RulesSnapshot {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return RulesSnapshot(
            monitoringEnabled = prefs.getBoolean(KEY_MONITORING, false),
            focusLockPaused = prefs.getBoolean(KEY_PAUSED, false),
            pausedUntilEpochMs = prefs.getLong(KEY_PAUSED_UNTIL, 0L),
            restrictedLimits = parseIntMap(prefs.getString(KEY_LIMITS_JSON, null)),
            appNames = parseStringMap(prefs.getString(KEY_NAMES_JSON, null)),
            activeUnlocks = parseLongMap(prefs.getString(KEY_UNLOCKS_JSON, null)),
            enforcementOffsets = parseIntMap(prefs.getString(KEY_OFFSETS_JSON, null)),
            offsetsDateKey = prefs.getString(KEY_OFFSETS_DATE, "") ?: "",
            notificationGraceEnabled = prefs.getBoolean(KEY_NOTIF_GRACE, true),
            unlockKinds = parseStringMap(prefs.getString(KEY_UNLOCK_KINDS_JSON, null)),
            isPipDead = prefs.getBoolean(KEY_PIP_DEAD, false),
            pomodoroEndsAtMs = prefs.getLong(KEY_POMODORO_ENDS, 0L),
            pomodoroBreakEndsAtMs = prefs.getLong(KEY_POMODORO_BREAK_ENDS, 0L),
        )
    }

    private fun parseIntMap(raw: String?): Map<String, Int> {
        if (raw.isNullOrBlank()) return emptyMap()
        return try {
            val obj = JSONObject(raw)
            val map = HashMap<String, Int>()
            obj.keys().forEach { key -> map[key] = obj.optInt(key, 0) }
            map
        } catch (_: Exception) {
            emptyMap()
        }
    }

    private fun parseLongMap(raw: String?): Map<String, Long> {
        if (raw.isNullOrBlank()) return emptyMap()
        return try {
            val obj = JSONObject(raw)
            val map = HashMap<String, Long>()
            obj.keys().forEach { key -> map[key] = obj.optLong(key, 0L) }
            map
        } catch (_: Exception) {
            emptyMap()
        }
    }

    private fun parseStringMap(raw: String?): Map<String, String> {
        if (raw.isNullOrBlank()) return emptyMap()
        return try {
            val obj = JSONObject(raw)
            val map = HashMap<String, String>()
            obj.keys().forEach { key -> map[key] = obj.optString(key, key) }
            map
        } catch (_: Exception) {
            emptyMap()
        }
    }
}
