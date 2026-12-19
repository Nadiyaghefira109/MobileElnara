<?php

use App\Http\Controllers\Api\KlinikApiController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| RESTful API Routes - Rumah Sunat Elnara (Klinik El Medika)
| Spesifikasi Bab III Tabel 3.6
|--------------------------------------------------------------------------
*/

Route::get('/paket-sunat', [KlinikApiController::class, 'getPaketSunat']);
Route::get('/dokters', [KlinikApiController::class, 'getDokters']);
Route::get('/antrean/hari-ini', [KlinikApiController::class, 'getAntreanHariIni']);
Route::get('/klinik-info', [KlinikApiController::class, 'getKlinikInfo']);
