<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use App\Http\Controllers\ProyekController;
use App\Http\Controllers\CollaborationController;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use App\Models\User;
use App\Models\Notification;
use App\Services\NotificationService;

// Endpoint untuk mengecek user yang sedang login
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// Endpoint untuk menguji koneksi API
Route::get('/test', function () {
    return response()->json([
        'success' => true,
        'message' => 'Laravel API berhasil terhubung!',
    ]);
});

// Endpoint serve file uploads dengan header CORS untuk Flutter Web & Mobile
Route::get('/uploads/{path}', function (string $path) {
    $fullPath = public_path('uploads/' . ltrim($path, '/'));
    if (!file_exists($fullPath) || !is_file($fullPath)) {
        abort(404);
    }
    $mimeType = File::mimeType($fullPath) ?: 'application/octet-stream';
    return response()->file($fullPath, [
        'Content-Type' => $mimeType,
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Methods' => 'GET, OPTIONS',
        'Access-Control-Allow-Headers' => '*',
    ]);
})->where('path', '.*');

Route::options('/uploads/{path}', function () {
    return response('', 200, [
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Methods' => 'GET, OPTIONS',
        'Access-Control-Allow-Headers' => '*',
    ]);
})->where('path', '.*');

// Mengirim pesan
Route::post('/chat', function (Request $request) {
    $request->validate([
        'pengirim_id' => 'required',
        'penerima_id' => 'required',
        'pesan' => 'required|string',
    ]);

    $pengirimId = (int) preg_replace('/\D/', '', (string) $request->input('pengirim_id'));
    $penerimaId = (int) preg_replace('/\D/', '', (string) $request->input('penerima_id'));

    if (!$pengirimId || !$penerimaId) {
        return response()->json([
            'success' => false,
            'message' => 'pengirim_id dan penerima_id tidak valid',
        ], 422);
    }

    $now = now()->setTimezone('Asia/Jakarta');

    $id = DB::table('chat')->insertGetId([
        'pengirim_id' => $pengirimId,
        'penerima_id' => $penerimaId,
        'pesan' => $request->input('pesan'),
        'waktu' => $now,
        'dibaca' => false,
    ], 'id');

    $chat = DB::table('chat')->where('id', $id)->first();
    if ($chat) {
        $chat->dibaca = (bool) $chat->dibaca;
        $chat->waktu = \Carbon\Carbon::parse($chat->waktu, 'Asia/Jakarta')->toIso8601String();
    }

    return response()->json([
        'success' => true,
        'message' => 'Pesan berhasil dikirim',
        'data' => $chat,
    ], 201);
});

// Menandai pesan sebagai sudah dibaca ketika penerima membuka percakapan
Route::post('/chat/read', function (Request $request) {
    $pengirimRaw = $request->input('pengirim_id') ?? $request->input('partner_id');
    $penerimaRaw = $request->input('penerima_id') ?? $request->input('user_id');

    $pengirimId = (int) preg_replace('/\D/', '', (string) $pengirimRaw);
    $penerimaId = (int) preg_replace('/\D/', '', (string) $penerimaRaw);

    if (!$pengirimId || !$penerimaId) {
        return response()->json([
            'success' => false,
            'message' => 'pengirim_id dan penerima_id wajib diisi',
        ], 422);
    }

    // Hanya tandai pesan yang dikirim oleh lawan bicara kepada mahasiswa yang sedang membuka percakapan
    $updatedCount = DB::table('chat')
        ->where('pengirim_id', $pengirimId)
        ->where('penerima_id', $penerimaId)
        ->where('dibaca', false)
        ->update(['dibaca' => true]);

    return response()->json([
        'success' => true,
        'message' => 'Pesan berhasil ditandai sebagai sudah dibaca',
        'updated_count' => $updatedCount,
    ]);
});

// Menghapus satu bubble pesan chat berdasarkan ID pesan
$deleteSingleMessageHandler = function (Request $request, $id) {
    $id = (int) preg_replace('/\D/', '', (string) $id);
    $userIdRaw = $request->input('user_id') ?? $request->header('X-User-Id');
    $userId = (int) preg_replace('/\D/', '', (string) $userIdRaw);

    $message = DB::table('chat')->where('id', $id)->first();
    if (!$message) {
        return response()->json([
            'success' => false,
            'message' => 'Pesan tidak ditemukan',
        ], 404);
    }

    // Otorisasi: Pastikan pengguna hanya dapat menghapus pesan miliknya sendiri
    if ($userId && (int)$message->pengirim_id !== $userId) {
        return response()->json([
            'success' => false,
            'message' => 'Anda tidak memiliki izin untuk menghapus pesan ini',
        ], 403);
    }

    DB::table('chat')->where('id', $id)->delete();

    return response()->json([
        'success' => true,
        'message' => 'Pesan berhasil dihapus',
        'data' => [
            'id' => $id,
        ],
    ]);
};

Route::delete('/chat/message/{id}', $deleteSingleMessageHandler);
Route::post('/chat/message/{id}/delete', $deleteSingleMessageHandler);

// Mengambil daftar percakapan untuk halaman Inbox berdasarkan tabel chat
Route::get('/chat/conversations/{userId}', function ($userId) {
    $userId = (int) preg_replace('/\D/', '', (string) $userId);
    if (!$userId) {
        return response()->json([
            'success' => true,
            'data' => [],
        ]);
    }

    $allMessages = DB::table('chat')
        ->where('pengirim_id', $userId)
        ->orWhere('penerima_id', $userId)
        ->orderBy('waktu', 'desc')
        ->get();

    $grouped = [];
    foreach ($allMessages as $msg) {
        $msg->dibaca = (bool) $msg->dibaca;
        $partnerId = ($msg->pengirim_id == $userId) ? (int) $msg->penerima_id : (int) $msg->pengirim_id;

        if (!isset($grouped[$partnerId])) {
            $grouped[$partnerId] = [
                'partner_id' => $partnerId,
                'last_message' => $msg,
                'unread_count' => 0,
            ];
        }

        // Hitung unread: pesan dari lawan bicara ke user yang belum dibaca
        if ($msg->pengirim_id == $partnerId && $msg->penerima_id == $userId && !$msg->dibaca) {
            $grouped[$partnerId]['unread_count']++;
        }
    }

    if (empty($grouped)) {
        return response()->json([
            'success' => true,
            'data' => [],
        ]);
    }

    $partnerIds = array_keys($grouped);
    $users = DB::table('users')
        ->whereIn('id', $partnerIds)
        ->select('id', 'nama', 'email', 'foto_profil')
        ->get()
        ->keyBy('id');

    $mahasiswa = DB::table('mahasiswa')
        ->whereIn('id', $partnerIds)
        ->select('id', 'nim', 'jurusan', 'angkatan')
        ->get()
        ->keyBy('id');

    $conversations = [];
    foreach ($grouped as $partnerId => $convData) {
        $u = $users->get($partnerId);
        $m = $mahasiswa->get($partnerId);
        $partnerName = $u ? $u->nama : ('Mahasiswa ' . $partnerId);

        $p1 = min($userId, $partnerId);
        $p2 = max($userId, $partnerId);
        $convId = "{$p1}-{$p2}";

        $last = $convData['last_message'];
        $sentAt = \Carbon\Carbon::parse($last->waktu, 'Asia/Jakarta')->toIso8601String();

        $conversations[] = [
            'id' => $convId,
            'participant_ids' => [(string) $p1, (string) $p2],
            'partner' => [
                'id' => (string) $partnerId,
                'name' => $partnerName,
                'email' => $u ? $u->email : null,
                'nim' => $m ? $m->nim : null,
                'jurusan' => $m ? $m->jurusan : null,
                'angkatan' => $m ? $m->angkatan : null,
                'foto_profil' => $u ? $u->foto_profil : null,
            ],
            'last_message' => [
                'id' => (string) $last->id,
                'conversation_id' => $convId,
                'sender_id' => (string) $last->pengirim_id,
                'receiver_id' => (string) $last->penerima_id,
                'body' => (string) $last->pesan,
                'sent_at' => $sentAt,
                'dibaca' => (bool) $last->dibaca,
                'local_status' => $last->dibaca ? 'read' : 'sent',
            ],
            'updated_at' => $sentAt,
            'is_group' => false,
            'group_name' => $partnerName,
            'group_avatar' => $u ? $u->foto_profil : null,
            'is_pinned' => false,
            'unread_count' => (int) $convData['unread_count'],
        ];
    }

    return response()->json([
        'success' => true,
        'data' => $conversations,
    ]);
});

