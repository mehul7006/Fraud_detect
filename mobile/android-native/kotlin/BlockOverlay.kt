package com.fraudshield.app

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Owner request 2026-12-02: every time a blocked fake / dangerous / suspicious site is opened, FraudShield's page must
 * come up over the browser saying it blocked the site and the site has no internet access.
 * Device finding (OnePlus, Android 14): Android refuses to OPEN an app screen from the background ("Background activity
 * launch blocked ... callingUidHasAnyVisibleWindow: false") even with "Display over other apps". So FraudShield DRAWS the
 * page itself as an overlay window (what that permission allows). "Details" then opens the full page in the app -
 * allowed, because FraudShield has a visible window at that moment.
 */
object BlockOverlay {
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var shown: View? = null

    fun canShow(ctx: Context) = Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(ctx)

    /** [site]: BlockedSite.DOMAIN / BRAND / OFFICIAL / APP. Returns false when Android does not allow an overlay. */
    fun show(ctx: Context, site: Map<String, String>): Boolean {
        if (!canShow(ctx)) return false
        val app = ctx.applicationContext
        main.post {
            try {
                hide(app)
                val v = build(app, site)
                val type = if (Build.VERSION.SDK_INT >= 26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                           else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
                val lp = WindowManager.LayoutParams(WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT, type,
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN, PixelFormat.TRANSLUCENT)
                lp.gravity = Gravity.CENTER
                (app.getSystemService(Context.WINDOW_SERVICE) as WindowManager).addView(v, lp)
                shown = v
            } catch (e: Exception) {
                android.util.Log.w("FraudShield", "block page overlay not shown: ${e.javaClass.simpleName}")
            }
        }
        return true
    }

    fun hide(ctx: Context) {
        val v = shown ?: return
        shown = null
        try { (ctx.applicationContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager).removeView(v) } catch (_: Exception) { }
    }

    private fun dp(ctx: Context, v: Int) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), ctx.resources.displayMetrics).toInt()

    private fun build(ctx: Context, site: Map<String, String>): View {
        val hi = CallNotifier.hindi()
        val domain = site[BlockedSite.DOMAIN] ?: ""
        val brand = site[BlockedSite.BRAND].orEmpty()
        val official = site[BlockedSite.OFFICIAL].orEmpty()
        val from = site[BlockedSite.APP].orEmpty()
        fun text(s: String, sizeSp: Float, color: Int, bold: Boolean = false) = TextView(ctx).apply {
            setText(s); setTextSize(TypedValue.COMPLEX_UNIT_SP, sizeSp); setTextColor(color)
            if (bold) typeface = Typeface.DEFAULT_BOLD
            setPadding(0, dp(ctx, 6), 0, dp(ctx, 6))
        }
        val card = LinearLayout(ctx).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(ctx, 24), dp(ctx, 28), dp(ctx, 24), dp(ctx, 20))
            background = GradientDrawable().apply { cornerRadius = dp(ctx, 28).toFloat(); setColor(Color.WHITE) }
        }
        val red = Color.parseColor("#B91C1C")
        val dark = Color.parseColor("#111827")
        card.addView(text("🛡  FraudShield", 16f, red, bold = true))
        card.addView(text(if (hi) "यह साइट FraudShield ने रोक दी" else "This site is blocked by FraudShield", 24f, dark, bold = true))
        card.addView(text(domain, 18f, red, bold = true))
        card.addView(text(
            if (hi) "इस साइट के लिए इंटरनेट बंद है - यह आपके फ़ोन पर किसी भी ब्राउज़र या ऐप में नहीं खुलेगी।"
            else "No internet access for this site - it will not open in any browser or app on your phone.", 16f, dark))
        if (brand.isNotBlank()) card.addView(text(
            if (hi) "यह $brand जैसी दिखती है, पर $brand नहीं है।" + (if (official.isNotBlank()) " असली साइट: $official" else "")
            else "It looks like $brand but is NOT $brand." + (if (official.isNotBlank()) " Real site: $official" else ""), 16f, dark))
        else card.addView(text(
            if (hi) "FraudShield ने इसे नकली, ख़तरनाक या संदिग्ध पाया।" else "FraudShield found it fake, dangerous or suspicious.", 16f, dark))
        card.addView(text(
            if (hi) "ब्राउज़र जो \"can't reach this page\" दिखाता है, वह FraudShield की रोक है। कोई पासवर्ड, OTP या कार्ड जानकारी न डालें।"
            else "The browser's \"can't reach this page\" is FraudShield's block. Do not enter any password, OTP or card details.", 14f, Color.parseColor("#374151")))
        if (from.isNotBlank()) card.addView(text((if (hi) "यहाँ से खोला गया: " else "Opened from: ") + from, 13f, Color.parseColor("#6B7280")))

        val buttons = LinearLayout(ctx).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.END; setPadding(0, dp(ctx, 12), 0, 0) }
        val details = Button(ctx).apply {
            text = if (hi) "पूरी जानकारी" else "Details"
            isAllCaps = false
            setOnClickListener {
                // a visible FraudShield window exists right now -> Android allows opening the app
                try {
                    BlockedSite.setPending(site) // in memory - nothing in the intent another app could fake
                    ctx.startActivity(Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP))
                } catch (_: Exception) { }
                hide(ctx)
            }
        }
        val close = Button(ctx).apply {
            text = if (hi) "ठीक है, बंद करें" else "OK, close"
            isAllCaps = false
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply { cornerRadius = dp(ctx, 20).toFloat(); setColor(red) }
            setOnClickListener { hide(ctx) }
        }
        buttons.addView(details)
        buttons.addView(close, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply { marginStart = dp(ctx, 8) })
        card.addView(buttons)

        // owner request 2026-12-05: Settings > "Let me open suspicious links after a warning" - only for a site that is
        // SUSPICIOUS (never a known fake / brand copy): "Open anyway" -> "Are you sure?" -> it opens for 1 hour
        if (site[BlockedSite.SUSPICIOUS] == "1" && LinkTrust.openSuspicious(ctx)) {
            val anyway = Button(ctx).apply {
                text = if (hi) "फिर भी खोलें" else "Open anyway"
                isAllCaps = false
                setTextColor(Color.parseColor("#6B7280"))
                setBackgroundColor(Color.TRANSPARENT)
                setOnClickListener {
                    card.removeAllViews()
                    card.addView(text("🛡  FraudShield", 16f, red, bold = true))
                    card.addView(text(if (hi) "क्या आप सच में यह साइट खोलना चाहते हैं?" else "Do you really want to open this site?", 22f, dark, bold = true))
                    card.addView(text(domain, 18f, red, bold = true))
                    card.addView(text(
                        if (hi) "FraudShield को इसमें धोखे के संकेत मिले। तभी खोलें जब आप भेजने वाले को जानते हों। कोई पासवर्ड, OTP, PIN या कार्ड जानकारी न डालें।"
                        else "FraudShield found warning signs on it. Open it only if you know the sender. Never enter a password, OTP, PIN or card details there.",
                        16f, dark))
                    val row = LinearLayout(ctx).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.END; setPadding(0, dp(ctx, 12), 0, 0) }
                    val cancel = Button(ctx).apply {
                        text = if (hi) "नहीं, बंद करें" else "No, keep it blocked"
                        isAllCaps = false
                        setTextColor(Color.WHITE)
                        background = GradientDrawable().apply { cornerRadius = dp(ctx, 20).toFloat(); setColor(red) }
                        setOnClickListener { hide(ctx) }
                    }
                    val yes = Button(ctx).apply {
                        text = if (hi) "हाँ, खोलें" else "Yes, open it"
                        isAllCaps = false
                        setOnClickListener {
                            FraudVpnService.guard.openAnyway(domain, LinkTrust.OPEN_ANYWAY_MS)
                            FraudVpnService.cache.clear()
                            hide(ctx)
                            try {
                                ctx.startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse(LinkTrust.urlFor(ctx, domain)))
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            } catch (_: Exception) { }
                        }
                    }
                    row.addView(yes)
                    row.addView(cancel, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply { marginStart = dp(ctx, 8) })
                    card.addView(row)
                }
            }
            card.addView(anyway, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply { gravity = Gravity.END })
        } else if (site[BlockedSite.SUSPICIOUS] == "1") {
            // where the choice is (owner request 2026-12-05: easy to find) - the person decides, FraudShield does not open it
            card.addView(text(if (hi) "भेजने वाले को जानते हैं? FraudShield > लिंक सुरक्षा में \"चेतावनी के बाद संदिग्ध लिंक खोलने दें\" चालू करें, या उस चैट को भरोसेमंद चैट में जोड़ें।"
                else "Know the sender? In FraudShield > Link protection, switch on \"Let me open suspicious links after a warning\", or add that chat to Trusted chats.", 13f, Color.parseColor("#6B7280")))
        }

        val scroll = ScrollView(ctx).apply { addView(card) }
        return LinearLayout(ctx).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#CC7F1D1D")) // dim red over the browser
            setPadding(dp(ctx, 16), dp(ctx, 16), dp(ctx, 16), dp(ctx, 16))
            addView(scroll, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT))
            isClickable = true // touches do not fall through to the fake site behind
        }
    }
}
