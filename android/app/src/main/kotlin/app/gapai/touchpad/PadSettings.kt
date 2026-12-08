package app.gapai.touchpad

import android.content.Context

data class PadSettings(
    val opacity: Float = 0.94f,
    val scale: Float = 1f,
    val sensitivity: Float = 1.8f,
    val cursorScale: Float = 1f,
    val cursorColor: Int = 0xFFE25B45.toInt(),
    val cursorStyle: String = "arrow",
    val longPressMs: Int = 500,
    val swipeDistanceDp: Float = 200f,
    val haptic: Boolean = true,
    val anchor: String = "bottom",
    val freeX: Int = 0,
    val freeY: Int = 0,
    val startOnBoot: Boolean = true,
    val onboarded: Boolean = false,
) {
    fun clamped(): PadSettings = copy(
        opacity = opacity.coerceIn(0.45f, 1f),
        scale = scale.coerceIn(0.75f, 1.45f),
        sensitivity = sensitivity.coerceIn(0.6f, 4f),
        cursorScale = cursorScale.coerceIn(0.7f, 2.2f),
        longPressMs = longPressMs.coerceIn(250, 1500),
        swipeDistanceDp = swipeDistanceDp.coerceIn(80f, 480f),
        anchor = if (anchor in anchors) anchor else "bottom",
        cursorStyle = if (cursorStyle in styles) cursorStyle else "arrow",
    )

    fun toMap(): Map<String, Any> = mapOf(
        "opacity" to opacity.toDouble(),
        "scale" to scale.toDouble(),
        "sensitivity" to sensitivity.toDouble(),
        "cursorScale" to cursorScale.toDouble(),
        "cursorColor" to (cursorColor.toLong() and 0xFFFFFFFFL),
        "cursorStyle" to cursorStyle,
        "longPressMs" to longPressMs,
        "swipeDistanceDp" to swipeDistanceDp.toDouble(),
        "haptic" to haptic,
        "anchor" to anchor,
        "freeX" to freeX,
        "freeY" to freeY,
        "startOnBoot" to startOnBoot,
        "onboarded" to onboarded,
    )

    companion object {
        private const val PREFS = "gapai_settings"
        private val anchors = setOf("bottom", "top", "left", "right", "free")
        private val styles = setOf("arrow", "dot", "cross")

        fun load(context: Context): PadSettings {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (!prefs.contains("sensitivity")) return PadSettings()
            return PadSettings(
                opacity = prefs.getFloat("opacity", 0.94f),
                scale = prefs.getFloat("scale", 1f),
                sensitivity = prefs.getFloat("sensitivity", 1.8f),
                cursorScale = prefs.getFloat("cursorScale", 1f),
                cursorColor = prefs.getInt("cursorColor", 0xFFE25B45.toInt()),
                cursorStyle = prefs.getString("cursorStyle", "arrow") ?: "arrow",
                longPressMs = prefs.getInt("longPressMs", 500),
                swipeDistanceDp = prefs.getFloat("swipeDistanceDp", 200f),
                haptic = prefs.getBoolean("haptic", true),
                anchor = prefs.getString("anchor", "bottom") ?: "bottom",
                freeX = prefs.getInt("freeX", 0),
                freeY = prefs.getInt("freeY", 0),
                startOnBoot = prefs.getBoolean("startOnBoot", true),
                onboarded = prefs.getBoolean("onboarded", false),
            ).clamped()
        }

        fun save(context: Context, settings: PadSettings) {
            val value = settings.clamped()
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putFloat("opacity", value.opacity)
                .putFloat("scale", value.scale)
                .putFloat("sensitivity", value.sensitivity)
                .putFloat("cursorScale", value.cursorScale)
                .putInt("cursorColor", value.cursorColor)
                .putString("cursorStyle", value.cursorStyle)
                .putInt("longPressMs", value.longPressMs)
                .putFloat("swipeDistanceDp", value.swipeDistanceDp)
                .putBoolean("haptic", value.haptic)
                .putString("anchor", value.anchor)
                .putInt("freeX", value.freeX)
                .putInt("freeY", value.freeY)
                .putBoolean("startOnBoot", value.startOnBoot)
                .putBoolean("onboarded", value.onboarded)
                .apply()
        }

        fun fromLooseMap(raw: Map<*, *>): PadSettings {
            return PadSettings(
                opacity = raw.float("opacity", 0.94f),
                scale = raw.float("scale", 1f),
                sensitivity = raw.float("sensitivity", 1.8f),
                cursorScale = raw.float("cursorScale", 1f),
                cursorColor = raw.int("cursorColor", 0xFFE25B45.toInt()),
                cursorStyle = raw["cursorStyle"] as? String ?: "arrow",
                longPressMs = raw.int("longPressMs", 500),
                swipeDistanceDp = raw.float("swipeDistanceDp", 200f),
                haptic = raw["haptic"] as? Boolean ?: true,
                anchor = raw["anchor"] as? String ?: "bottom",
                freeX = raw.int("freeX", 0),
                freeY = raw.int("freeY", 0),
                startOnBoot = raw["startOnBoot"] as? Boolean ?: true,
                onboarded = raw["onboarded"] as? Boolean ?: false,
            ).clamped()
        }

        private fun Map<*, *>.float(key: String, fallback: Float): Float = when (val value = this[key]) {
            is Double -> value.toFloat()
            is Float -> value
            is Int -> value.toFloat()
            is Long -> value.toFloat()
            else -> fallback
        }

        private fun Map<*, *>.int(key: String, fallback: Int): Int = when (val value = this[key]) {
            is Int -> value
            is Long -> value.toInt()
            is Double -> value.toLong().toInt()
            else -> fallback
        }
    }
}