// Mengambil riwayat chat dua mahasiswa
Route::get('/chat/{id1}/{id2}', function ($id1, $id2) {
    $id1 = (int) preg_replace('/\D/', '', (string) $id1);
    $id2 = (int) preg_replace('/\D/', '', (string) $id2);

    if (!$id1 || !$id2) {
        return response()->json([
            'success' => true,
            'data' => [],
        ]);
    }

    $messages = DB::table('chat')
        ->where(function ($query) use ($id1, $id2) {
            $query->where('pengirim_id', $id1)
                  ->where('penerima_id', $id2);
        })
        ->orWhere(function ($query) use ($id1, $id2) {
            $query->where('pengirim_id', $id2)
                  ->where('penerima_id', $id1);
        })
        ->orderBy('waktu', 'asc')
        ->get();

    $messages->transform(function ($item) {
        $item->dibaca = (bool) $item->dibaca;
        $item->waktu = \Carbon\Carbon::parse($item->waktu, 'Asia/Jakarta')->toIso8601String();
        return $item;
    });

    return response()->json([
        'success' => true,
        'data' => $messages,
    ]);
});

// Endpoint login untuk Flutter
Route::post('/login', function (Request $request) {
    $request->validate([
        'email' => 'required|email',
        'password' => 'required',
    ]);

    $user = User::where('email', $request->email)->first();

    if (!$user || !Hash::check($request->password, $user->password)) {
        return response()->json([
            'success' => false,
            'message' => 'Email atau password salah',
        ], 401);
    }

    $mhs = DB::table('mahasiswa')->where('id', $user->id)->first();
    $profil = DB::table('profil')->where('user_id', $user->id)->first();

    $loginHost = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($loginHost === 'http://localhost' || $loginHost === 'http://127.0.0.1') && config('app.env') === 'local') {
        $loginHost = 'http://127.0.0.1:8000';
    }
    $loginAvatar = null;
    if (!empty($user->foto_profil)) {
        if (str_starts_with($user->foto_profil, 'http://') || str_starts_with($user->foto_profil, 'https://')) {
            $loginAvatar = (str_contains($user->foto_profil, '/uploads/') && !str_contains($user->foto_profil, '/api/uploads/'))
                ? str_replace('/uploads/', '/api/uploads/', $user->foto_profil)
                : $user->foto_profil;
        } else {
            $cleanPath = ltrim($user->foto_profil, '/');
            $loginAvatar = str_starts_with($cleanPath, 'uploads/')
                ? rtrim($loginHost, '/') . '/api/' . $cleanPath
                : rtrim($loginHost, '/') . '/api/uploads/' . $cleanPath;
        }
    }

    return response()->json([
        'success' => true,
        'data' => [
            'id' => $user->id,
            'nama' => $user->nama,
            'email' => $user->email,
            'status' => $user->status,
            'foto_profil' => $loginAvatar ?: $user->foto_profil,
            'avatar_url' => $loginAvatar,
            'nim' => $mhs ? $mhs->nim : null,
            'jurusan' => $mhs ? $mhs->jurusan : null,
            'angkatan' => $mhs ? $mhs->angkatan : null,
            'bio' => $profil ? $profil->bio : null,
            'keahlian' => $profil ? $profil->keahlian : null,
            'student_profile_id' => (string) $user->id,
        ],
    ]);
});

// Helper function untuk membaca metadata profil secara adaptif
if (!function_exists('getAdaptiveProfileData')) {
    function getAdaptiveProfileData($user, $mhs, $profil) {
        $extra = [];
        if ($profil && !empty($profil->pengalaman)) {
            $decoded = json_decode($profil->pengalaman, true);
            if (is_array($decoded)) {
                $extra = $decoded;
            }
        }

        $ketersediaan = 'tersedia';
        if ($profil && isset($profil->ketersediaan) && !empty($profil->ketersediaan)) {
            $ketersediaan = strtolower($profil->ketersediaan);
        } elseif (isset($extra['ketersediaan']) && !empty($extra['ketersediaan'])) {
            $ketersediaan = strtolower($extra['ketersediaan']);
        }
        if (!in_array($ketersediaan, ['tersedia', 'terbatas', 'sibuk'])) {
            $ketersediaan = 'tersedia';
        }

        $ipk = 3.50;
        if ($profil && isset($profil->ipk) && $profil->ipk !== null) {
            $ipk = (float) $profil->ipk;
        } elseif (isset($extra['ipk']) && $extra['ipk'] !== null) {
            $ipk = (float) $extra['ipk'];
        }

        $minat = '';
        if ($profil && isset($profil->minat) && $profil->minat !== null) {
            $minat = (string) $profil->minat;
        } elseif (isset($extra['minat']) && $extra['minat'] !== null) {
            $minat = (string) $extra['minat'];
        }

        $tautan = '';
        if ($profil && isset($profil->tautan) && $profil->tautan !== null) {
            $tautan = (string) $profil->tautan;
        } elseif (isset($extra['tautan']) && $extra['tautan'] !== null) {
            $tautan = (string) $extra['tautan'];
        }

        $fotoProfil = $user ? $user->foto_profil : null;
        if (!empty($fotoProfil) && str_starts_with($fotoProfil, 'blob:')) {
            $fotoProfil = null;
        }

        $host = request()?->getSchemeAndHttpHost() ?: url('/');
        if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
            $host = 'http://127.0.0.1:8000';
        }
        $avatarUrl = null;
        if (!empty($fotoProfil)) {
            if (str_starts_with($fotoProfil, 'http://') || str_starts_with($fotoProfil, 'https://')) {
                if (str_contains($fotoProfil, '/uploads/') && !str_contains($fotoProfil, '/api/uploads/')) {
                    $avatarUrl = str_replace('/uploads/', '/api/uploads/', $fotoProfil);
                } else {
                    $avatarUrl = $fotoProfil;
                }
            } else {
                $cleanFoto = ltrim($fotoProfil, '/');
                if (str_starts_with($cleanFoto, 'uploads/')) {
                    $avatarUrl = rtrim($host, '/') . '/api/' . $cleanFoto;
                } else {
                    $avatarUrl = rtrim($host, '/') . '/api/uploads/' . $cleanFoto;
                }
            }
        }

        $skills = [];
        $keahlianStr = $profil ? ($profil->keahlian ?? '') : '';
        if (!empty($keahlianStr)) {
            $skills = array_values(array_filter(array_map('trim', explode(',', $keahlianStr))));
        }

        $interests = [];
        if (!empty($minat)) {
            $interests = array_values(array_filter(array_map('trim', explode(',', $minat))));
        }

        $portfolioItems = [];
        if ($profil && !empty($profil->portofolio)) {
            $portoDecoded = json_decode($profil->portofolio, true);
            if (is_array($portoDecoded)) {
                $portfolioItems = array_map(function ($it) use ($host) {
                    if (!empty($it['link']) && !str_starts_with($it['link'], 'http')) {
                        $it['link'] = rtrim($host, '/') . '/' . ltrim($it['link'], '/');
                    }
                    if (!empty($it['file_url']) && !str_starts_with($it['file_url'], 'http')) {
                        $it['file_url'] = rtrim($host, '/') . '/' . ltrim($it['file_url'], '/');
                    }
                    $status = $it['verification_status'] ?? $it['status'] ?? 'menunggu';
                    $it['verification_status'] = $status;
                    $it['status'] = $status;
                    $it['reviewer_notes'] = $it['reviewer_notes'] ?? null;
                    $it['verified_at'] = $it['verified_at'] ?? null;
                    $it['verified_by'] = $it['verified_by'] ?? null;
                    return $it;
                }, $portoDecoded);
            } else {
                $rawLink = str_starts_with($profil->portofolio, 'http')
                    ? $profil->portofolio
                    : rtrim($host, '/') . '/' . ltrim($profil->portofolio, '/');
                $portfolioItems = [
                    [
                        'id' => 'porto-1',
                        'title' => 'Portofolio Utama',
                        'link' => $rawLink,
                        'file_url' => $rawLink,
                        'description' => $extra['deskripsi_portofolio'] ?? 'Berkas portofolio mahasiswa',
                        'verification_status' => 'menunggu',
                        'status' => 'menunggu',
                        'reviewer_notes' => null,
                        'verified_at' => null,
                        'verified_by' => null,
                    ]
                ];
            }
        }

        $links = [];
        if (!empty($tautan)) {
            $links = array_values(array_filter(array_map('trim', explode(',', $tautan))));
        }

        $savedProjects = $extra['saved_projects'] ?? $extra['bookmarks'] ?? [];
        if (!is_array($savedProjects)) {
            $savedProjects = [];
        }

        $userId = (int) ($user ? $user->id : 0);
        $statusTeam = 'Belum Ada Tim';
        $activeProjectId = null;
        $activeProjectName = null;

        if ($userId > 0) {
            $owned = DB::table('proyek')
                ->where('pembuat_id', $userId)
                ->whereIn('status', ['open', 'aktif', 'berjalan'])
                ->first();
            if ($owned) {
                $statusTeam = 'Ketua Tim';
                $activeProjectId = (string) $owned->id;
                $activeProjectName = $owned->nama_proyek ?? 'Proyek #' . $owned->id;
            } else {
                $accepted = DB::table('pengajuan as p')
                    ->join('proyek as pr', 'p.proyek_id', '=', 'pr.id')
                    ->where('p.user_id', $userId)
                    ->where('p.status', 'diterima')
                    ->select('pr.id', 'pr.nama_proyek')
                    ->first();
                if ($accepted) {
                    $statusTeam = 'Anggota Tim';
                    $activeProjectId = (string) $accepted->id;
                    $activeProjectName = $accepted->nama_proyek ?? 'Proyek #' . $accepted->id;
                }
            }
        }

        return [
            'id' => (string) ($user ? $user->id : ''),
            'user_id' => (int) ($user ? $user->id : 0),
            'nim' => $mhs ? $mhs->nim : '-',
            'nama' => $user ? $user->nama : '',
            'full_name' => $user ? $user->nama : '',
            'email' => $user ? $user->email : '',
            'jurusan' => $mhs ? $mhs->jurusan : 'TRPL',
            'study_program' => $mhs ? $mhs->jurusan : 'TRPL',
            'angkatan' => (int) ($mhs && $mhs->angkatan ? $mhs->angkatan : 2024),
            'cohort_year' => (int) ($mhs && $mhs->angkatan ? $mhs->angkatan : 2024),
            'foto_profil' => $avatarUrl ?: $fotoProfil,
            'avatar_url' => $avatarUrl,
            'bio' => $profil ? ($profil->bio ?? '') : '',
            'keahlian' => $keahlianStr,
            'skills' => $skills,
            'minat' => $minat,
            'interests' => $interests,
            'ketersediaan' => $ketersediaan,
            'availability' => ucfirst($ketersediaan),
            'ipk' => $ipk,
            'gpa' => $ipk,
            'tautan' => $tautan,
            'links' => $links,
            'portfolio_links' => $links,
            'portfolio_items' => $portfolioItems,
            'status_team' => $statusTeam,
            'active_project_id' => $activeProjectId,
            'active_project_name' => $activeProjectName,
            'portofolio' => $profil ? ($profil->portofolio ?? '') : '',
            'pengalaman' => $profil ? ($profil->pengalaman ?? '') : '',
            'saved_projects' => array_values(array_map('strval', $savedProjects)),
            'bookmarks' => array_values(array_map('strval', $savedProjects)),
        ];
    }
}

