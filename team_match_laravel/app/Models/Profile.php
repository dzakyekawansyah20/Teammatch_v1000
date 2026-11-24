<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Profile extends Model
{
    protected $table = 'profil';
    public $timestamps = false;
    protected $fillable = [
        'user_id',
        'bio',
        'keahlian',
        'portofolio',
        'pengalaman',
        'ketersediaan',
        'ipk',
        'minat',
        'tautan',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
