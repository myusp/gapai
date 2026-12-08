package app.gapai.touchpad

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.content.ComponentName
import android.content.Context
import android.graphics.Path
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent
import java.util.ArrayDeque

class GapaiAccessibilityService : AccessibilityService() {
    private val queue: ArrayDeque<(finish: () -> Unit) -> Unit> = ArrayDeque()
    private var pumping = false
    private var dragStroke: GestureDescription.StrokeDescription? = null
    private var dragX = 0f
    private var dragY = 0f
    private var dragActive = false
    private val handler = Handler(Looper.getMainLooper())

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        dragStroke = null
        dragActive = false
        super.onDestroy()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) = Unit

    override fun onInterrupt() {
        dragStroke = null
        dragActive = false
    }

    fun tap(x: Float, y: Float) {
        enqueue { finish ->
            dispatchStroke(stroke(path(x, y), 50), finish)
        }
    }

    fun longPress(x: Float, y: Float, durationMs: Long) {
        enqueue { finish ->
            dispatchStroke(stroke(path(x, y), durationMs.coerceIn(250, 1500)), finish)
        }
    }

    fun play(points: List<Pair<Float, Float>>, clickAtEnd: Boolean) {
        if (points.isEmpty()) return
        val last = points.last()
        val span = points.maxOf { kotlin.math.hypot((it.first - points.first().first).toDouble(), (it.second - points.first().second).toDouble()) }
        if (points.size == 1 || span < 12.0) {
            tap(last.first, last.second)
            return
        }
        val duration = ((points.size - 1) * 36L).coerceIn(80, 500)
        enqueue { finish ->
            val path = Path().apply {
                moveTo(points.first().first, points.first().second)
                points.drop(1).forEach { lineTo(it.first, it.second) }
            }
            dispatchStroke(stroke(path, duration), finish)
        }
        if (clickAtEnd) tap(last.first, last.second)
    }

    fun swipe(x1: Float, y1: Float, x2: Float, y2: Float, durationMs: Long = 280) {
        enqueue { finish ->
            val path = Path().apply {
                moveTo(x1, y1)
                lineTo(x2, y2)
            }
            dispatchStroke(stroke(path, durationMs), finish)
        }
    }

    fun beginDrag(x: Float, y: Float) {
        dragX = x
        dragY = y
        dragActive = true
        enqueue { finish ->
            val stroke = GestureDescription.StrokeDescription(path(x, y), 0, 40, true)
            dragStroke = stroke
            dispatchStroke(stroke, finish)
        }
    }

    fun moveDrag(x: Float, y: Float) {
        if (!dragActive) return
        enqueue { finish ->
            val previous = dragStroke
            if (previous == null) {
                finish()
                return@enqueue
            }
            val path = Path().apply {
                moveTo(dragX, dragY)
                lineTo(x, y)
            }
            dragX = x
            dragY = y
            val next = previous.continueStroke(path, 0, 20, true)
            dragStroke = next
            dispatchStroke(next, finish)
        }
    }

    fun endDrag() {
        enqueue { finish ->
            val previous = dragStroke
            dragActive = false
            dragStroke = null
            if (previous == null) {
                finish()
                return@enqueue
            }
            val next = previous.continueStroke(path(dragX, dragY), 0, 40, false)
            dispatchStroke(next, finish)
        }
    }

    fun global(action: Int): Boolean = performGlobalAction(action)

    private fun enqueue(action: (finish: () -> Unit) -> Unit) {
        queue.add(action)
        pump()
    }

    private fun pump() {
        if (pumping) return
        val action = queue.poll() ?: return
        pumping = true
        action {
            pumping = false
            pump()
        }
    }

    private fun dispatchStroke(stroke: GestureDescription.StrokeDescription, finish: () -> Unit) {
        var finished = false
        fun once() {
            if (finished) return
            finished = true
            finish()
        }
        val gesture = GestureDescription.Builder().addStroke(stroke).build()
        handler.postDelayed({ once() }, 800)
        val sent = dispatchGesture(
            gesture,
            object : GestureResultCallback() {
                override fun onCompleted(gestureDescription: GestureDescription?) = once()

                override fun onCancelled(gestureDescription: GestureDescription?) = once()
            },
            null,
        )
        if (!sent) once()
    }

    private fun path(x: Float, y: Float): Path = Path().apply { moveTo(x, y) }

    private fun stroke(path: Path, duration: Long): GestureDescription.StrokeDescription {
        return GestureDescription.StrokeDescription(path, 0, duration.coerceAtLeast(1))
    }

    companion object {
        @Volatile
        var instance: GapaiAccessibilityService? = null
            private set

        fun isEnabled(context: Context): Boolean {
            val enabled = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
            ) ?: return false
            return enabled.split(':').any { flattened ->
                val component = ComponentName.unflattenFromString(flattened) ?: return@any false
                component.packageName == context.packageName &&
                    component.className == GapaiAccessibilityService::class.java.name
            }
        }
    }
}