// Endpoint untuk mengambil detail profil satu mahasiswa berdasarkan ID
Route::get('/mahasiswa/{id}', function ($id) {
    $user = DB::table('users')->where('id', $id)->first();
    if (!$user) {
        return response()->json([
            'success' => false,
            'message' => 'Mahasiswa tidak ditemukan',
        ], 404);
    }

    $mhs = DB::table('mahasiswa')->where('id', $id)->first();
    $profil = DB::table('profil')->where('user_id', $id)->first();

    $data = getAdaptiveProfileData($user, $mhs, $profil);

    return response()->json([
        'success' => true,
        'data' => $data,
    ]);
});

// Endpoint untuk mengambil data seluruh mahasiswa
Route::get('/mahasiswa', function () {
    $users = DB::table('users as u')
        ->leftJoin('mahasiswa as m', 'u.id', '=', 'm.id')
        ->leftJoin('profil as pr', 'u.id', '=', 'pr.user_id')
        ->select('u.id as user_id', 'u.nama', 'u.email', 'u.foto_profil', 'm.nim', 'm.jurusan', 'm.angkatan', 'pr.bio', 'pr.keahlian', 'pr.portofolio', 'pr.pengalaman')
        ->orderBy('u.id')
        ->get();

    $result = $users->map(function ($row) {
        $userObj = (object) [
            'id' => $row->user_id,
            'nama' => $row->nama,
            'email' => $row->email,
            'foto_profil' => $row->foto_profil,
        ];
        $mhsObj = (object) [
            'id' => $row->user_id,
            'nim' => $row->nim ?? '-',
            'jurusan' => $row->jurusan ?? 'Teknik Informatika',
            'angkatan' => $row->angkatan ?? 2024,
        ];
        $profilObj = (object) [
            'user_id' => $row->user_id,
            'bio' => $row->bio,
            'keahlian' => $row->keahlian,
            'portofolio' => $row->portofolio,
            'pengalaman' => $row->pengalaman,
        ];
        return getAdaptiveProfileData($userObj, $mhsObj, $profilObj);
    });

    return response()->json([
        'success' => true,
        'data' => $result,
    ]);
});

// Endpoint untuk memperbarui profil mahasiswa (Bio, Keahlian, Minat, Ketersediaan, IPK, Tautan)
Route::match(['post', 'put'], '/mahasiswa/{id}', function (Request $request, $id) {
    $user = DB::table('users')->where('id', $id)->first();
    if (!$user) {
        return response()->json(['success' => false, 'message' => 'Mahasiswa tidak ditemukan'], 404);
    }

    $validator = Validator::make($request->all(), [
        'bio' => 'nullable|string',
        'jurusan' => 'nullable|string|max:100',
        'study_program' => 'nullable|string|max:100',
        'keahlian' => 'nullable',
        'skills' => 'nullable',
        'minat' => 'nullable',
        'interests' => 'nullable',
        'ketersediaan' => 'nullable|string',
        'availability' => 'nullable|string',
        'ipk' => 'nullable|numeric|min:0.00|max:4.00',
        'gpa' => 'nullable|numeric|min:0.00|max:4.00',
        'tautan' => 'nullable',
        'links' => 'nullable',
        'portfolio_links' => 'nullable',
        'foto_profil' => 'nullable|string',
        'avatar_url' => 'nullable|string',
    ]);

    if ($validator->fails()) {
        return response()->json([
            'success' => false,
            'message' => 'Validasi gagal',
            'errors' => $validator->errors(),
        ], 422);
    }

    // 0. Program Studi / Jurusan
    $jurusan = $request->input('jurusan') ?? $request->input('study_program');
    if (!empty($jurusan)) {
        $jurusan = trim((string) $jurusan);
        $mhsExists = DB::table('mahasiswa')->where('id', $id)->first();
        if ($mhsExists) {
            DB::table('mahasiswa')->where('id', $id)->update(['jurusan' => $jurusan]);
        } else {
            DB::table('mahasiswa')->insert([
                'id' => $id,
                'jurusan' => $jurusan,
                'nim' => $user->email ? explode('@', $user->email)[0] : '220101001',
                'angkatan' => 2024,
            ]);
        }
    }

    // 1. Keahlian (Skills)
    $skills = $request->input('skills') ?? $request->input('keahlian');
    $skillsArray = is_array($skills) ? $skills : array_filter(array_map('trim', explode(',', (string) ($skills ?? ''))));
    $skillsStr = implode(', ', array_unique(array_filter(array_map('trim', $skillsArray))));

    // 2. Minat Topik (Hanya diperbarui jika ada pada request agar data lama tidak hilang)
    $interestsStr = null;
    if ($request->has('interests') || $request->has('minat')) {
        $interests = $request->input('interests') ?? $request->input('minat');
        $interestsArray = is_array($interests) ? $interests : array_filter(array_map('trim', explode(',', (string) ($interests ?? ''))));
        $interestsStr = implode(', ', array_unique(array_filter(array_map('trim', $interestsArray))));
    }

    // 3. Ketersediaan Waktu (tersedia, terbatas, sibuk)
    $avail = strtolower($request->input('ketersediaan') ?? $request->input('availability') ?? 'tersedia');
    if (!in_array($avail, ['tersedia', 'terbatas', 'sibuk'])) {
        $avail = 'tersedia';
    }

    // 4. IPK (0.00 - 4.00)
    $ipk = $request->input('ipk') ?? $request->input('gpa');
    $ipkVal = $ipk !== null ? round((float) $ipk, 2) : 3.50;
    if ($ipkVal < 0) $ipkVal = 0.00;
    if ($ipkVal > 4) $ipkVal = 4.00;

    // 5. Tautan Eksternal (GitHub, LinkedIn, Website, dll.)
    $links = $request->input('links') ?? $request->input('portfolio_links') ?? $request->input('tautan');
    $linksStr = is_array($links) ? implode(', ', array_filter(array_map('trim', $links))) : (string) ($links ?? '');

    // 6. Foto Profil (jika dikirim via string/URL)
    $avatar = $request->input('foto_profil') ?? $request->input('avatar_url');
    if (!empty($avatar) && !str_starts_with($avatar, 'blob:')) {
        if (str_contains($avatar, 'uploads/avatars/')) {
            $parts = explode('uploads/avatars/', $avatar);
            $avatar = 'uploads/avatars/' . end($parts);
        }
        DB::table('users')->where('id', $id)->update(['foto_profil' => $avatar]);
    }

    // 7. Simpan ke tabel profil
    $profil = DB::table('profil')->where('user_id', $id)->first();
    $extra = [];
    if ($profil && !empty($profil->pengalaman)) {
        $decoded = json_decode($profil->pengalaman, true);
        if (is_array($decoded)) {
            $extra = $decoded;
        }
    }
    $extra['ketersediaan'] = $avail;
    $extra['ipk'] = $ipkVal;
    if ($interestsStr !== null) {
        $extra['minat'] = $interestsStr;
    }
    $extra['tautan'] = $linksStr;

    if ($request->has('saved_projects')) {
        $savedP = (array) $request->input('saved_projects');
        $extra['saved_projects'] = $savedP;
        $extra['bookmarks'] = $savedP;
    } elseif ($request->has('bookmarks')) {
        $savedP = (array) $request->input('bookmarks');
        $extra['bookmarks'] = $savedP;
        $extra['saved_projects'] = $savedP;
    }

    $updateData = [
        'bio' => $request->input('bio') ?? ($profil ? $profil->bio : ''),
        'keahlian' => $skillsStr,
        'pengalaman' => json_encode($extra),
    ];

    if ($request->has('portfolio_items') && !empty($request->input('portfolio_items'))) {
        $pItems = $request->input('portfolio_items');
        $updateData['portofolio'] = is_array($pItems) ? json_encode($pItems) : (string) $pItems;
    }

    if (Schema::hasColumn('profil', 'ketersediaan')) $updateData['ketersediaan'] = $avail;
    if (Schema::hasColumn('profil', 'ipk')) $updateData['ipk'] = $ipkVal;
    if ($interestsStr !== null && Schema::hasColumn('profil', 'minat')) {
        $updateData['minat'] = $interestsStr;
    }
    if (Schema::hasColumn('profil', 'tautan')) $updateData['tautan'] = $linksStr;

    if ($profil) {
        DB::table('profil')->where('user_id', $id)->update($updateData);
    } else {
        $updateData['user_id'] = $id;
        DB::table('profil')->insert($updateData);
    }

    $updatedMhs = DB::table('mahasiswa')->where('id', $id)->first();
    $updatedUser = DB::table('users')->where('id', $id)->first();
    $updatedProfil = DB::table('profil')->where('user_id', $id)->first();

    return response()->json([
        'success' => true,
        'message' => 'Profil berhasil diperbarui',
        'data' => getAdaptiveProfileData($updatedUser, $updatedMhs, $updatedProfil),
    ]);
});

