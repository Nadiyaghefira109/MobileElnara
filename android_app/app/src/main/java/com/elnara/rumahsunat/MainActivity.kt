package com.elnara.rumahsunat

import android.os.Bundle
import android.widget.Button
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

/**
 * MainActivity - Tampilan Beranda Statis Sesuai Progres Minggu Ke-2
 * Memuat Header, Area Info Sesi Pagi/Sore, Kerangka Dokter & Jadwal, serta Daftar Paket Kasar.
 */
class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        // Penanganan tombol menu statis (belum tersambung ke backend/API)
        val btnBeranda = findViewById<Button>(R.id.btnNavBeranda)
        val btnPaket = findViewById<Button>(R.id.btnNavPaket)
        val btnDokter = findViewById<Button>(R.id.btnNavDokter)
        val btnDaftar = findViewById<Button>(R.id.btnNavDaftar)

        btnBeranda?.setOnClickListener {
            Toast.makeText(this, "Anda sudah berada di Beranda Utama", Toast.LENGTH_SHORT).show()
        }

        btnPaket?.setOnClickListener {
            Toast.makeText(this, "Modul Detail Paket akan disambungkan di Minggu ke-3", Toast.LENGTH_SHORT).show()
        }

        btnDokter?.setOnClickListener {
            Toast.makeText(this, "Jadwal Praktik aktif akan disambungkan via REST API", Toast.LENGTH_SHORT).show()
        }

        btnDaftar?.setOnClickListener {
            Toast.makeText(this, "Formulir Pendaftaran Online siap di Minggu ke-3", Toast.LENGTH_SHORT).show()
        }
    }
}
