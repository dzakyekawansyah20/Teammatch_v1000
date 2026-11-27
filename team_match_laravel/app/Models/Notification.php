<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Builder;

class Notification extends Model
{
    protected $table = 'notifikasi';
    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'judul',
        'pesan',
        'tipe',
        'kategori',
        'relasi_id',
        'data',
        'is_admin',
        'status',
        'waktu',
    ];

    protected $casts = [
        'waktu' => 'datetime',
        'data' => 'array',
        'is_admin' => 'boolean',
    ];

    protected $appends = [
        'is_read',
        'action',
        'detail',
        'time',
        'type',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function getIsReadAttribute(): bool
    {
        return in_array($this->status, ['sudah_dibaca', 'dibaca', 'read'], true);
    }

    public function getActionAttribute(): ?string
    {
        return $this->judul ?: $this->tipe;
    }

    public function getDetailAttribute(): string
    {
        return (string) $this->pesan;
    }

    public function getTimeAttribute(): mixed
    {
        return $this->waktu ? $this->waktu->diffForHumans() : null;
    }

    public function getTypeAttribute(): ?string
    {
        return $this->tipe ?: 'info';
    }

    public function scopeForUser(Builder $query, int|string $userId): Builder
    {
        return $query->where('user_id', (int) $userId)->where('is_admin', false);
    }

    public function scopeForAdmin(Builder $query): Builder
    {
        return $query->where('is_admin', true);
    }

    public function scopeUnread(Builder $query): Builder
    {
        return $query->whereNotIn('status', ['sudah_dibaca', 'dibaca', 'read']);
    }

    public function scopeRead(Builder $query): Builder
    {
        return $query->whereIn('status', ['sudah_dibaca', 'dibaca', 'read']);
    }

    public function markAsRead(): bool
    {
        return $this->update(['status' => 'sudah_dibaca']);
    }
}