// Endpoint upload foto profil (Multipart)
Route::post('/mahasiswa/{id}/avatar', function (Request $request, $id) {
    $request->validate([
        'foto' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'avatar' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'file' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
    ]);

    $file = $request->file('foto') ?? $request->file('avatar') ?? $request->file('file');
    if (!$file) {
        return response()->json(['success' => false, 'message' => 'Berkas gambar tidak ditemukan'], 400);
    }

    $user = DB::table('users')->where('id', $id)->first();
    if (!$user) {
        return response()->json(['success' => false, 'message' => 'Mahasiswa tidak ditemukan'], 404);
    }

    $destination = public_path('uploads/avatars');
    File::ensureDirectoryExists($destination, 0755, true);

    $ext = strtolower($file->getClientOriginalExtension() ?: 'jpg');
    $filename = 'avatar_' . $id . '_' . time() . '_' . Str::random(6) . '.' . $ext;
    $targetFullPath = $destination . DIRECTORY_SEPARATOR . $filename;
    $sourcePath = $file->getRealPath();

    if ($sourcePath && file_exists($sourcePath)) {
        if (!@copy($sourcePath, $targetFullPath)) {
            $streamIn = fopen($sourcePath, 'rb');
            $streamOut = fopen($targetFullPath, 'wb');
            if ($streamIn && $streamOut) {
                stream_copy_to_stream($streamIn, $streamOut);
                fclose($streamIn);
                fclose($streamOut);
            } else {
                $file->move($destination, $filename);
            }
        }
    } else {
        $file->move($destination, $filename);
    }

    @chmod($targetFullPath, 0644);

    $relativePath = 'uploads/avatars/' . $filename;
    $oldAvatar = $user->foto_profil;

    DB::table('users')->where('id', $id)->update(['foto_profil' => $relativePath]);

    // Hapus avatar lama jika file lokal
    if (!empty($oldAvatar) && !str_starts_with($oldAvatar, 'http') && str_contains($oldAvatar, 'uploads/avatars/')) {
        $oldFile = public_path($oldAvatar);
        if (file_exists($oldFile) && $oldFile !== $targetFullPath) {
            @unlink($oldFile);
        }
    }

    $host = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
        $host = 'http://127.0.0.1:8000';
    }
    $fullAvatarUrl = rtrim($host, '/') . '/api/' . ltrim($relativePath, '/');

    return response()->json([
        'success' => true,
        'message' => 'Foto profil berhasil diunggah',
        'data' => [
            'foto_profil' => $fullAvatarUrl,
            'avatar_url' => $fullAvatarUrl,
            'relative_path' => $relativePath,
        ],
        'avatar_url' => $fullAvatarUrl,
    ]);
});

// Endpoint upload portofolio (Multipart / Tautan)
Route::post('/mahasiswa/{id}/portofolio', function (Request $request, $id) {
    $request->validate([
        'file' => 'nullable|file|mimes:pdf,docx,doc,zip,jpg,png,jpeg|max:10240',
        'dokumen' => 'nullable|file|mimes:pdf,docx,doc,zip,jpg,png,jpeg|max:10240',
        'portofolio' => 'nullable|file|mimes:pdf,docx,doc,zip,jpg,png,jpeg|max:10240',
        'title' => 'nullable|string|max:255',
        'description' => 'nullable|string',
        'link' => 'nullable|url',
    ]);

    $file = $request->file('file') ?? $request->file('dokumen') ?? $request->file('portofolio');
    $title = $request->input('title') ?: ($file ? $file->getClientOriginalName() : 'Portofolio Tautan');
    $desc = $request->input('description') ?: 'Berkas portofolio mahasiswa';
    $link = $request->input('link') ?: '';
    $type = $file ? 'file' : 'link';
    $safeName = null;

    if ($file) {
        $safeName = preg_replace('/[^a-zA-Z0-9._-]/', '', $file->getClientOriginalName());
        if (empty($safeName)) {
            $safeName = 'dokumen.' . ($file->getClientOriginalExtension() ?: 'pdf');
        }
        $filename = 'porto_' . $id . '_' . time() . '_' . Str::random(6) . '_' . $safeName;
        $destination = public_path('uploads/portfolios');
        File::ensureDirectoryExists($destination, 0755, true);

        $targetFullPath = $destination . DIRECTORY_SEPARATOR . $filename;
        $sourcePath = $file->getRealPath();

        if ($sourcePath && file_exists($sourcePath)) {
            if (!@copy($sourcePath, $targetFullPath)) {
                $streamIn = fopen($sourcePath, 'rb');
                $streamOut = fopen($targetFullPath, 'wb');
                if ($streamIn && $streamOut) {
                    stream_copy_to_stream($streamIn, $streamOut);
                    fclose($streamIn);
                    fclose($streamOut);
                } else {
                    $file->move($destination, $filename);
                }
            }
        } else {
            $file->move($destination, $filename);
        }

        @chmod($targetFullPath, 0644);

        $relativePath = 'uploads/portfolios/' . $filename;
        $link = url($relativePath);
    }

    $profil = DB::table('profil')->where('user_id', $id)->first();
    $currentItems = [];
    if ($profil && !empty($profil->portofolio)) {
        $decoded = json_decode($profil->portofolio, true);
        if (is_array($decoded)) {
            $currentItems = $decoded;
        }
    }

    $newItem = [
        'id' => 'porto-' . uniqid(),
        'title' => $title,
        'link' => $link,
        'file_name' => $safeName,
        'file_url' => $link,
        'type' => $type,
        'description' => $desc,
        'uploaded_at' => now()->toIso8601String(),
        'verification_status' => 'menunggu',
        'status' => 'menunggu',
        'reviewer_notes' => null,
        'verified_at' => null,
        'verified_by' => null,
    ];
    $currentItems[] = $newItem;

    if ($profil) {
        DB::table('profil')->where('user_id', $id)->update([
            'portofolio' => json_encode($currentItems),
        ]);
    } else {
        DB::table('profil')->insert([
            'user_id' => $id,
            'portofolio' => json_encode($currentItems),
        ]);
    }

    try {
        NotificationService::notifyAdminPortfolioSubmitted((int) $id, (string) $user->nama, (string) $title);
    } catch (\Throwable $e) {
        \Illuminate\Support\Facades\Log::warning('Gagal notifikasi admin portfolio endpoint: ' . $e->getMessage());
    }

    return response()->json([
        'success' => true,
        'message' => 'Portofolio berhasil ditambahkan',
        'data' => $newItem,
        'items' => $currentItems,
    ]);
});

