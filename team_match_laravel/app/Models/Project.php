<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Project extends Model
{
    protected $table = 'proyek';
    protected $primaryKey = 'id';
    protected $keyType = 'int';
    public $timestamps = false;

    protected $fillable = [
        'pembuat_id',
        'kategori_id',
        'nama_proyek',
        'deskripsi',
        'status',
        'member_slots',
        'jurusan',
        'preset_rekomendasi',
        'poster_url',
    ];

    protected $casts = [
        'tanggal_buat' => 'datetime',
    ];

    protected $appends = [
        'target_programs',
        'poster_url',
    ];

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'pembuat_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class, 'kategori_id');
    }

    public function members(): HasMany
    {
        return $this->hasMany(ProjectMember::class, 'proyek_id');
    }

    public function team(): HasOne
    {
        return $this->hasOne(ProjectMember::class, 'proyek_id');
    }

    public function memberCriteria(): HasMany
    {
        return $this->hasMany(MemberCriteria::class, 'proyek_id');
    }

    public function joinRequests(): HasMany
    {
        return $this->hasMany(JoinRequest::class, 'proyek_id');
    }

    public function getTitleAttribute(): string
    {
        return (string) $this->nama_proyek;
    }

    public function setTitleAttribute(string $value): void
    {
        $this->attributes['nama_proyek'] = $value;
    }

    public function getDescriptionAttribute(): ?string
    {
        return $this->deskripsi;
    }

    public function setDescriptionAttribute(?string $value): void
    {
        $this->attributes['deskripsi'] = $value;
    }

    public function getOwnerIdAttribute(): int
    {
        return (int) $this->pembuat_id;
    }

    public function getOwnerNameAttribute(): string
    {
        return (string) ($this->owner?->nama ?? '');
    }

    public function getProdiAttribute(): ?string
    {
        $programs = $this->target_programs;
        if (!empty($programs)) {
            return implode(', ', $programs);
        }

        return $this->attributes['jurusan'] ?? $this->owner?->student?->jurusan;
    }

    public function setProdiAttribute($value): void
    {
        if (is_array($value)) {
            $cleaned = array_values(array_unique(array_filter(array_map(fn($v) => strtoupper(trim((string) $v)), $value))));
            $this->attributes['jurusan'] = !empty($cleaned) ? implode(', ', $cleaned) : null;
        } else {
            $this->attributes['jurusan'] = $value;
        }
    }

    public function getCategoryNameAttribute(): ?string
    {
        if (empty($this->kategori_id)) {
            return null;
        }

        if ($this->relationLoaded('category')) {
            return $this->getRelation('category')?->nama_kategori;
        }

        return $this->category()->value('nama_kategori');
    }

    public function getCategoryAttribute(): ?string
    {
        return $this->categoryName;
    }

    public function getRequiredSkillsAttribute(): array
    {
        return $this->memberCriteria
            ->pluck('keahlian')
            ->filter()
            ->values()
            ->all();
    }

    public function getSkillSlotsAttribute(): array
    {
        return $this->memberCriteria
            ->filter(fn ($criteria) => (is_object($criteria) ? ($criteria->keahlian ?? null) : ($criteria['keahlian'] ?? null)) !== null)
            ->mapWithKeys(fn ($criteria) => [
                (is_object($criteria) ? $criteria->keahlian : $criteria['keahlian']) => (int) (is_object($criteria) ? ($criteria->jumlah_anggota ?? 1) : ($criteria['jumlah_anggota'] ?? 1)),
            ])
            ->all();
    }

    public function getMemberSlotsAttribute(): int
    {
        if (array_key_exists('member_slots', $this->attributes) && $this->attributes['member_slots'] !== null) {
            return (int) $this->attributes['member_slots'];
        }

        $slots = (int) $this->memberCriteria->sum(fn ($criteria) => is_object($criteria) ? ($criteria->jumlah_anggota ?? 0) : ($criteria['jumlah_anggota'] ?? 0));
        return $slots > 0 ? $slots : 0;
    }

    public function getFilledSlotsAttribute(): int
    {
        if (array_key_exists('filled_slots_count', $this->attributes)) {
            return (int) $this->attributes['filled_slots_count'];
        }

        if ($this->relationLoaded('joinRequests')) {
            return (int) $this->joinRequests->filter(fn ($r) => in_array($r->status, ['diterima', 'accepted']) || in_array($r->getRawOriginal('status'), ['diterima', 'accepted']))->count();
        }

        return (int) $this->joinRequests()->whereIn('status', ['diterima', 'accepted'])->count();
    }

    public function getRemainingSlotsAttribute(): int
    {
        return max(0, $this->member_slots - $this->filled_slots);
    }

    public function getIsFullAttribute(): bool
    {
        return $this->remaining_slots <= 0;
    }

    public function getDeadlineAttribute(): ?string
    {
        return null;
    }

    public function getPosterUrlAttribute(): ?string
    {
        $val = $this->attributes['poster_url'] ?? null;
        if (empty($val)) {
            return null;
        }

        if (str_starts_with($val, 'http://') || str_starts_with($val, 'https://')) {
            return $val;
        }

        $host = request()?->getSchemeAndHttpHost() ?: url('/');
        if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
            $host = 'http://127.0.0.1:8000';
        }

        return rtrim($host, '/') . '/' . ltrim($val, '/');
    }

    public function getTargetProgramsAttribute(): array
    {
        $raw = $this->attributes['jurusan'] ?? null;
        if (empty($raw)) {
            return [];
        }

        if (is_array($raw)) {
            $items = $raw;
        } else {
            $trimmed = trim((string) $raw);
            if (str_starts_with($trimmed, '[') && str_ends_with($trimmed, ']')) {
                $decoded = json_decode($trimmed, true);
                $items = is_array($decoded) ? $decoded : explode(',', $trimmed);
            } else {
                $items = explode(',', $trimmed);
            }
        }

        return array_values(array_unique(array_filter(array_map(fn($item) => strtoupper(trim((string) $item)), $items))));
    }

    public function getTargetCohortsAttribute(): array
    {
        return [];
    }

    public function getCriteriaWeightsAttribute(): array
    {
        return $this->projectCriteria
            ->mapWithKeys(fn (ProjectCriteria $criteria) => [
                (string) ($criteria->criterion?->nama_kriteria ?? $criteria->kriteria_id) => (float) $criteria->bobot,
            ])
            ->all();
    }

    public function projectCriteria(): HasMany
    {
        return $this->hasMany(ProjectCriteria::class, 'proyek_id');
    }

    public function getUrgencyAttribute(): string
    {
        return 'none';
    }

    public function setStatusAttribute(string $value): void
    {
        $this->attributes['status'] = match ($value) {
            'open', 'approved' => 'aktif',
            'completed' => 'selesai',
            'pending' => 'menunggu',
            'rejected' => 'ditolak',
            default => $value,
        };
    }

    public function getStatusAttribute(): string
    {
        return match ($this->attributes['status'] ?? '') {
            'aktif' => 'open',
            'selesai' => 'completed',
            'menunggu' => 'pending',
            'ditolak' => 'rejected',
            default => (string) ($this->attributes['status'] ?? ''),
        };
    }
}
