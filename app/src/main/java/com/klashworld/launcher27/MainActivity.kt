package com.klashworld.launcher27

import android.content.Intent
import android.content.pm.ResolveInfo
import android.os.Bundle
import android.widget.Button
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

data class LauncherApp(
    val label: String,
    val packageName: String
)

class MainActivity : AppCompatActivity() {

    private val installedApps = mutableListOf<LauncherApp>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        loadInstalledApps()
        setupDockButtons()
    }

    override fun onResume() {
        super.onResume()
        loadInstalledApps()
    }

    private fun loadInstalledApps() {
        val mainIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val resolveInfos: List<ResolveInfo> =
            packageManager.queryIntentActivities(mainIntent, 0)

        val apps = resolveInfos
            .mapNotNull { info ->
                val pkg = info.activityInfo?.packageName ?: return@mapNotNull null
                if (pkg == packageName) return@mapNotNull null
                val title = info.loadLabel(packageManager)?.toString()?.trim().orEmpty()
                if (title.isEmpty()) return@mapNotNull null
                LauncherApp(label = title, packageName = pkg)
            }
            .distinctBy { it.packageName }
            .sortedBy { it.label.lowercase() }

        installedApps.clear()
        installedApps.addAll(apps)
    }

    private fun setupDockButtons() {
        findViewById<Button>(R.id.btn_all_apps).setOnClickListener {
            Toast.makeText(
                this,
                "Loaded ${installedApps.size} apps for KLASH LAUNCHER 27",
                Toast.LENGTH_SHORT
            ).show()
        }

        findViewById<Button>(R.id.btn_control_center).setOnClickListener {
            Toast.makeText(
                this,
                "Control Center coming in V2",
                Toast.LENGTH_SHORT
            ).show()
        }
    }
}
