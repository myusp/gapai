package app.gapai.touchpad

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

data class SavedMotion(
    val id: String,
    val name: String,
    val points: List<Pair<Float, Float>>,
    val large: Boolean = false,
    val clickAtEnd: Boolean = true,
) {
    fun toJson(): JSONObject {
        val path = JSONArray()
        points.forEach { (x, y) ->
            path.put(JSONObject().put("x", x.toDouble()).put("y", y.toDouble()))
        }
        return JSONObject()
            .put("id", id)
            .put("name", name)
            .put("large", large)
            .put("clickAtEnd", clickAtEnd)
            .put("points", path)
    }

    fun toMap(): Map<String, Any> = mapOf(
        "id" to id,
        "name" to name,
        "large" to large,
        "clickAtEnd" to clickAtEnd,
        "points" to points.map { mapOf("x" to it.first.toDouble(), "y" to it.second.toDouble()) },
    )
}

object MotionLibrary {
    private const val PREFS = "gapai_settings"
    private const val KEY = "motions"
    const val LIMIT = 24

    fun load(context: Context): List<SavedMotion> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null) ?: return emptyList()
        return decode(raw)
    }

    fun save(context: Context, motions: List<SavedMotion>) {
        val array = JSONArray()
        motions.take(LIMIT).forEach { array.put(it.toJson()) }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY, array.toString())
            .apply()
    }

    fun fromArgs(raw: Any?): List<SavedMotion> {
        val list = raw as? List<*> ?: return emptyList()
        return list.mapNotNull { item ->
            val map = item as? Map<*, *> ?: return@mapNotNull null
            fromMap(map)
        }.take(LIMIT)
    }

    private fun decode(raw: String): List<SavedMotion> {
        return try {
            val array = JSONArray(raw)
            buildList {
                for (index in 0 until array.length()) {
                    val item = array.optJSONObject(index) ?: continue
                    val points = item.optJSONArray("points") ?: JSONArray()
                    val path = buildList {
                        for (pointIndex in 0 until points.length()) {
                            val point = points.optJSONObject(pointIndex) ?: continue
                            add(point.optDouble("x", 0.0).toFloat().coerceIn(0f, 1f) to
                                point.optDouble("y", 0.0).toFloat().coerceIn(0f, 1f))
                        }
                    }
                    if (path.isEmpty()) continue
                    add(
                        SavedMotion(
                            id = item.optString("id", index.toString()),
                            name = item.optString("name", "Gerak").ifBlank { "Gerak" },
                            points = path,
                            large = item.optBoolean("large", false),
                            clickAtEnd = item.optBoolean("clickAtEnd", true),
                        ),
                    )
                }
            }.take(LIMIT)
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun fromMap(map: Map<*, *>): SavedMotion? {
        val points = (map["points"] as? List<*>)?.mapNotNull { item ->
            val point = item as? Map<*, *> ?: return@mapNotNull null
            val x = (point["x"] as? Number)?.toFloat() ?: return@mapNotNull null
            val y = (point["y"] as? Number)?.toFloat() ?: return@mapNotNull null
            x.coerceIn(0f, 1f) to y.coerceIn(0f, 1f)
        }.orEmpty()
        if (points.isEmpty()) return null
        val name = (map["name"] as? String)?.trim().orEmpty().ifBlank { "Gerak" }
        return SavedMotion(
            id = (map["id"] as? String)?.ifBlank { null } ?: System.currentTimeMillis().toString(),
            name = name,
            points = points,
            large = map["large"] == true,
            clickAtEnd = map["clickAtEnd"] != false,
        )
    }
}