// Endpoint hapus item portofolio
Route::delete('/mahasiswa/{id}/portofolio/{itemId}', function ($id, $itemId) {
    $profil = DB::table('profil')->where('user_id', $id)->first();
    if (!$profil || empty($profil->portofolio)) {
        return response()->json(['success' => false, 'message' => 'Portofolio tidak ditemukan'], 404);
    }

    $items = json_decode($profil->portofolio, true);
    if (!is_array($items)) {
        return response()->json(['success' => false, 'message' => 'Format portofolio tidak valid'], 400);
    }

    $filtered = [];
    foreach ($items as $item) {
        if (($item['id'] ?? '') === $itemId) {
            if (!empty($item['link']) && str_contains($item['link'], 'uploads/portfolios/')) {
                $parts = explode('uploads/portfolios/', $item['link']);
                $filePath = public_path('uploads/portfolios/' . end($parts));
                if (file_exists($filePath)) {
                    @unlink($filePath);
                }
            }
        } else {
            $filtered[] = $item;
        }
    }

    DB::table('profil')->where('user_id', $id)->update([
        'portofolio' => json_encode(array_values($filtered)),
    ]);

    return response()->json([
        'success' => true,
        'message' => 'Portofolio berhasil dihapus',
        'items' => array_values($filtered),
    ]);
});

// Endpoint Admin: Verifikasi / Revisi Portofolio Mahasiswa
Route::post('/admin/portofolio/verify', function (Request $request) {
    $validator = Validator::make($request->all(), [
        'student_id' => 'required',
        'portfolio_id' => 'required|string',
        'status' => 'required|string|in:terverifikasi,revisi,menunggu,verified,revision,pending',
        'reviewer_notes' => 'nullable|string',
        'notes' => 'nullable|string',
    ]);

    if ($validator->fails()) {
        return response()->json([
            'success' => false,
            'message' => $validator->errors()->first(),
        ], 422);
    }

    $studentId = (int) $request->input('student_id');
    $portfolioId = (string) $request->input('portfolio_id');
    $inputStatus = strtolower($request->input('status'));

    $status = match ($inputStatus) {
        'terverifikasi', 'verified' => 'terverifikasi',
        'revisi', 'revision' => 'revisi',
        default => 'menunggu',
    };

    $notes = $request->input('reviewer_notes') ?? $request->input('notes') ?? '';
    if ($status === 'revisi' && empty(trim($notes))) {
        return response()->json([
            'success' => false,
            'message' => 'Catatan revisi wajib diisi oleh Admin ketika meminta revisi.',
        ], 422);
    }

    $profil = DB::table('profil')->where('user_id', $studentId)->first();
    if (!$profil || empty($profil->portofolio)) {
        return response()->json([
            'success' => false,
            'message' => 'Data portofolio mahasiswa tidak ditemukan.',
        ], 404);
    }

    $items = json_decode($profil->portofolio, true);
    if (!is_array($items)) {
        return response()->json([
            'success' => false,
            'message' => 'Format data portofolio tidak valid.',
        ], 500);
    }

    $found = false;
    $updatedItem = null;
    $adminName = auth()->user()?->nama ?? auth()->user()?->name ?? 'Administrator PJBL';

    foreach ($items as &$item) {
        if (($item['id'] ?? '') === $portfolioId) {
            $item['verification_status'] = $status;
            $item['status'] = $status;
            $item['reviewer_notes'] = $status === 'revisi' ? $notes : ($status === 'terverifikasi' ? ($notes ?: 'Portofolio telah disetujui (ACC) dan divalidasi resmi.') : null);
            $item['verified_at'] = now()->toIso8601String();
            $item['verified_by'] = $adminName;
            $found = true;
            $updatedItem = $item;
            break;
        }
    }

    if (!$found) {
        return response()->json([
            'success' => false,
            'message' => 'Portofolio dengan ID tersebut tidak ditemukan.',
        ], 404);
    }

    DB::table('profil')->where('user_id', $studentId)->update([
        'portofolio' => json_encode($items),
    ]);
    \Illuminate\Support\Facades\Cache::increment('saw_global_ver');

    return response()->json([
        'success' => true,
        'message' => $status === 'terverifikasi'
            ? 'Portofolio berhasil disetujui (Terverifikasi)!'
            : 'Permintaan revisi portofolio berhasil disimpan!',
        'data' => [
            'student_id' => $studentId,
            'item' => $updatedItem,
            'items' => $items,
        ],
    ]);
});

