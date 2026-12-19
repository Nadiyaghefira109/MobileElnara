<?php

use App\Http\Controllers\KlinikController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\PendaftaranController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes - Rumah Sunat Elnara Mobile Application
|--------------------------------------------------------------------------
*/

Route::get('/', [KlinikController::class, 'index'])->name('mobile.home');
Route::get('/paket/{id}', [KlinikController::class, 'paketDetail'])->name('mobile.paket.detail');
Route::get('/jadwal-dokter', [KlinikController::class, 'jadwalDokter'])->name('mobile.jadwal.dokter');
Route::get('/pendaftaran/paket-khusus', [PendaftaranController::class, 'create'])->name('mobile.pendaftaran.paket-khusus');
Route::post('/pendaftaran/paket-khusus', [PendaftaranController::class, 'store'])->name('mobile.pendaftaran.store');
Route::get('/tiket/{token}', [PaymentController::class, 'show'])->name('mobile.tiket.show');
Route::get('/tiket/{token}/status', [PaymentController::class, 'status'])->name('mobile.tiket.status');
