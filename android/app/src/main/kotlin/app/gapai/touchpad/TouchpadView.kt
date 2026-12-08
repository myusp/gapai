package app.gapai.touchpad

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import kotlin.math.hypot

class TouchpadView(context: Context) : View(context) {
    interface Listener {
        fun onDelta(dx: Float, dy: Float)
        fun onTap()
        fun onScroll(dy: Float)
        fun onDragStart()
        fun onDragMove(dx: Float, dy: Float)
        fun onDragEnd()
        fun onRelease(moved: Boolean)
    }

    var listener: Listener? = null
    var dragMode: Boolean = false

    private val slop = ViewConfiguration.get(context).scaledTouchSlop.toFloat()
    private val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x331A1C22 }
    private var primaryId = -1
    private var lastX = 0f
    private var lastY = 0f
    private var downX = 0f
    private var downY = 0f
    private var moved = false
    private var scrolling = false
    private var dragging = false

    override fun onTouchEvent(event: MotionEvent): Boolean {
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                primaryId = event.getPointerId(0)
                lastX = event.x
                lastY = event.y
                downX = lastX
                downY = lastY
                moved = false
                scrolling = false
                dragging = dragMode
                if (dragging) listener?.onDragStart()
                return true
            }
            MotionEvent.ACTION_POINTER_DOWN -> {
                scrolling = true
                return true
            }
            MotionEvent.ACTION_MOVE -> {
                if (scrolling && event.pointerCount >= 2) {
                    val dy = event.getY(0) - lastY
                    lastY = event.getY(0)
                    listener?.onScroll(dy)
                    return true
                }
                val index = event.findPointerIndex(primaryId)
                if (index < 0) return true
                val x = event.getX(index)
                val y = event.getY(index)
                if (hypot(x - downX, y - downY) > slop) moved = true
                val dx = x - lastX
                val dy = y - lastY
                lastX = x
                lastY = y
                if (dragging) listener?.onDragMove(dx, dy) else listener?.onDelta(dx, dy)
                return true
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                val wasMoved = moved
                if (dragging) {
                    listener?.onDragEnd()
                } else if (!wasMoved && !scrolling && event.actionMasked == MotionEvent.ACTION_UP) {
                    listener?.onTap()
                }
                if (event.actionMasked == MotionEvent.ACTION_UP && !scrolling) {
                    listener?.onRelease(wasMoved)
                }
                dragging = false
                scrolling = false
                return true
            }
        }
        return true
    }

    override fun onDraw(canvas: Canvas) {
        val step = context.dp(14)
        val radius = context.dpf(1.4f)
        var y = step
        while (y < height) {
            var x = step
            while (x < width) {
                canvas.drawCircle(x.toFloat(), y.toFloat(), radius, dotPaint)
                x += step
            }
            y += step
        }
    }
}