// Endpoint toggle simpan proyek (Bookmark)
Route::post('/proyek/{id}/bookmark', function (Request $request, $id) {
    $userId = $request->input('user_id') ?: auth()->id();
    if (!$userId) {
        return response()->json(['success' => false, 'message' => 'Identitas mahasiswa diperlukan'], 401);
    }

    if (Schema::hasTable('student_bookmarks')) {
        $existing = DB::table('student_bookmarks')
            ->where('user_id', $userId)
            ->where('proyek_id', $id)
            ->first();

        if ($existing) {
            DB::table('student_bookmarks')->where('id', $existing->id)->delete();
            return response()->json([
                'success' => true,
                'bookmarked' => false,
                'message' => 'Proyek dihapus dari tersimpan',
            ]);
        } else {
            DB::table('student_bookmarks')->insert([
                'user_id' => $userId,
                'proyek_id' => $id,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            return response()->json([
                'success' => true,
                'bookmarked' => true,
                'message' => 'Proyek berhasil disimpan',
            ]);
        }
    } else {
        // Fallback adaptif ke profil.pengalaman jika tabel student_bookmarks belum dibuat
        $profil = DB::table('profil')->where('user_id', $userId)->first();
        $extra = [];
        if ($profil && !empty($profil->pengalaman)) {
            $decoded = json_decode($profil->pengalaman, true);
            if (is_array($decoded)) {
                $extra = $decoded;
            }
        }
        $bookmarks = isset($extra['bookmarks']) && is_array($extra['bookmarks']) ? $extra['bookmarks'] : [];
        $projIdStr = (string) $id;

        if (in_array($projIdStr, $bookmarks)) {
            $bookmarks = array_values(array_filter($bookmarks, fn($b) => (string)$b !== $projIdStr));
            $isBookmarked = false;
            $msg = 'Proyek dihapus dari tersimpan';
        } else {
            $bookmarks[] = $projIdStr;
            $bookmarks = array_values(array_unique($bookmarks));
            $isBookmarked = true;
            $msg = 'Proyek berhasil disimpan';
        }

        $extra['bookmarks'] = $bookmarks;
        if ($profil) {
            DB::table('profil')->where('user_id', $userId)->update(['pengalaman' => json_encode($extra)]);
        } else {
            DB::table('profil')->insert(['user_id' => $userId, 'pengalaman' => json_encode($extra)]);
        }

        return response()->json([
            'success' => true,
            'bookmarked' => $isBookmarked,
            'message' => $msg,
        ]);
    }
});

// Endpoint untuk mengambil ID proyek yang disimpan mahasiswa
Route::get('/mahasiswa/{id}/bookmarks', function ($id) {
    if (Schema::hasTable('student_bookmarks')) {
        $ids = DB::table('student_bookmarks')
            ->where('user_id', $id)
            ->pluck('proyek_id')
            ->map(fn($v) => (string) $v)
            ->all();

        return response()->json([
            'success' => true,
            'ids' => $ids,
        ]);
    }

    $profil = DB::table('profil')->where('user_id', $id)->first();
    $ids = [];
    if ($profil && !empty($profil->pengalaman)) {
        $decoded = json_decode($profil->pengalaman, true);
        if (is_array($decoded) && isset($decoded['bookmarks']) && is_array($decoded['bookmarks'])) {
            $ids = array_map('strval', $decoded['bookmarks']);
        }
    }

    return response()->json([
        'success' => true,
        'ids' => $ids,
    ]);
});

// Endpoint untuk mengambil data proyek beserta profil lengkap pembuatnya, kapasitas, dan anggota
Route::get('/proyek', function () {
    $hasMemberSlots = Schema::hasColumn('proyek', 'member_slots');
    $query = DB::table('proyek as p')
        ->leftJoin('users as u', 'p.pembuat_id', '=', 'u.id')
        ->leftJoin('mahasiswa as m', 'p.pembuat_id', '=', 'm.id')
        ->leftJoin('profil as pr', 'p.pembuat_id', '=', 'pr.user_id')
        ->leftJoin('kategori as k', 'p.kategori_id', '=', 'k.id');

    $selectCols = [
        'p.id',
        'p.pembuat_id',
        'p.kategori_id',
        'p.nama_proyek',
        'p.deskripsi',
        'p.status',
        'p.tanggal_buat',
        'u.nama as nama_pembuat',
        'u.email as email_pembuat',
        'u.foto_profil as foto_pembuat',
        'm.nim as nim_pembuat',
        'm.jurusan as jurusan_pembuat',
        'm.angkatan as angkatan_pembuat',
        'pr.bio as bio_pembuat',
        'pr.keahlian as keahlian_pembuat',
        'k.nama_kategori'
    ];
    if ($hasMemberSlots) {
        $selectCols[] = 'p.member_slots';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'jurusan')) {
        $selectCols[] = 'p.jurusan as prodi_proyek';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'preset_rekomendasi')) {
        $selectCols[] = 'p.preset_rekomendasi';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'poster_url')) {
        $selectCols[] = 'p.poster_url';
    }

    $projects = $query->select($selectCols)
        ->orderByDesc('p.tanggal_buat')
        ->get();

    if ($projects->isEmpty()) {
        return response()->json([
            'success' => true,
            'data' => [],
        ]);
    }

    $projectIds = $projects->pluck('id')->all();

    // 1. Ambil kriteria anggota untuk semua proyek
    $criteriaByProject = DB::table('kriteria_anggota')
        ->whereIn('proyek_id', $projectIds)
        ->get()
        ->groupBy('proyek_id');

    // 2. Ambil pengajuan berstatus 'diterima' (hanya anggota yang benar-benar diterima)
    $acceptedByProject = DB::table('pengajuan as p')
        ->leftJoin('users as u', 'p.user_id', '=', 'u.id')
        ->whereIn('p.proyek_id', $projectIds)
        ->where('p.status', 'diterima')
        ->select(
            'p.id as application_id',
            'p.proyek_id',
            'p.user_id as student_id',
            'p.jenis_pengajuan as role',
            'p.tanggal as joined_at',
            'u.nama as student_name',
            'u.foto_profil as avatar_url'
        )
        ->get()
        ->groupBy('proyek_id');

    $formatted = $projects->map(function ($p) use ($criteriaByProject, $acceptedByProject) {
        $criteria = $criteriaByProject->get($p->id, collect());
        $accepted = $acceptedByProject->get($p->id, collect());

        $memberSlots = 0;
        if (isset($p->member_slots) && $p->member_slots !== null) {
            $memberSlots = (int) $p->member_slots;
        } else {
            $memberSlots = (int) $criteria->sum(fn ($c) => (int) ($c->jumlah_anggota ?: 1));
            if ($memberSlots <= 0) {
                $memberSlots = 4;
            }
        }

        $filledSlots = $accepted->count();
        $remainingSlots = max(0, $memberSlots - $filledSlots);
        $isFull = $filledSlots >= $memberSlots;

        $requiredSkills = $criteria->pluck('keahlian')->filter()->values()->all();
        if (empty($requiredSkills) && !empty($p->keahlian_pembuat)) {
            $requiredSkills = array_values(array_filter(array_map('trim', explode(',', $p->keahlian_pembuat))));
        }

        $skillSlots = [];
        foreach ($criteria as $c) {
            if (!empty($c->keahlian)) {
                $skillSlots[$c->keahlian] = (int) ($c->jumlah_anggota ?: 1);
            }
        }

        $members = $accepted->map(function ($m) {
            return [
                'student_id' => (string) $m->student_id,
                'role' => ($m->role && $m->role !== 'lamaran' && $m->role !== 'undangan') ? $m->role : 'Anggota Tim',
                'student_name' => $m->student_name,
                'avatar_url' => $m->avatar_url,
                'joined_at' => $m->joined_at ? Carbon\Carbon::parse($m->joined_at)->toIso8601String() : now()->toIso8601String(),
            ];
        })->values()->all();

        $host = request()?->getSchemeAndHttpHost() ?: url('/');
        if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
            $host = 'http://127.0.0.1:8000';
        }
        $rawPoster = $p->poster_url ?? null;
        $resolvedPoster = null;
        if (!empty($rawPoster)) {
            if (str_starts_with($rawPoster, 'http://') || str_starts_with($rawPoster, 'https://')) {
                if (str_contains($rawPoster, '/uploads/') && !str_contains($rawPoster, '/api/uploads/')) {
                    $resolvedPoster = str_replace('/uploads/', '/api/uploads/', $rawPoster);
                } else {
                    $resolvedPoster = $rawPoster;
                }
            } else {
                $cleanPoster = ltrim($rawPoster, '/');
                if (str_starts_with($cleanPoster, 'uploads/')) {
                    $resolvedPoster = rtrim($host, '/') . '/api/' . $cleanPoster;
                } else {
                    $resolvedPoster = rtrim($host, '/') . '/api/uploads/' . $cleanPoster;
                }
            }
        }

        $data = (array) $p;
        $prodiVal = $p->prodi_proyek ?? $p->jurusan_pembuat ?? 'TRPL';
        $targetProgs = array_values(array_unique(array_filter(array_map('trim', explode(',', (string) $prodiVal)))));
        $data['jurusan'] = $prodiVal;
        $data['prodi'] = $prodiVal;
        $data['program_studi'] = $prodiVal;
        $data['target_programs'] = !empty($targetProgs) ? $targetProgs : [$prodiVal];
        $data['poster_url'] = $resolvedPoster;
        $data['preset'] = $p->preset_rekomendasi ?? 'Standar Berimbang';
        $data['preset_rekomendasi'] = $p->preset_rekomendasi ?? 'Standar Berimbang';
        $data['member_slots'] = $memberSlots;
        $data['filled_slots'] = $filledSlots;
        $data['remaining_slots'] = $remainingSlots;
        $data['is_full'] = $isFull;
        $data['required_skills'] = $requiredSkills;
        $data['skill_slots'] = !empty($skillSlots) ? $skillSlots : null;
        $data['members'] = $members;

        return $data;
    });

    return response()->json([
        'success' => true,
        'data' => $formatted,
    ]);
});

Route::get('/proyek/{id}', function ($id) {
    $hasMemberSlots = Schema::hasColumn('proyek', 'member_slots');
    $selectCols = [
        'p.id',
        'p.pembuat_id',
        'p.kategori_id',
        'p.nama_proyek',
        'p.deskripsi',
        'p.status',
        'p.tanggal_buat',
        'u.nama as nama_pembuat',
        'u.email as email_pembuat',
        'u.foto_profil as foto_pembuat',
        'm.nim as nim_pembuat',
        'm.jurusan as jurusan_pembuat',
        'm.angkatan as angkatan_pembuat',
        'pr.bio as bio_pembuat',
        'pr.keahlian as keahlian_pembuat',
        'k.nama_kategori'
    ];
    if ($hasMemberSlots) {
        $selectCols[] = 'p.member_slots';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'jurusan')) {
        $selectCols[] = 'p.jurusan as prodi_proyek';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'preset_rekomendasi')) {
        $selectCols[] = 'p.preset_rekomendasi';
    }
    if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'poster_url')) {
        $selectCols[] = 'p.poster_url';
    }

    $p = DB::table('proyek as p')
        ->leftJoin('users as u', 'p.pembuat_id', '=', 'u.id')
        ->leftJoin('mahasiswa as m', 'p.pembuat_id', '=', 'm.id')
        ->leftJoin('profil as pr', 'p.pembuat_id', '=', 'pr.user_id')
        ->leftJoin('kategori as k', 'p.kategori_id', '=', 'k.id')
        ->where('p.id', $id)
        ->select($selectCols)
        ->first();

    if (!$p) {
        return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
    }

    $criteria = DB::table('kriteria_anggota')->where('proyek_id', $id)->get();
    $accepted = DB::table('pengajuan as p')
        ->leftJoin('users as u', 'p.user_id', '=', 'u.id')
        ->where('p.proyek_id', $id)
        ->where('p.status', 'diterima')
        ->select(
            'p.id as application_id',
            'p.proyek_id',
            'p.user_id as student_id',
            'p.jenis_pengajuan as role',
            'p.tanggal as joined_at',
            'u.nama as student_name',
            'u.foto_profil as avatar_url'
        )
        ->get();

    $memberSlots = 0;
    if (isset($p->member_slots) && $p->member_slots !== null) {
        $memberSlots = (int) $p->member_slots;
    } else {
        $memberSlots = (int) $criteria->sum(fn ($c) => (int) ($c->jumlah_anggota ?: 1));
        if ($memberSlots <= 0) {
            $memberSlots = 4;
        }
    }

    $filledSlots = $accepted->count();
    $remainingSlots = max(0, $memberSlots - $filledSlots);
    $isFull = $filledSlots >= $memberSlots;

    $requiredSkills = $criteria->pluck('keahlian')->filter()->values()->all();
    if (empty($requiredSkills) && !empty($p->keahlian_pembuat)) {
        $requiredSkills = array_values(array_filter(array_map('trim', explode(',', $p->keahlian_pembuat))));
    }

    $skillSlots = [];
    foreach ($criteria as $c) {
        if (!empty($c->keahlian)) {
            $skillSlots[$c->keahlian] = (int) ($c->jumlah_anggota ?: 1);
        }
    }

    $members = $accepted->map(function ($m) {
        return [
            'student_id' => (string) $m->student_id,
            'role' => ($m->role && $m->role !== 'lamaran' && $m->role !== 'undangan') ? $m->role : 'Anggota Tim',
            'student_name' => $m->student_name,
            'avatar_url' => $m->avatar_url,
            'joined_at' => $m->joined_at ? Carbon\Carbon::parse($m->joined_at)->toIso8601String() : now()->toIso8601String(),
        ];
    })->values()->all();

    $host = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
        $host = 'http://127.0.0.1:8000';
    }
    $rawPoster = $p->poster_url ?? null;
    $resolvedPoster = null;
    if (!empty($rawPoster)) {
        if (str_starts_with($rawPoster, 'http://') || str_starts_with($rawPoster, 'https://')) {
            if (str_contains($rawPoster, '/uploads/') && !str_contains($rawPoster, '/api/uploads/')) {
                $resolvedPoster = str_replace('/uploads/', '/api/uploads/', $rawPoster);
            } else {
                $resolvedPoster = $rawPoster;
            }
        } else {
            $cleanPoster = ltrim($rawPoster, '/');
            if (str_starts_with($cleanPoster, 'uploads/')) {
                $resolvedPoster = rtrim($host, '/') . '/api/' . $cleanPoster;
            } else {
                $resolvedPoster = rtrim($host, '/') . '/api/uploads/' . $cleanPoster;
            }
        }
    }

    $data = (array) $p;
    $prodiVal = $p->prodi_proyek ?? $p->jurusan_pembuat ?? 'TRPL';
    $targetProgs = array_values(array_unique(array_filter(array_map('trim', explode(',', (string) $prodiVal)))));
    $data['jurusan'] = $prodiVal;
    $data['prodi'] = $prodiVal;
    $data['program_studi'] = $prodiVal;
    $data['target_programs'] = !empty($targetProgs) ? $targetProgs : [$prodiVal];
    $data['poster_url'] = $resolvedPoster;
    $data['preset'] = $p->preset_rekomendasi ?? 'Standar Berimbang';
    $data['preset_rekomendasi'] = $p->preset_rekomendasi ?? 'Standar Berimbang';
    $data['member_slots'] = $memberSlots;
    $data['filled_slots'] = $filledSlots;
    $data['remaining_slots'] = $remainingSlots;
    $data['is_full'] = $isFull;
    $data['required_skills'] = $requiredSkills;
    $data['skill_slots'] = !empty($skillSlots) ? $skillSlots : null;
    $data['members'] = $members;

    return response()->json([
        'success' => true,
        'data' => $data,
    ]);
});

