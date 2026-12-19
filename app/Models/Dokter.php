<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Dokter extends Model
{
    use HasFactory;

    protected $fillable = [
        'nama_dokter',
        'spesialisasi',
        'no_str',
        'hari_praktik',
        'jam_mulai',
        'jam_selesai',
        'is_active',
        'foto',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function pendaftarans(): HasMany
    {
        return $this->hasMany(Pendaftaran::class);
    }
}
