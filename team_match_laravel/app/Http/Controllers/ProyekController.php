<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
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
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Data proyek tidak valid',
                'errors' => $validator->errors(),
            ], 422);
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

        $proyek = DB::table('proyek as p')
            ->leftJoin('users as u', 'p.pembuat_id', '=', 'u.id')
            ->leftJoin('mahasiswa as m', 'p.pembuat_id', '=', 'm.id')
            ->leftJoin('profil as pr', 'p.pembuat_id', '=', 'pr.user_id')
            ->leftJoin('kategori as k', 'p.kategori_id', '=', 'k.id')
            ->where('p.id', $id)
            ->select(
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
            )
            ->first();

        $data = (array) $proyek;
        $data['member_slots'] = $memberSlots;
        $data['filled_slots'] = 0;
        $data['remaining_slots'] = $memberSlots;
        $data['is_full'] = false;
        $data['required_skills'] = !empty($skills) ? array_values($skills) : ['Anggota Tim'];
        $data['skill_slots'] = $skillSlotsMap;
        $data['members'] = [];

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil dibuat',
            'data' => $data,
        ], 201);
    }
}