Route::post('/proyek', [ProyekController::class, 'store']);

// Endpoint upload poster proyek umum (Sebelum atau sesudah proyek dibuat)
Route::post('/proyek/upload-poster', function (Request $request) {
    $request->validate([
        'poster' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'pamflet' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'file' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'gambar' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
    ]);

    $file = $request->file('poster') ?? $request->file('pamflet') ?? $request->file('file') ?? $request->file('gambar');
    if (!$file) {
        return response()->json(['success' => false, 'message' => 'Berkas poster tidak ditemukan'], 400);
    }

    $destination = public_path('uploads/project-posters');
    \Illuminate\Support\Facades\File::ensureDirectoryExists($destination, 0755, true);

    $ext = strtolower($file->getClientOriginalExtension() ?: 'jpg');
    $filename = 'poster_' . time() . '_' . \Illuminate\Support\Str::random(8) . '.' . $ext;
    $targetFullPath = $destination . DIRECTORY_SEPARATOR . $filename;
    $sourcePath = $file->getRealPath();

    if ($sourcePath && file_exists($sourcePath)) {
        if (!@copy($sourcePath, $targetFullPath)) {
            $streamIn = fopen($sourcePath, 'rb');
            $streamOut = fopen($targetFullPath, 'wb');
            if ($streamIn && $streamOut) {
                stream_copy_to_stream($streamIn, $streamOut);
                fclose($streamIn);
                fclose($streamOut);
            } else {
                $file->move($destination, $filename);
            }
        }
    } else {
        $file->move($destination, $filename);
    }

    @chmod($targetFullPath, 0644);

    $relativePath = 'uploads/project-posters/' . $filename;
    $host = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
        $host = 'http://127.0.0.1:8000';
    }
    $fullPosterUrl = rtrim($host, '/') . '/api/' . ltrim($relativePath, '/');

    return response()->json([
        'success' => true,
        'message' => 'Poster proyek berhasil diunggah',
        'data' => [
            'poster_url' => $fullPosterUrl,
            'relative_path' => $relativePath,
        ],
        'poster_url' => $fullPosterUrl,
    ]);
});

// Endpoint upload poster proyek (Multipart terpusat)
Route::post('/proyek/{id}/poster', function (Request $request, $id) {
    $request->validate([
        'poster' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'pamflet' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'file' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
        'gambar' => 'nullable|file|mimes:jpeg,png,jpg,webp|max:5120',
    ]);

    $file = $request->file('poster') ?? $request->file('pamflet') ?? $request->file('file') ?? $request->file('gambar');
    if (!$file) {
        return response()->json(['success' => false, 'message' => 'Berkas poster tidak ditemukan'], 400);
    }

    $project = DB::table('proyek')->where('id', $id)->first();
    if (!$project) {
        return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
    }

    $destination = public_path('uploads/project-posters');
    \Illuminate\Support\Facades\File::ensureDirectoryExists($destination, 0755, true);

    $ext = strtolower($file->getClientOriginalExtension() ?: 'jpg');
    $filename = 'poster_' . $id . '_' . time() . '_' . \Illuminate\Support\Str::random(6) . '.' . $ext;
    $targetFullPath = $destination . DIRECTORY_SEPARATOR . $filename;
    $sourcePath = $file->getRealPath();

    if ($sourcePath && file_exists($sourcePath)) {
        if (!@copy($sourcePath, $targetFullPath)) {
            $streamIn = fopen($sourcePath, 'rb');
            $streamOut = fopen($targetFullPath, 'wb');
            if ($streamIn && $streamOut) {
                stream_copy_to_stream($streamIn, $streamOut);
                fclose($streamIn);
                fclose($streamOut);
            } else {
                $file->move($destination, $filename);
            }
        }
    } else {
        $file->move($destination, $filename);
    }

    @chmod($targetFullPath, 0644);

    $relativePath = 'uploads/project-posters/' . $filename;
    $oldPoster = $project->poster_url ?? null;

    DB::table('proyek')->where('id', $id)->update(['poster_url' => $relativePath]);

    // Hapus poster lama dari storage jika berupa file lokal project-posters
    if (!empty($oldPoster) && !str_starts_with($oldPoster, 'http') && str_contains($oldPoster, 'uploads/project-posters/')) {
        $oldFile = public_path($oldPoster);
        if (file_exists($oldFile) && $oldFile !== $targetFullPath) {
            @unlink($oldFile);
        }
    }

    $host = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
        $host = 'http://127.0.0.1:8000';
    }
    $fullPosterUrl = rtrim($host, '/') . '/api/' . ltrim($relativePath, '/');

    return response()->json([
        'success' => true,
        'message' => 'Poster proyek berhasil diunggah',
        'data' => [
            'poster_url' => $fullPosterUrl,
            'relative_path' => $relativePath,
        ],
        'poster_url' => $fullPosterUrl,
    ]);
});

