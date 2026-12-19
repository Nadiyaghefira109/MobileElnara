package com.elnara.rumahsunat

import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.appcompat.app.AppCompatActivity

/**
 * SplashActivity - Layar Pembuka Statis Sesuai Progres Minggu Ke-2
 * Menempatkan posisi logo Rumah Sunat Elnara dan nama klinik di bagian tengah layar
 * dengan penundaan otomatis transisi ke MainActivity.
 */
class SplashActivity : AppCompatActivity() {

    private val splashDelay: Long = 3000 // 3 detik

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_splash)

        // Penanganan transisi ke Halaman Utama
        Handler(Looper.getMainLooper()).postDelayed({
            val intent = Intent(this@SplashActivity, MainActivity::class.java)
            startActivity(intent)
            finish()
        }, splashDelay)
    }
}
