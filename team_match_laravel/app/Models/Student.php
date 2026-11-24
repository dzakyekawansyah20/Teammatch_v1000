<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Student extends Model
{
    protected $table = 'mahasiswa';
    protected $primaryKey = 'id';
    protected $keyType = 'int';
    public $incrementing = false;
    public $timestamps = false;

    protected $fillable = [
        'id',
        'nim',
        'jurusan',
        'angkatan',
    ];

    protected $casts = [
        'angkatan' => 'integer',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id', 'id');
    }

    public function profile(): HasOne
    {
        return $this->hasOne(Profile::class, 'user_id', 'id');
    }

    public function joinRequests(): HasMany
    {
        return $this->hasMany(JoinRequest::class, 'user_id', 'id');
    }

    public function getNameAttribute(): string
    {
        return (string) ($this->user?->nama ?? '');
    }

    public function getEmailAttribute(): ?string
    {
        return $this->user?->email;
    }

    public function getAvatarAttribute(): ?string
    {
        return $this->user?->avatar;
    }

    public function getProdiAttribute(): ?string
    {
        return $this->jurusan;
    }

    public function getCohortAttribute(): ?int
    {
        return $this->angkatan;
    }

    public function getBioAttribute(): ?string
    {
        return $this->profile?->bio;
    }

    public function getSkillsAttribute(): array
    {
        return $this->asList($this->profile?->keahlian);
    }

    private function getProfileExtra(): array
    {
        if (!$this->profile || empty($this->profile->pengalaman)) {
            return [];
        }
        $decoded = json_decode($this->profile->pengalaman, true);
        return is_array($decoded) ? $decoded : [];
    }

    public function getInterestsAttribute(): array
    {
        $minat = $this->profile?->minat;
        if (empty($minat)) {
            $extra = $this->getProfileExtra();
            $minat = $extra['minat'] ?? null;
        }
        return $this->asList($minat);
    }

    public function getPortfolioLinksAttribute(): array
    {
        $links = [];
        foreach ($this->portfolio_items as $item) {
            if (!empty($item['link'])) {
                $links[] = $item['link'];
            }
        }
        $tautan = $this->profile?->tautan;
        if (empty($tautan)) {
            $extra = $this->getProfileExtra();
            $tautan = $extra['tautan'] ?? null;
        }
        if (!empty($tautan)) {
            $links = array_merge($links, $this->asList($tautan));
        }
        return array_values(array_unique($links));
    }

    public function getPortfolioItemsAttribute(): array
    {
        $raw = $this->profile?->portofolio;
        if (empty($raw)) {
            return [];
        }
        $decoded = json_decode($raw, true);
        if (is_array($decoded)) {
            return array_map(function ($it) {
                if (!empty($it['link']) && !str_starts_with($it['link'], 'http')) {
                    $it['link'] = asset($it['link']);
                }
                if (!empty($it['file_url']) && !str_starts_with($it['file_url'], 'http')) {
                    $it['file_url'] = asset($it['file_url']);
                }
                $status = $it['verification_status'] ?? $it['status'] ?? 'menunggu';
                $it['verification_status'] = $status;
                $it['status'] = $status;
                $it['reviewer_notes'] = $it['reviewer_notes'] ?? null;
                $it['verified_at'] = $it['verified_at'] ?? null;
                $it['verified_by'] = $it['verified_by'] ?? null;
                return $it;
            }, $decoded);
        }
        return [
            [
                'id' => 'porto-' . $this->id,
                'title' => 'Portofolio Mahasiswa',
                'link' => str_starts_with($raw, 'http') ? $raw : asset($raw),
                'file_url' => str_starts_with($raw, 'http') ? $raw : asset($raw),
                'description' => $this->profile?->pengalaman ?: 'Berkas portofolio',
                'verification_status' => 'menunggu',
                'status' => 'menunggu',
                'reviewer_notes' => null,
                'verified_at' => null,
                'verified_by' => null,
            ]
        ];
    }

    public function getAvailabilityAttribute(): string
    {
        $avail = $this->profile?->ketersediaan;
        if (empty($avail)) {
            $extra = $this->getProfileExtra();
            $avail = $extra['ketersediaan'] ?? null;
        }
        $avail = strtolower($avail ?? 'tersedia');
        return match ($avail) {
            'terbatas' => 'Terbatas',
            'sibuk' => 'Sibuk',
            default => 'Tersedia',
        };
    }

    public function getActiveProjectAttribute(): ?array
    {
        // 1. Cek jika pembuat proyek aktif
        $owned = Project::where('pembuat_id', $this->id)
            ->whereIn('status', ['open', 'aktif', 'berjalan'])
            ->first();
        if ($owned) {
            return [
                'id' => (string) $owned->id,
                'name' => $owned->title ?: ($owned->nama_proyek ?? 'Proyek #' . $owned->id),
                'role' => 'Ketua Tim',
            ];
        }

        // 2. Cek jika pengajuan diterima
        $accepted = \Illuminate\Support\Facades\DB::table('pengajuan as p')
            ->join('proyek as pr', 'p.proyek_id', '=', 'pr.id')
            ->where('p.user_id', $this->id)
            ->where('p.status', 'diterima')
            ->select('pr.id', 'pr.nama_proyek', 'p.jenis_pengajuan')
            ->first();
        if ($accepted) {
            return [
                'id' => (string) $accepted->id,
                'name' => $accepted->nama_proyek ?? 'Proyek #' . $accepted->id,
                'role' => 'Anggota Tim',
            ];
        }

        return null;
    }

    public function getStatusTeamAttribute(): string
    {
        $active = $this->active_project;
        if ($active) {
            return $active['role'];
        }
        return 'Belum Ada Tim';
    }

    public function getActiveProjectIdAttribute(): ?string
    {
        return $this->active_project['id'] ?? null;
    }

    public function getActiveProjectNameAttribute(): ?string
    {
        return $this->active_project['name'] ?? null;
    }

    public function getGpaAttribute(): float
    {
        if ($this->profile && isset($this->profile->ipk) && $this->profile->ipk !== null) {
            return (float) $this->profile->ipk;
        }
        $extra = $this->getProfileExtra();
        if (isset($extra['ipk']) && $extra['ipk'] !== null) {
            return (float) $extra['ipk'];
        }
        return 3.50;
    }

    public function bookmarks(): HasMany
    {
        return $this->hasMany(StudentBookmark::class, 'user_id', 'id');
    }

    public function getHoursAvailableAttribute(): ?int
    {
        return null;
    }

    public function getProjectCountAttribute(): int
    {
        return Project::where('pembuat_id', $this->id)->count();
    }

    private function asList(?string $value): array
    {
        if ($value === null || trim($value) === '') {
            return [];
        }

        $decoded = json_decode($value, true);
        if (is_array($decoded)) {
            return array_values(array_filter($decoded, 'is_string'));
        }

        return array_values(array_filter(array_map('trim', preg_split('/[,;\n]+/', $value) ?: [])));
    }
}
