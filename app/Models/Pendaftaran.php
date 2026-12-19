<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Pendaftaran extends Model
{
    use HasFactory;

    protected $fillable = [
        'no_pendaftaran',
        'no_antrean',
        'paket_sunat_id',
        'dokter_id',
        'nama_anak',
        'nik_anak',
        'tanggal_lahir',
        'usia_tahun',
        'usia_bulan',
        'nama_orang_tua',
        'no_whatsapp',
        'email',
        'alamat',
        'catatan_medis',
        'tanggal_tindakan',
        'sesi_waktu',
        'status',
        'status_pembayaran',
        'total_biaya',
        'token',
        'lokasi_tindakan',
        'patokan_lokasi',
        'kategori_khusus',
    ];

    protected $casts = [
        'tanggal_lahir' => 'date',
        'tanggal_tindakan' => 'date',
        'total_biaya' => 'integer',
    ];

    public function paketSunat(): BelongsTo
    {
        return $this->belongsTo(PaketSunat::class, 'paket_sunat_id');
    }

    public function dokter(): BelongsTo
    {
        return $this->belongsTo(Dokter::class, 'dokter_id');
    }

    public function order(): HasOne
    {
        return $this->hasOne(Order::class, 'pendaftaran_id');
    }

    /**
     * Algoritma collision-proof generator nomor pendaftaran sesuai Bab IV.2
     */
    public static function generateNoPendaftaran(): string
    {
        $today = Carbon::today()->format('Ymd');
        $prefix = "ELN-{$today}-";

        $maxNo = self::where('no_pendaftaran', 'LIKE', "{$prefix}%")
            ->orderBy('no_pendaftaran', 'desc')
            ->value('no_pendaftaran');

        if ($maxNo) {
            $lastNumber = (int) substr($maxNo, -3);
            $nextNumber = $lastNumber + 1;
        } else {
            $nextNumber = 1;
        }

        return sprintf("%s%03d", $prefix, $nextNumber);
    }

    /**
     * Generator nomor antrean harian per tanggal tindakan & sesi
     */
    public static function generateNoAntrean(string $tanggalTindakan): string
    {
        $countToday = self::whereDate('tanggal_tindakan', $tanggalTindakan)->count();
        $next = $countToday + 1;
        return sprintf("A-%02d", $next);
    }
}
