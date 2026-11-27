<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Services\NotificationService;
use App\Models\Project;
use Illuminate\Support\Facades\Validator;

class ProyekController extends Controller
{
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'pembuat_id' => 'required|integer|exists:users,id',
            'kategori_id' => 'nullable|integer|exists:kategori,id',
            'nama_proyek' => 'required|string|max:255',
            'deskripsi' => 'nullable|string',
            'member_slots' => 'nullable|integer|min:1',
            'required_skills' => 'nullable',
            'target_cohort' => 'nullable',
            'target_cohorts' => 'nullable',
            'angkatan' => 'nullable',
            'target_programs' => 'nullable',
            'jurusan' => 'nullable|string|max:50',
            'prodi' => 'nullable|string|max:50',
            'program_studi' => 'nullable|string|max:50',
            'preset_rekomendasi' => 'nullable|string',
            'preset' => 'nullable|string',
            'criteria_weights' => 'nullable',
            'poster_url' => 'nullable',
            'poster' => 'nullable',
            'pamflet' => 'nullable',
            'file' => 'nullable',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Data proyek tidak valid',
                'errors' => $validator->errors(),
            ], 422);
        }

        $rawProdi = $request->input('target_programs') ?? $request->input('jurusan') ?? $request->input('prodi') ?? $request->input('program_studi');
        if (is_array($rawProdi)) {
            $cleaned = array_values(array_unique(array_filter(array_map(fn($v) => strtoupper(trim((string) $v)), $rawProdi))));
            $selectedProdi = !empty($cleaned) ? implode(', ', $cleaned) : null;
        } elseif (is_string($rawProdi)) {
            $selectedProdi = strtoupper(trim($rawProdi));
        } else {
            $selectedProdi = null;
        }

        $insertData = [
            'pembuat_id' => $request->pembuat_id,
            'kategori_id' => $request->kategori_id,
            'nama_proyek' => $request->nama_proyek,
            'deskripsi' => $request->deskripsi,
            'status' => 'aktif',
            'tanggal_buat' => now(),
        ];
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'member_slots')) {
            $insertData['member_slots'] = (int) ($request->input('member_slots') ?: 4);
        }
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'jurusan') && !empty($selectedProdi)) {
            $insertData['jurusan'] = $selectedProdi;
        }

        $preset = $request->input('preset_rekomendasi') ?? $request->input('preset') ?? 'Standar Berimbang';
        $presetNorm = match (strtolower(trim((string) $preset))) {
            'akademik', 'fokus akademik' => 'Fokus Akademik',
            'portofolio', 'fokus portofolio' => 'Fokus Portofolio',
            'keahlian', 'fokus keahlian' => 'Fokus Keahlian',
            default => 'Standar Berimbang',
        };
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'preset_rekomendasi')) {
            $insertData['preset_rekomendasi'] = $presetNorm;
        }

        // Handle Poster File Upload / Poster URL
        $posterFile = $request->file('poster') ?? $request->file('pamflet') ?? $request->file('file');
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'poster_url')) {
            if ($posterFile && $posterFile->isValid()) {
                $destination = public_path('uploads/project-posters');
                \Illuminate\Support\Facades\File::ensureDirectoryExists($destination, 0755, true);
                $ext = strtolower($posterFile->getClientOriginalExtension() ?: 'jpg');
                $filename = 'poster_' . time() . '_' . \Illuminate\Support\Str::random(8) . '.' . $ext;
                $posterFile->move($destination, $filename);
                $insertData['poster_url'] = 'uploads/project-posters/' . $filename;
            } elseif ($request->filled('poster_url')) {
                $insertData['poster_url'] = $request->input('poster_url');
            }
        }

        $id = DB::table('proyek')->insertGetId($insertData, 'id');

        $memberSlots = (int) ($request->input('member_slots') ?: 4);

        $skills = [];
        if ($request->has('required_skills')) {
            $raw = $request->input('required_skills');
            if (is_array($raw)) {
                $skills = array_filter(array_map('trim', $raw));
            } elseif (is_string($raw)) {
                $skills = array_filter(array_map('trim', explode(',', $raw)));
            }
        }

        $skillSlotsMap = [];
        if (!empty($skills)) {
            $numSkills = count($skills);
            $totalSlots = max($memberSlots, $numSkills);
            $baseSlots = intdiv($totalSlots, $numSkills);
            $remainder = $totalSlots % $numSkills;

            foreach (array_values($skills) as $index => $skill) {
                $slots = $baseSlots + ($index < $remainder ? 1 : 0);
                $skillSlotsMap[$skill] = $slots;
                DB::table('kriteria_anggota')->insert([
                    'proyek_id' => $id,
                    'keahlian' => $skill,
                    'jumlah_anggota' => $slots,
                ]);
            }
            $memberSlots = $totalSlots;
        } else {
            $skillSlotsMap['Anggota Tim'] = $memberSlots;
            DB::table('kriteria_anggota')->insert([
                'proyek_id' => $id,
                'keahlian' => 'Anggota Tim',
                'jumlah_anggota' => $memberSlots,
            ]);
        }

        DB::table('tim')->insert([
            'proyek_id' => $id,
            'nama_tim' => $request->nama_proyek,
            'deskripsi' => 'Tim proyek',
            'jumlah_anggota' => 0,
            'status' => 'aktif',
        ]);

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
            'k.nama_kategori',
        ];
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'jurusan')) {
            $selectCols[] = 'p.jurusan as prodi_proyek';
        }
        if (\Illuminate\Support\Facades\Schema::hasColumn('proyek', 'poster_url')) {
            $selectCols[] = 'p.poster_url';
        }

        $proyek = DB::table('proyek as p')
            ->leftJoin('users as u', 'p.pembuat_id', '=', 'u.id')
            ->leftJoin('mahasiswa as m', 'p.pembuat_id', '=', 'm.id')
            ->leftJoin('profil as pr', 'p.pembuat_id', '=', 'pr.user_id')
            ->leftJoin('kategori as k', 'p.kategori_id', '=', 'k.id')
            ->where('p.id', $id)
            ->select($selectCols)
            ->first();

        $host = request()?->getSchemeAndHttpHost() ?: url('/');
        if (($host === 'http://localhost' || $host === 'http://127.0.0.1') && config('app.env') === 'local') {
            $host = 'http://127.0.0.1:8000';
        }
        $rawPoster = $proyek->poster_url ?? null;
        $resolvedPoster = null;
        if (!empty($rawPoster)) {
            if (str_starts_with($rawPoster, 'http://') || str_starts_with($rawPoster, 'https://')) {
                $resolvedPoster = (str_contains($rawPoster, '/uploads/') && !str_contains($rawPoster, '/api/uploads/'))
                    ? str_replace('/uploads/', '/api/uploads/', $rawPoster)
                    : $rawPoster;
            } else {
                $cleanPoster = ltrim($rawPoster, '/');
                $resolvedPoster = str_starts_with($cleanPoster, 'uploads/')
                    ? rtrim($host, '/') . '/api/' . $cleanPoster
                    : rtrim($host, '/') . '/api/uploads/' . $cleanPoster;
            }
        }

        $prodiValue = $proyek->prodi_proyek ?? $proyek->jurusan_pembuat ?? 'TRPL';
        $targetProgs = array_values(array_unique(array_filter(array_map('trim', explode(',', (string) $prodiValue)))));
        $data = (array) $proyek;
        $data['jurusan'] = $prodiValue;
        $data['prodi'] = $prodiValue;
        $data['program_studi'] = $prodiValue;
        $data['target_programs'] = !empty($targetProgs) ? $targetProgs : [$prodiValue];
        $data['poster_url'] = $resolvedPoster;
        $data['member_slots'] = $memberSlots;
        $data['filled_slots'] = 0;
        $data['remaining_slots'] = $memberSlots;
        $data['is_full'] = false;
        $data['required_skills'] = !empty($skills) ? array_values($skills) : ['Anggota Tim'];
        $data['skill_slots'] = $skillSlotsMap;
        $data['members'] = [];
        $data['preset'] = $presetNorm;
        $data['preset_rekomendasi'] = $presetNorm;

        // Notifikasi ke Admin: proyek baru dibuat oleh mahasiswa
        try {
            $createdProject = Project::find($id);
            if ($createdProject) {
                NotificationService::notifyAdminProjectCreated($createdProject);
            }
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi admin project: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil dibuat',
            'data' => $data,
        ], 201);
    }
}
