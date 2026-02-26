package com.automation.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class TriggerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val triggerEvent = when (intent.action) {
            Intent.ACTION_POWER_CONNECTED -> "CHARGING"
            Intent.ACTION_POWER_DISCONNECTED -> "CHARGING_STOPPED"
            "android.net.wifi.STATE_CHANGE" -> {
                val wifiState = intent.getIntExtra(
                    "wifi_state",
                    -1
                )
                if (wifiState == 3) "WIFI_CONNECTED" else null // 3 = WIFI_STATE_ENABLED
            }
            Intent.ACTION_BATTERY_LOW -> "BATTERY_LOW"
            else -> null
        }

        triggerEvent?.let { event ->
            AutomationApp.eventSink?.success(event)
        }
    }
}
