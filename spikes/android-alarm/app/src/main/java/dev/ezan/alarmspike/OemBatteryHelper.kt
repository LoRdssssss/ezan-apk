package dev.ezan.alarmspike

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings

object OemBatteryHelper {
    enum class OemBrand { XIAOMI, SAMSUNG, OTHER }

    fun detectBrand(): OemBrand {
        val mfg = Build.MANUFACTURER.lowercase()
        return when {
            mfg.contains("xiaomi") || mfg.contains("redmi") || mfg.contains("poco") -> OemBrand.XIAOMI
            mfg.contains("samsung") -> OemBrand.SAMSUNG
            else -> OemBrand.OTHER
        }
    }

    fun isIgnoringBatteryOptimizations(context: Context): Boolean {
        val pm = context.getSystemService(PowerManager::class.java)
        return pm.isIgnoringBatteryOptimizations(context.packageName)
    }

    fun guidanceText(): String = when (detectBrand()) {
        OemBrand.XIAOMI ->
            "Xiaomi/MIUI/HyperOS: (1) Pil tasarrufu -> 'Kısıtlama yok', (2) Otomatik başlatma (Autostart) -> Açık, (3) Son kullanılanlardan kilitleyin."
        OemBrand.SAMSUNG ->
            "Samsung One UI: Pil -> 'Kısıtlanmamış' seçin; 'Uyuyan/Derin uyuyan uygulamalar' listesinde olmadığından emin olun."
        OemBrand.OTHER ->
            "Pil optimizasyonunu devre dışı bırakın ('Kısıtlanmamış')."
    }

    fun openBatteryOptimizationSettings(context: Context) {
        val appBattery = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:${context.packageName}")
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            context.startActivity(appBattery)
        } catch (_: Exception) {
            val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(fallback)
        }
    }

    fun openOemAutostartIfAvailable(context: Context): Boolean {
        val candidates = listOf(
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"),
            ComponentName("com.samsung.android.sm", "com.samsung.android.sm.ui.battery.BatteryActivity"),
        )
        for (component in candidates) {
            val intent = Intent().setComponent(component).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (context.packageManager.resolveActivity(intent, 0) != null) {
                context.startActivity(intent)
                return true
            }
        }
        openBatteryOptimizationSettings(context)
        return false
    }
}
