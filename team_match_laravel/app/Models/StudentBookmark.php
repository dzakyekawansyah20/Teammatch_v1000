<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudentBookmark extends Model
{
    protected $table = 'student_bookmarks';

    protected $fillable = [
        'user_id',
        'proyek_id',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function project()
    {
        return $this->belongsTo(Project::class, 'proyek_id');
    }
}
