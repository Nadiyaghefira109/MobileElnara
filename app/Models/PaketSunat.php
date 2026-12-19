<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class PaketSunat extends Model
{
    use HasFactory;

    protected $fillable = [
        'nama_paket',
        'metode',
        'harga',
        'deskripsi',
        'benefit',
        'badge',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'harga' => 'integer',
    ];

    public function pendaftarans(): HasMany
    {
        return $this->hasMany(Pendaftaran::class);
    }

    public function getBenefitListAttribute(): array
    {
        if (empty($this->benefit)) {
            return [];
        }
        return array_map('trim', explode("\n", str_replace("\r", "", $this->benefit)));
    }
}
