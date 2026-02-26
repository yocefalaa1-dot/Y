package com.automation.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.automation.app/channel"
    private val EVENT_CHANNEL = "com.automation.app/events"
    private var eventSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Method Channel
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "executeAction" -> {
                    val type = call.argument<String>("type") ?: ""
                    val params = call.argument<Map<String, Any>>("params") ?: emptyMap()
                    executeAction(type, params)
                    result.success(true)
                }
                "registerTrigger" -> {
                    val id = call.argument<String>("id") ?: ""
                    val triggerType = call.argument<String>("triggerType") ?: ""
                    registerTrigger(id, triggerType)
                    result.success(true)
                }
                "unregisterTrigger" -> {
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // Event Channel
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENT_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                AutomationApp.eventSink = events
            }
            override fun onCancel(arguments: Any?) {
                eventSink = null
                AutomationApp.eventSink = null
            }
        })

        // Start background service
        startAutomationService()
    }

    private fun executeAction(type: String, params: Map<String, Any>) {
        when (type) {
            "showNotification" -> {
                val title = params["title"] as? String ?: "AutoFlow"
                val body = params["body"] as? String ?: "تم تشغيل الأتمتة!"
                showNotification(title, body)
            }
            "enableWifi" -> setWifi(true)
            "disableWifi" -> setWifi(false)
            "openApp" -> {
                val packageName = params["packageName"] as? String ?: return
                openApp(packageName)
            }
            "playSound" -> {
                val notification = android.media.RingtoneManager.getDefaultUri(
                    android.media.RingtoneManager.TYPE_NOTIFICATION
                )
                android.media.RingtoneManager.getRingtone(applicationContext, notification)?.play()
            }
        }
    }

    private fun showNotification(title: String, body: String) {
        val channelId = "autoflow_channel"
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "AutoFlow Notifications",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            manager.createNotificationChannel(channel)
        }

        val notification = NotificationCompat.Builder(this, channelId)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(body)
            .setAutoCancel(true)
            .build()

        manager.notify(System.currentTimeMillis().toInt(), notification)
    }

    @Suppress("DEPRECATION")
    private fun setWifi(enable: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            wifiManager.isWifiEnabled = enable
        }
        // Android 10+ requires user to open Settings manually
    }

    private fun openApp(packageName: String) {
        val intent = packageManager.getLaunchIntentForPackage(packageName)
        if (intent != null) {
            startActivity(intent)
        }
    }

    private fun registerTrigger(id: String, triggerType: String) {
        // Triggers are handled by BroadcastReceiver in AndroidManifest
        // For TIME trigger, we could set an AlarmManager here
    }

    private fun startAutomationService() {
        val intent = Intent(this, AutomationService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }
}
