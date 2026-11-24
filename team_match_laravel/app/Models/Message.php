<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Message extends Model
{
    protected $table = 'chat';
    public $timestamps = false;
    protected $fillable = [
        'pengirim_id',
        'penerima_id',
        'pesan',
        'waktu',
        'dibaca',
    ];

    protected $casts = [
        'waktu' => 'datetime',
        'dibaca' => 'boolean',
    ];

    public function sender(): BelongsTo
    {
        return $this->belongsTo(User::class, 'pengirim_id');
    }

    public function receiver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'penerima_id');
    }

    public function getSenderIdAttribute(): int
    {
        return (int) $this->pengirim_id;
    }

    public function getReceiverIdAttribute(): int
    {
        return (int) $this->penerima_id;
    }

    public function getBodyAttribute(): string
    {
        return (string) $this->pesan;
    }

    public function getSentAtAttribute(): mixed
    {
        return $this->waktu
            ? \Carbon\Carbon::parse($this->waktu, 'Asia/Jakarta')->toIso8601String()
            : now()->setTimezone('Asia/Jakarta')->toIso8601String();
    }

    public function getIsReadAttribute(): bool
    {
        return (bool) $this->dibaca;
    }
}
