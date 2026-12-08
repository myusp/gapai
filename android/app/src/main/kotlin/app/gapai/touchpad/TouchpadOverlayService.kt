package app.gapai.touchpad

import android.accessibilityservice.AccessibilityService
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ComponentCallbacks
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.media.AudioManager
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import android.graphics.Rect
import android.graphics.Point
import android.os.Handler
import android.os.Looper
import android.widget.HorizontalScrollView
import kotlin.math.hypot
import kotlin.math.roundToInt

class TouchpadOverlayService : Service() {
    private lateinit var windowManager: WindowManager
    private lateinit var settings: PadSettings
    private var panelView: View? = null
    private var panelParams: WindowManager.LayoutParams? = null
    private var cursorView: CursorView? = null
    private var cursorParams: WindowManager.LayoutParams? = null
    private var bubbleView: View? = null
    private var bubbleParams: WindowManager.LayoutParams? = null
    private var touchpad: TouchpadView? = null
    private var dragChip: TextView? = null
    private var recordChip: TextView? = null
    private var largeChip: TextView? = null
    private var cursorX = 0f
    private var cursorY = 0f
    private var scrollAccum = 0f
    private var dragMode = false
    private var recording = false
    private var recordLarge = false
    private var motions: List<SavedMotion> = emptyList()
    private val samples = ArrayList<Pair<Float, Float>>()
    private val ui = Handler(Looper.getMainLooper())
    private var playGen = 0

