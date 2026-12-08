package app.gapai.touchpad

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.view.View

class CursorView(context: Context) : View(context) {
    var color: Int = 0xFFE25B45.toInt()
        set(value) {
            field = value
            invalidate()
        }
    var style: String = "arrow"
        set(value) {
            field = value
            invalidate()
        }

    var hotspotX: Float = 0f
        private set
    var hotspotY: Float = 0f
        private set

    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        color = Color.WHITE
    }
    private val shadow = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x66000000 }

    override fun onDraw(canvas: Canvas) {
        val size = width.coerceAtMost(height).toFloat()
        stroke.strokeWidth = size * 0.045f
        when (style) {
            "dot" -> drawDot(canvas, size)
            "cross" -> drawCross(canvas, size)
            else -> drawArrow(canvas, size)
        }
    }

    private fun drawArrow(canvas: Canvas, size: Float) {
        hotspotX = size * 0.16f
        hotspotY = size * 0.10f
        val path = Path().apply {
            moveTo(size * 0.16f, size * 0.10f)
            lineTo(size * 0.16f, size * 0.82f)
            lineTo(size * 0.36f, size * 0.62f)
            lineTo(size * 0.58f, size * 0.88f)
            lineTo(size * 0.72f, size * 0.76f)
            lineTo(size * 0.48f, size * 0.50f)
            lineTo(size * 0.78f, size * 0.48f)
            close()
        }
        canvas.save()
        canvas.translate(size * 0.04f, size * 0.05f)
        canvas.drawPath(path, shadow)
        canvas.restore()
        fill.color = color
        canvas.drawPath(path, fill)
        canvas.drawPath(path, stroke)
    }

    private fun drawDot(canvas: Canvas, size: Float) {
        hotspotX = size / 2f
        hotspotY = size / 2f
        fill.color = color
        canvas.drawCircle(size / 2f, size / 2f, size * 0.22f, shadow)
        canvas.drawCircle(size / 2f, size / 2f, size * 0.18f, fill)
        canvas.drawCircle(size / 2f, size / 2f, size * 0.18f, stroke)
    }

    private fun drawCross(canvas: Canvas, size: Float) {
        hotspotX = size / 2f
        hotspotY = size / 2f
        stroke.color = color
        stroke.strokeWidth = size * 0.08f
        val inset = size * 0.22f
        canvas.drawLine(inset, size / 2f, size - inset, size / 2f, stroke)
        canvas.drawLine(size / 2f, inset, size / 2f, size - inset, stroke)
        stroke.color = Color.WHITE
        stroke.strokeWidth = size * 0.035f
        canvas.drawCircle(size / 2f, size / 2f, size * 0.16f, stroke)
        stroke.color = Color.WHITE
    }
}
