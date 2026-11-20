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
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Data proyek tidak valid',
                'errors' => $validator->errors(),
            ], 422);
        }

        $id = DB::table('proyek')->insertGetId([
            'pembuat_id' => $request->pembuat_id,
            'kategori_id' => $request->kategori_id,
            'nama_proyek' => $request->nama_proyek,
            'deskripsi' => $request->deskripsi,
            'status' => 'aktif',
            'tanggal_buat' => now(),
        ], 'id');

        $proyek = DB::table('proyek')
            ->where('id', $id)
            ->first();

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil dibuat',
            'data' => $proyek,
        ], 201);
    }
}
