<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class JoinRequest extends Model
{
    protected $table = 'pengajuan';
    public $timestamps = false;
    protected $fillable = [
        'user_id',
        'proyek_id',
        'jenis_pengajuan',
        'deskripsi',
        'tanggal',
        'status',
    ];

    protected $casts = [
        'tanggal' => 'datetime',
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'proyek_id');
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(Student::class, 'user_id', 'id');
    }

    public function invitedStudent(): BelongsTo
    {
        return $this->belongsTo(Student::class, 'user_id', 'id');
    }

    public function getInvitedStudentAttribute(): ?Student
    {
        return $this->student;
    }

    public function getProjectTitleAttribute(): string
    {
        return $this->project?->title ?: ($this->project?->nama_proyek ?? 'Proyek #' . $this->proyek_id);
    }

    public function getInviterNameAttribute(): string
    {
        return $this->project?->owner_name ?: ($this->project?->owner?->name ?? 'Inisiator');
    }

    public function getInviterStudentIdAttribute(): ?int
    {
        return $this->project?->pembuat_id;
    }

    public function getInvitedStudentIdAttribute(): ?int
    {
        return $this->user_id;
    }

    public function getRoleOfferedAttribute(): string
    {
        $desc = (string) $this->deskripsi;
        if (str_contains($desc, ':')) {
            $parts = explode(':', $desc, 2);
            $role = trim($parts[0]);
            if (!empty($role)) {
                return $role;
            }
        }
        return $this->jenis_pengajuan === 'undangan' ? 'Anggota Tim' : ($this->jenis_pengajuan ?: 'Anggota Tim');
    }

    public function getDeclineReasonAttribute(): ?string
    {
        $desc = (string) $this->deskripsi;
        if (str_contains($desc, 'Alasan penolakan:')) {
            $parts = explode('Alasan penolakan:', $desc, 2);
            return trim($parts[1]);
        }
        return null;
    }

    public function getProjectIdAttribute(): int
    {
        return (int) $this->proyek_id;
    }

    public function getStudentIdAttribute(): int
    {
        return (int) $this->user_id;
    }

    public function getRoleAppliedAttribute(): ?string
    {
        return $this->jenis_pengajuan;
    }

    public function getMessageAttribute(): ?string
    {
        return $this->deskripsi;
    }

    public function getCreatedAtAttribute(): mixed
    {
        return $this->tanggal;
    }

    public function getStatusAttribute(): string
    {
        return match ($this->attributes['status'] ?? '') {
            'menunggu' => 'pending',
            'diterima' => 'accepted',
            'ditolak' => 'rejected',
            default => (string) ($this->attributes['status'] ?? ''),
        };
    }

    public function setStatusAttribute(string $value): void
    {
        $this->attributes['status'] = match ($value) {
            'pending' => 'menunggu',
            'accepted' => 'diterima',
            'rejected' => 'ditolak',
            default => $value,
        };
    }
}