// Endpoint update proyek (termasuk ganti poster multipart)
Route::post('/proyek/{id}', function (Request $request, $id) {
    $project = DB::table('proyek')->where('id', $id)->first();
    if (!$project) {
        return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
    }

    $updateData = [];

    if ($request->has('nama_proyek')) {
        $updateData['nama_proyek'] = $request->input('nama_proyek');
    }
    if ($request->has('deskripsi')) {
        $updateData['deskripsi'] = $request->input('deskripsi');
    }
    if ($request->has('kategori_id')) {
        $updateData['kategori_id'] = $request->input('kategori_id');
    }
    if ($request->has('status')) {
        $updateData['status'] = $request->input('status');
    }

    $rawProdi = $request->input('target_programs') ?? $request->input('jurusan') ?? $request->input('prodi') ?? $request->input('program_studi');
    if ($rawProdi !== null) {
        if (is_array($rawProdi)) {
            $cleaned = array_values(array_unique(array_filter(array_map(fn($v) => strtoupper(trim((string) $v)), $rawProdi))));
            $updateData['jurusan'] = !empty($cleaned) ? implode(', ', $cleaned) : null;
        } elseif (is_string($rawProdi)) {
            $updateData['jurusan'] = strtoupper(trim($rawProdi));
        }
    }

    if ($request->has('preset_rekomendasi') || $request->has('preset')) {
        $preset = $request->input('preset_rekomendasi') ?? $request->input('preset');
        $updateData['preset_rekomendasi'] = match (strtolower(trim((string) $preset))) {
            'akademik', 'fokus akademik' => 'Fokus Akademik',
            'portofolio', 'fokus portofolio' => 'Fokus Portofolio',
            'keahlian', 'fokus keahlian' => 'Fokus Keahlian',
            default => 'Standar Berimbang',
        };
    }

    $posterFile = $request->file('poster') ?? $request->file('pamflet') ?? $request->file('file') ?? $request->file('gambar');
    if ($posterFile && $posterFile->isValid()) {
        $destination = public_path('uploads/project-posters');
        \Illuminate\Support\Facades\File::ensureDirectoryExists($destination, 0755, true);
        $ext = strtolower($posterFile->getClientOriginalExtension() ?: 'jpg');
        $filename = 'poster_' . $id . '_' . time() . '_' . \Illuminate\Support\Str::random(6) . '.' . $ext;
        $targetFullPath = $destination . DIRECTORY_SEPARATOR . $filename;
        $sourcePath = $posterFile->getRealPath();

        if ($sourcePath && file_exists($sourcePath)) {
            if (!@copy($sourcePath, $targetFullPath)) {
                $streamIn = fopen($sourcePath, 'rb');
                $streamOut = fopen($targetFullPath, 'wb');
                if ($streamIn && $streamOut) {
                    stream_copy_to_stream($streamIn, $streamOut);
                    fclose($streamIn);
                    fclose($streamOut);
                } else {
                    $posterFile->move($destination, $filename);
                }
            }
        } else {
            $posterFile->move($destination, $filename);
        }

        @chmod($targetFullPath, 0644);

        $oldPoster = $project->poster_url ?? null;
        $updateData['poster_url'] = 'uploads/project-posters/' . $filename;

        // Hapus poster lama dari storage
        if (!empty($oldPoster) && !str_starts_with($oldPoster, 'http') && str_contains($oldPoster, 'uploads/project-posters/')) {
            $oldFile = public_path($oldPoster);
            if (file_exists($oldFile) && $oldFile !== $targetFullPath) {
                @unlink($oldFile);
            }
        }
    } elseif ($request->filled('poster_url')) {
        $updateData['poster_url'] = $request->input('poster_url');
    }

    if (!empty($updateData)) {
        DB::table('proyek')->where('id', $id)->update($updateData);
    }

    // Refresh data
    $updatedProject = DB::table('proyek')->where('id', $id)->first();
    $host = request()?->getSchemeAndHttpHost() ?: url('/');
    if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
        $host = 'http://127.0.0.1:8000';
    }
    $rawPoster = $updatedProject->poster_url ?? null;
    $resolvedPoster = null;
    if (!empty($rawPoster)) {
        if (str_starts_with($rawPoster, 'http://') || str_starts_with($rawPoster, 'https://')) {
            if (str_contains($rawPoster, '/uploads/') && !str_contains($rawPoster, '/api/uploads/')) {
                $resolvedPoster = str_replace('/uploads/', '/api/uploads/', $rawPoster);
            } else {
                $resolvedPoster = $rawPoster;
            }
        } else {
            $cleanPoster = ltrim($rawPoster, '/');
            if (str_starts_with($cleanPoster, 'uploads/')) {
                $resolvedPoster = rtrim($host, '/') . '/api/' . $cleanPoster;
            } else {
                $resolvedPoster = rtrim($host, '/') . '/api/uploads/' . $cleanPoster;
            }
        }
    }

    return response()->json([
        'success' => true,
        'message' => 'Proyek berhasil diperbarui',
        'data' => [
            'id' => (string) $updatedProject->id,
            'nama_proyek' => $updatedProject->nama_proyek,
            'deskripsi' => $updatedProject->deskripsi,
            'status' => $updatedProject->status,
            'poster_url' => $resolvedPoster,
            'jurusan' => $updatedProject->jurusan,
        ],
    ]);
});

// =========================================================================
// PERMINTAAN BERGABUNG (JOIN REQUESTS)
// =========================================================================
Route::get('/join-requests/incoming/{userId}', [CollaborationController::class, 'getIncomingJoinRequests']);
Route::get('/join-requests/project/{projectId}', [CollaborationController::class, 'getJoinRequestsByProject']);
Route::get('/join-requests/outgoing/{userId}', [CollaborationController::class, 'getOutgoingJoinRequests']);
Route::post('/join-requests', [CollaborationController::class, 'createJoinRequest']);
Route::post('/join-requests/{id}/accept', [CollaborationController::class, 'acceptJoinRequest']);
Route::post('/join-requests/{id}/reject', [CollaborationController::class, 'rejectJoinRequest']);
Route::post('/join-requests/{id}/cancel', [CollaborationController::class, 'cancelJoinRequest']);
Route::delete('/join-requests/{id}', [CollaborationController::class, 'cancelJoinRequest']);

// =========================================================================
// UNDANGAN BERGABUNG (INVITATIONS)
// =========================================================================
Route::get('/invitations/incoming/{userId}', [CollaborationController::class, 'getIncomingInvitations']);
Route::get('/invitations/outgoing/{userId}', [CollaborationController::class, 'getOutgoingInvitations']);
Route::post('/invitations', [CollaborationController::class, 'createInvitation']);
Route::post('/invitations/{id}/accept', [CollaborationController::class, 'acceptInvitation']);
Route::post('/invitations/{id}/reject', [CollaborationController::class, 'rejectInvitation']);
Route::post('/invitations/{id}/cancel', [CollaborationController::class, 'cancelInvitation']);
Route::delete('/invitations/{id}', [CollaborationController::class, 'cancelInvitation']);

// =========================================================================
// SISTEM NOTIFIKASI TERPADU (LARAVEL WEB, FLUTTER MOBILE, ADMIN)
// =========================================================================
Route::get('/notifications', function (Request $request) {
    $userId = (int) preg_replace('/\D/', '', (string) ($request->query('user_id') ?: $request->user()?->id ?: $request->header('X-User-Id')));
    $isAdmin = filter_var($request->query('is_admin', false), FILTER_VALIDATE_BOOLEAN);

    $query = Notification::query();

    if ($isAdmin) {
        $query->forAdmin();
    } else {
        if (!$userId) {
            return response()->json([
                'success' => false,
                'message' => 'user_id wajib disertakan untuk notifikasi mahasiswa.',
            ], 422);
        }
        $query->forUser($userId);
    }

    $unreadCount = (clone $query)->unread()->count();

    $notifications = $query->orderByDesc('waktu')->limit(100)->get();

    $formatted = $notifications->map(function ($n) {
        return [
            'id' => (string) $n->id,
            'user_id' => (string) $n->user_id,
            'title' => (string) ($n->judul ?: 'Notifikasi'),
            'body' => (string) ($n->pesan ?: ''),
            'message' => (string) ($n->pesan ?: ''),
            'type' => (string) $n->type,
            'category' => (string) ($n->kategori ?: 'general'),
            'is_read' => (bool) $n->is_read,
            'status' => (string) $n->status,
            'created_at' => $n->waktu ? \Carbon\Carbon::parse($n->waktu)->toIso8601String() : now()->toIso8601String(),
            'time' => $n->time,
            'data' => $n->data ?? [],
            'is_admin' => (bool) $n->is_admin,
        ];
    });

    return response()->json([
        'success' => true,
        'unread_count' => $unreadCount,
        'data' => $formatted,
    ]);
});

Route::get('/notifications/unread-count', function (Request $request) {
    $userId = (int) preg_replace('/\D/', '', (string) ($request->query('user_id') ?: $request->user()?->id ?: $request->header('X-User-Id')));
    $isAdmin = filter_var($request->query('is_admin', false), FILTER_VALIDATE_BOOLEAN);

    $query = Notification::query();
    if ($isAdmin) {
        $query->forAdmin();
    } else {
        if (!$userId) {
            return response()->json(['success' => false, 'unread_count' => 0], 422);
        }
        $query->forUser($userId);
    }

    $unreadCount = $query->unread()->count();

    return response()->json([
        'success' => true,
        'unread_count' => $unreadCount,
    ]);
});

Route::post('/notifications/{id}/read', function (Request $request, $id) {
    $id = (int) preg_replace('/\D/', '', (string) $id);
    $notif = Notification::find($id);

    if (!$notif) {
        return response()->json([
            'success' => false,
            'message' => 'Notifikasi tidak ditemukan',
        ], 404);
    }

    $notif->markAsRead();

    // Hitung unread count terbaru untuk user/admin yang bersangkutan
    $unreadCountQuery = Notification::query();
    if ($notif->is_admin) {
        $unreadCountQuery->forAdmin();
    } else {
        $unreadCountQuery->forUser($notif->user_id);
    }
    $unreadCount = $unreadCountQuery->unread()->count();

    return response()->json([
        'success' => true,
        'message' => 'Notifikasi berhasil ditandai sebagai sudah dibaca',
        'unread_count' => $unreadCount,
        'data' => [
            'id' => (string) $notif->id,
            'is_read' => true,
            'status' => 'sudah_dibaca',
        ],
    ]);
});


// =========================================================================
// REKOMENDASI SAW (PROJECTS & CANDIDATES)
// =========================================================================
Route::get('/recommendations/projects/{studentId}', [CollaborationController::class, 'getProjectRecommendations']);
Route::get('/recommendations/candidates/{projectId}', [CollaborationController::class, 'getCandidateRecommendations']);