    private val callbacks = object : ComponentCallbacks {
        override fun onConfigurationChanged(newConfig: Configuration) {
            clampCursor()
            panelView?.post { positionPanel(settings.anchor != "free") }
        }

        override fun onLowMemory() = Unit
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        running = true
        windowManager = getSystemService(WindowManager::class.java)
        settings = PadSettings.load(this)
        val bounds = screenBounds()
        cursorX = bounds.exactCenterX()
        cursorY = bounds.exactCenterY()
        createChannel()
        registerComponentCallbacks(callbacks)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!startAsForeground()) return START_NOT_STICKY
        when (intent?.action) {
            ACTION_STOP -> {
                shutdown()
                return START_NOT_STICKY
            }
            ACTION_RELOAD -> {
                settings = PadSettings.load(this)
                motions = MotionLibrary.load(this)
                rebuild()
            }
            ACTION_PLACE -> {
                val anchor = intent.getStringExtra(EXTRA_ANCHOR) ?: "bottom"
                settings = settings.copy(anchor = anchor)
                PadSettings.save(this, settings)
                rebuild()
            }
            ACTION_PLAY -> playById(intent.getStringExtra(EXTRA_MOTION))
            else -> if (panelView == null && bubbleView == null) showPanel()
        }
        showCursor()
        return START_STICKY
    }

    override fun onDestroy() {
        unregisterComponentCallbacks(callbacks)
        detach(panelView)
        detach(cursorView)
        detach(bubbleView)
        panelView = null
        cursorView = null
        bubbleView = null
        running = false
        if (instance === this) instance = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun startAsForeground(): Boolean {
        return try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(NOTIF_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(NOTIF_ID, notification)
            }
            true
        } catch (_: SecurityException) {
            toast("Izinkan notifikasi Gapai, lalu mulai lagi.")
            stopSelf()
            false
        }
    }

    private fun shutdown() {
        detach(panelView)
        detach(cursorView)
        detach(bubbleView)
        panelView = null
        cursorView = null
        bubbleView = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun rebuild() {
        val minimized = bubbleView != null && panelView == null
        detach(panelView)
        detach(bubbleView)
        panelView = null
        bubbleView = null
        if (minimized) showBubble() else showPanel()
        showCursor()
    }

    private fun showPanel() {
        detach(bubbleView)
        bubbleView = null
        motions = MotionLibrary.load(this)
        val side = settings.anchor == "left" || settings.anchor == "right"
        val bounds = screenBounds()
        val width = if (side) dp(200) else (bounds.width() - dp(24)).coerceAtMost(dp(520))
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(10), dp(8), dp(10), dp(10))
            background = panelBackground()
        }
        root.addView(buildHeader())
        root.addView(buttonRow(listOf(
            "Atas" to { swipe(0f, -1f) },
            "Kiri" to { swipe(-1f, 0f) },
            "Tahan" to { longPress() },
            "Kanan" to { swipe(1f, 0f) },
            "Bawah" to { swipe(0f, 1f) },
        )))
        val pad = TouchpadView(this).apply {
            background = paperBackground()
            contentDescription = "Bidang touchpad"
            listener = padListener
            dragMode = dragMode
        }
        touchpad = pad
        root.addView(pad, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            dp(((if (side) 168 else 124) * settings.scale).roundToInt()),
        ).apply { topMargin = dp(6); bottomMargin = dp(6) })
        root.addView(buttonRow(listOf(
            "Balik" to { global(AccessibilityService.GLOBAL_ACTION_BACK) },
            "Awal" to { global(AccessibilityService.GLOBAL_ACTION_HOME) },
            "Menu" to { global(AccessibilityService.GLOBAL_ACTION_RECENTS) },
            "Notif" to { global(AccessibilityService.GLOBAL_ACTION_NOTIFICATIONS) },
            "Foto" to { screenshot() },
        )))
        val extra = buttonRow(listOf(
            "V-" to { volume(-1) },
            "V+" to { volume(1) },
            "Kunci" to { lockScreen() },
            "Daya" to { global(AccessibilityService.GLOBAL_ACTION_POWER_DIALOG) },
            "Seret" to { toggleDrag() },
        ))
        dragChip = extra.getChildAt(4) as? TextView
        root.addView(extra)
        val recordRow = buttonRow(listOf(
            "Titik" to { saveClickHere() },
            "Rekam" to { toggleRecord() },
            "Besar" to { toggleLarge() },
        ))
        recordChip = recordRow.getChildAt(1) as? TextView
        largeChip = recordRow.getChildAt(2) as? TextView
        root.addView(recordRow)
        if (motions.isNotEmpty()) root.addView(motionScroller())
        val params = overlayParams(width, WindowManager.LayoutParams.WRAP_CONTENT, touchable = true)
        panelParams = params
        panelView = root
        windowManager.addView(root, params)
        val observer = root.viewTreeObserver
        observer.addOnGlobalLayoutListener(object : android.view.ViewTreeObserver.OnGlobalLayoutListener {
            override fun onGlobalLayout() {
                if (root.width == 0) return
                if (observer.isAlive) observer.removeOnGlobalLayoutListener(this)
                positionPanel(settings.anchor != "free")
            }
        })
        paintDragChip()
        paintRecordChips()
    }

    private fun showBubble() {
        val bubble = TextView(this).apply {
            text = "G"
            gravity = Gravity.CENTER
            setTextColor(0xFFF4F0E8.toInt())
            textSize = 18f
            contentDescription = "Buka touchpad Gapai"
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(0xFF12141A.toInt())
            }
        }
        val params = overlayParams(dp(56), dp(56), touchable = true)
        params.x = settings.freeX
        params.y = settings.freeY
        bubble.setOnTouchListener(object : View.OnTouchListener {
            var startX = 0
            var startY = 0
            var rawX = 0f
            var rawY = 0f
            var moved = false
            override fun onTouch(view: View, event: MotionEvent): Boolean {
                when (event.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        startX = params.x
                        startY = params.y
                        rawX = event.rawX
                        rawY = event.rawY
                        moved = false
                        return true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = event.rawX - rawX
                        val dy = event.rawY - rawY
                        if (kotlin.math.hypot(dx, dy) > dp(6)) moved = true
                        params.x = (startX + dx).toInt()
                        params.y = (startY + dy).toInt()
                        windowManager.updateViewLayout(bubble, params)
                        return true
                    }
                    MotionEvent.ACTION_UP -> {
                        settings = settings.copy(anchor = "free", freeX = params.x, freeY = params.y)
                        PadSettings.save(this@TouchpadOverlayService, settings)
                        if (!moved) showPanel()
                        return true
                    }
                }
                return false
            }
        })
        bubbleParams = params
        bubbleView = bubble
        windowManager.addView(bubble, params)
    }

    private fun showCursor() {
        val existing = cursorView
        if (existing == null) {
            val view = CursorView(this)
            val size = cursorSize()
            val params = overlayParams(size, size, touchable = false)
            cursorParams = params
            cursorView = view
            windowManager.addView(view, params)
        }
        val view = cursorView ?: return
        view.color = settings.cursorColor
        view.style = settings.cursorStyle
        updateCursorWindow()
    }

    private fun updateCursorWindow() {
        val view = cursorView ?: return
        val params = cursorParams ?: return
        val size = cursorSize()
        params.width = size
        params.height = size
        val (hotX, hotY) = hotspot(size)
        params.x = (cursorX - hotX).toInt()
        params.y = (cursorY - hotY).toInt()
        try {
            windowManager.updateViewLayout(view, params)
        } catch (_: IllegalArgumentException) {
            windowManager.addView(view, params)
        }
    }

    private val padListener = object : TouchpadView.Listener {
        override fun onDelta(dx: Float, dy: Float) {
            moveCursor(dx, dy)
            if (recording) sampleCursor()
        }

        override fun onTap() {
            if (recording) return
            val service = GapaiAccessibilityService.instance
            if (service == null) {
                toast("Aktifkan aksesibilitas Gapai")
                return
            }
            service.tap(cursorX, cursorY)
            haptic()
        }

        override fun onScroll(dy: Float) {
            if (recording) return
            scrollAccum += dy
            if (kotlin.math.abs(scrollAccum) < dp(24)) return
            val service = GapaiAccessibilityService.instance ?: return
            val bounds = screenBounds()
            val target = (cursorY + scrollAccum).coerceIn(0f, bounds.height().toFloat())
            service.swipe(cursorX, cursorY, cursorX, target, 160)
            scrollAccum = 0f
        }

        override fun onDragStart() {
            if (recording) return
            GapaiAccessibilityService.instance?.beginDrag(cursorX, cursorY) ?: toast("Aktifkan aksesibilitas Gapai")
        }

        override fun onDragMove(dx: Float, dy: Float) {
            moveCursor(dx, dy)
            if (recording) sampleCursor() else GapaiAccessibilityService.instance?.moveDrag(cursorX, cursorY)
        }

        override fun onDragEnd() {
            if (recording) return
            GapaiAccessibilityService.instance?.endDrag()
            dragMode = false
            touchpad?.dragMode = false
            paintDragChip()
            haptic()
        }

        override fun onRelease(moved: Boolean) {
            if (!recording) return
            if (!moved || samples.size <= 1) saveClickHere() else finishPath()
        }
    }

    private fun moveCursor(dx: Float, dy: Float) {
        val bounds = screenBounds()
        cursorX = (cursorX + dx * settings.sensitivity).coerceIn(0f, bounds.width().toFloat())
        cursorY = (cursorY + dy * settings.sensitivity).coerceIn(0f, bounds.height().toFloat())
        updateCursorWindow()
    }

    private fun clampCursor() {
        val bounds = screenBounds()
        cursorX = cursorX.coerceIn(0f, bounds.width().toFloat())
        cursorY = cursorY.coerceIn(0f, bounds.height().toFloat())
        updateCursorWindow()
    }

    private fun swipe(xSign: Float, ySign: Float) {
        val service = GapaiAccessibilityService.instance ?: return toast("Aktifkan aksesibilitas Gapai")
        val bounds = screenBounds()
        val distance = dpf(settings.swipeDistanceDp)
        val x2 = (cursorX + xSign * distance).coerceIn(0f, bounds.width().toFloat())
        val y2 = (cursorY + ySign * distance).coerceIn(0f, bounds.height().toFloat())
        service.swipe(cursorX, cursorY, x2, y2)
    }

    private fun longPress() {
        val service = GapaiAccessibilityService.instance ?: return toast("Aktifkan aksesibilitas Gapai")
        service.longPress(cursorX, cursorY, settings.longPressMs.toLong())
    }

    private fun global(action: Int) {
        val service = GapaiAccessibilityService.instance ?: return toast("Aktifkan aksesibilitas Gapai")
        service.global(action)
    }

    private fun screenshot() {
        if (Build.VERSION.SDK_INT < 28) {
            toast("Tangkapan layar butuh Android 9")
            return
        }
        global(AccessibilityService.GLOBAL_ACTION_TAKE_SCREENSHOT)
    }

    private fun lockScreen() {
        if (Build.VERSION.SDK_INT < 28) {
            toast("Kunci layar butuh Android 9")
            return
        }
        global(AccessibilityService.GLOBAL_ACTION_LOCK_SCREEN)
    }

    private fun volume(direction: Int) {
        val audio = getSystemService(AudioManager::class.java)
        audio.adjustStreamVolume(
            AudioManager.STREAM_MUSIC,
            if (direction > 0) AudioManager.ADJUST_RAISE else AudioManager.ADJUST_LOWER,
            AudioManager.FLAG_SHOW_UI,
        )
    }

    private fun toggleDrag() {
        dragMode = !dragMode
        touchpad?.dragMode = dragMode
        paintDragChip()
        toast(if (dragMode) "Mode seret: geser lalu lepas" else "Mode seret mati")
    }

    private fun paintDragChip() {
        dragChip?.setTextColor(if (dragMode) 0xFFE25B45.toInt() else 0xFFF4F0E8.toInt())
    }

    private fun paintRecordChips() {
        recordChip?.setTextColor(if (recording) 0xFFE25B45.toInt() else 0xFFF4F0E8.toInt())
        largeChip?.setTextColor(if (recordLarge) 0xFFE25B45.toInt() else 0xFFF4F0E8.toInt())
    }

    private fun toggleRecord() {
        if (recording) {
            recording = false
            samples.clear()
            paintRecordChips()
            toast("Rekam dibatalkan")
            return
        }
        dragMode = false
        touchpad?.dragMode = false
        paintDragChip()
        recording = true
        samples.clear()
        sampleCursor()
        paintRecordChips()
        toast("Geser kursor, lepas untuk menyimpan")
    }

    private fun toggleLarge() {
        recordLarge = !recordLarge
        paintRecordChips()
        toast(if (recordLarge) "Gerak berikutnya memakai tombol besar" else "Tombol ukuran biasa")
    }

    private fun saveClickHere() {
        sampleCursor()
        val point = samples.lastOrNull() ?: normalizedCursor()
        remember(listOf(point), path = false)
    }

    private fun finishPath() {
        val path = thin(samples.toList())
        remember(path, path = path.size > 1)
    }

    private fun remember(points: List<Pair<Float, Float>>, path: Boolean) {
        recording = false
        samples.clear()
        if (points.isEmpty()) return
        if (motions.size >= MotionLibrary.LIMIT) {
            paintRecordChips()
            toast("Koleksi penuh, 24 gerak")
            return
        }
        val prefix = if (path) "Gerak" else "Klik"
        val count = motions.count { it.name.startsWith(prefix) } + 1
        val motion = SavedMotion(
            id = System.currentTimeMillis().toString(),
            name = "$prefix $count",
            points = points,
            large = recordLarge,
            clickAtEnd = true,
        )
        recordLarge = false
        motions = motions + motion
        MotionLibrary.save(this, motions)
        toast("Tersimpan: ${motion.name}")
        rebuild()
    }

    private fun sampleCursor() {
        val point = normalizedCursor()
        val last = samples.lastOrNull()
        if (last != null && hypot((point.first - last.first).toDouble(), (point.second - last.second).toDouble()) < 0.012) {
            return
        }
        samples.add(point)
    }

    private fun normalizedCursor(): Pair<Float, Float> {
        val bounds = screenBounds()
        val width = bounds.width().toFloat().coerceAtLeast(1f)
        val height = bounds.height().toFloat().coerceAtLeast(1f)
        return (cursorX / width).coerceIn(0f, 1f) to (cursorY / height).coerceIn(0f, 1f)
    }

    private fun thin(points: List<Pair<Float, Float>>): List<Pair<Float, Float>> {
        if (points.size <= 40) return points
        val step = (points.size / 38).coerceAtLeast(1)
        val kept = ArrayList<Pair<Float, Float>>()
        var index = 0
        while (index < points.lastIndex) {
            kept.add(points[index])
            index += step
        }
        kept.add(points.last())
        return kept
    }

    private fun motionScroller(): View {
        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        motions.forEach { motion -> row.addView(motionChip(motion)) }
        return HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            addView(row)
        }
    }

    private fun motionChip(motion: SavedMotion): TextView {
        val height = if (motion.large) dp(56) else dp(40)
        return TextView(this).apply {
            text = motion.name
            gravity = Gravity.CENTER
            setTextColor(0xFFF4F0E8.toInt())
            textSize = if (motion.large) 16f else 12f
            maxLines = 1
            minWidth = if (motion.large) dp(120) else dp(72)
            setPadding(dp(12), 0, dp(12), 0)
            background = GradientDrawable().apply {
                cornerRadius = dpf(12f)
                setColor(if (motion.large) 0xFFE25B45.toInt() else 0xFF2A2E38.toInt())
            }
            if (motion.large) setTextColor(0xFF1A120F.toInt())
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, height).apply {
                marginStart = dp(2)
                marginEnd = dp(2)
                topMargin = dp(6)
            }
            setOnClickListener {
                haptic()
                playMotion(motion)
            }
        }
    }

    private fun playById(id: String?) {
        if (id.isNullOrBlank()) return
        val motion = MotionLibrary.load(this).find { it.id == id } ?: return toast("Gerak tidak ada")
        playMotion(motion)
    }

    private fun playMotion(motion: SavedMotion) {
        val service = GapaiAccessibilityService.instance ?: return toast("Aktifkan aksesibilitas Gapai")
        val bounds = screenBounds()
        val absolute = motion.points.map { point ->
            point.first * bounds.width() to point.second * bounds.height()
        }
        service.play(absolute, motion.clickAtEnd)
        follow(absolute)
    }

    private fun follow(points: List<Pair<Float, Float>>) {
        val generation = ++playGen
        points.forEachIndexed { index, point ->
            ui.postDelayed({
                if (generation != playGen) return@postDelayed
                cursorX = point.first
                cursorY = point.second
                updateCursorWindow()
            }, index * 36L)
        }
    }

    private fun positionPanel(usePreset: Boolean) {
        val panel = panelView ?: return
        val params = panelParams ?: return
        if (panel.width == 0 || panel.height == 0) return
        val bounds = screenBounds()
        val margin = dp(12)
        val target = if (!usePreset && settings.anchor == "free") {
            settings.freeX to settings.freeY
        } else {
            when (settings.anchor) {
                "top" -> (bounds.width() - panel.width) / 2 to margin
                "left" -> margin to (bounds.height() - panel.height) / 2
                "right" -> bounds.width() - panel.width - margin to (bounds.height() - panel.height) / 2
                "free" -> settings.freeX to settings.freeY
                else -> (bounds.width() - panel.width) / 2 to bounds.height() - panel.height - margin
            }
        }
        params.x = target.first.coerceIn(-panel.width + dp(64), bounds.width() - dp(64))
        params.y = target.second.coerceIn(0, (bounds.height() - dp(64)).coerceAtLeast(0))
        try {
            windowManager.updateViewLayout(panel, params)
        } catch (_: IllegalArgumentException) {
            Unit
        }
    }

    private fun buildHeader(): View {
        val title = TextView(this).apply {
            text = "Gapai  ·  geser"
            setTextColor(0xFFF4F0E8.toInt())
            textSize = 13f
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            minimumHeight = dp(40)
            addView(title)
            addView(headerButton("Kecil") { minimizeToBubble() })
            addView(headerButton("Tutup") { shutdown() })
        }
        title.setOnTouchListener(object : View.OnTouchListener {
            var originX = 0
            var originY = 0
            var rawX = 0f
            var rawY = 0f
            override fun onTouch(view: View, event: MotionEvent): Boolean {
                val params = panelParams ?: return false
                val panel = panelView ?: return false
                when (event.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        originX = params.x
                        originY = params.y
                        rawX = event.rawX
                        rawY = event.rawY
                        return true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        params.x = (originX + event.rawX - rawX).toInt()
                        params.y = (originY + event.rawY - rawY).toInt()
                        windowManager.updateViewLayout(panel, params)
                        return true
                    }
                    MotionEvent.ACTION_UP -> {
                        settings = settings.copy(anchor = "free", freeX = params.x, freeY = params.y)
                        PadSettings.save(this@TouchpadOverlayService, settings)
                        return true
                    }
                }
                return false
            }
        })
        return row
    }

    private fun minimizeToBubble() {
        val params = panelParams
        if (params != null) {
            settings = settings.copy(anchor = "free", freeX = params.x, freeY = params.y)
            PadSettings.save(this, settings)
        }
        detach(panelView)
        panelView = null
        showBubble()
    }

    private fun headerButton(label: String, onClick: () -> Unit): TextView {
        return TextView(this).apply {
            text = label
            setTextColor(0xFFF4F0E8.toInt())
            textSize = 12f
            gravity = Gravity.CENTER
            setPadding(dp(10), dp(8), dp(10), dp(8))
            setOnClickListener { onClick() }
        }
    }

    private fun buttonRow(actions: List<Pair<String, () -> Unit>>): LinearLayout {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
        }
        actions.forEach { (label, action) ->
            row.addView(chip(label, action))
        }
        return row
    }

    private fun chip(label: String, onClick: () -> Unit): TextView {
        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(0xFFF4F0E8.toInt())
            textSize = 11f
            maxLines = 1
            minHeight = dp(40)
            background = GradientDrawable().apply {
                cornerRadius = dpf(12f)
                setColor(0xFF2A2E38.toInt())
            }
            layoutParams = LinearLayout.LayoutParams(0, dp(40), 1f).apply {
                marginStart = dp(2)
                marginEnd = dp(2)
                topMargin = dp(2)
            }
            setOnClickListener {
                haptic()
                onClick()
            }
        }
    }

    private fun panelBackground(): GradientDrawable {
        val alpha = (settings.opacity * 255).roundToInt().coerceIn(80, 255)
        return GradientDrawable().apply {
            cornerRadius = dpf(22f)
            setColor(android.graphics.Color.argb(alpha, 18, 20, 26))
        }
    }

    private fun paperBackground(): GradientDrawable {
        return GradientDrawable().apply {
            cornerRadius = dpf(16f)
            setColor(0xFFF4F0E8.toInt())
        }
    }

    private fun overlayParams(width: Int, height: Int, touchable: Boolean): WindowManager.LayoutParams {
        val flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED or
            if (touchable) 0 else WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
        return WindowManager.LayoutParams(
            width,
            height,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            flags,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
        }
    }

    private fun screenBounds(): Rect {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            windowManager.currentWindowMetrics.bounds
        } else {
            val point = Point()
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay.getRealSize(point)
            Rect(0, 0, point.x, point.y)
        }
    }

    private fun cursorSize(): Int = dp((34 * settings.cursorScale).roundToInt().coerceAtLeast(28))

    private fun hotspot(size: Int): Pair<Float, Float> {
        val side = size.toFloat()
        return when (settings.cursorStyle) {
            "dot", "cross" -> side / 2f to side / 2f
            else -> side * 0.16f to side * 0.10f
        }
    }

    private fun haptic() {
        if (!settings.haptic) return
        (panelView ?: bubbleView)?.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
    }

    private fun toast(message: String) {
        Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
    }

    private fun detach(view: View?) {
        if (view != null && view.parent != null) {
            windowManager.removeView(view)
        }
    }

    private fun createChannel() {
        val channel = NotificationChannel(CHANNEL, "Gapai", NotificationManager.IMPORTANCE_LOW)
        channel.description = "Status touchpad yang sedang menyala"
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val open = PendingIntent.getActivity(
            this,
            1,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return Notification.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat)
            .setContentTitle("Gapai menyala")
            .setContentText("Pindahkan touchpad jika panel tertutup area mati.")
            .setOngoing(true)
            .setContentIntent(open)
            .addAction(action("Bawah", "bottom"))
            .addAction(action("Atas", "top"))
            .addAction(actionStop())
            .build()
    }

    @Suppress("DEPRECATION")
    private fun action(label: String, anchor: String): Notification.Action {
        return Notification.Action(0, label, servicePending(ACTION_PLACE, anchor))
    }

    @Suppress("DEPRECATION")
    private fun actionStop(): Notification.Action {
        return Notification.Action(0, "Stop", servicePending(ACTION_STOP, null))
    }

    private fun servicePending(action: String, anchor: String?): PendingIntent {
        val intent = Intent(this, TouchpadOverlayService::class.java).setAction(action)
        if (anchor != null) intent.putExtra(EXTRA_ANCHOR, anchor)
        return PendingIntent.getService(
            this,
            action.hashCode() + (anchor?.hashCode() ?: 0),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    companion object {
        const val ACTION_STOP = "app.gapai.touchpad.STOP"
        const val ACTION_RELOAD = "app.gapai.touchpad.RELOAD"
        const val ACTION_PLACE = "app.gapai.touchpad.PLACE"
        const val ACTION_PLAY = "app.gapai.touchpad.PLAY"
        const val EXTRA_ANCHOR = "anchor"
        const val EXTRA_MOTION = "motion"
        private const val CHANNEL = "gapai"
        private const val NOTIF_ID = 41

        @Volatile
        private var running = false

        @Volatile
        var instance: TouchpadOverlayService? = null
            private set

        fun isRunning(): Boolean = running

        fun reload(context: Context) {
            if (!running) return
            context.startService(Intent(context, TouchpadOverlayService::class.java).setAction(ACTION_RELOAD))
        }

        fun place(context: Context, anchor: String) {
            if (!running) return
            context.startService(
                Intent(context, TouchpadOverlayService::class.java)
                    .setAction(ACTION_PLACE)
                    .putExtra(EXTRA_ANCHOR, anchor),
            )
        }

        fun play(context: Context, id: String) {
            if (!running) return
            context.startService(
                Intent(context, TouchpadOverlayService::class.java)
                    .setAction(ACTION_PLAY)
                    .putExtra(EXTRA_MOTION, id),
            )
        }
    }
}
