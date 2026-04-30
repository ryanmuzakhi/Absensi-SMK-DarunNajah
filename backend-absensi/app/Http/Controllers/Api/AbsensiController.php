<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Absensi;
use App\Models\AbsensiDetail;
use Illuminate\Support\Facades\DB;

class AbsensiController extends Controller
{
    public function store(Request $request)
    {
        // 1. VALIDASI INPUT
        $request->validate([
            'mata_pelajaran_id' => 'required|exists:mata_pelajarans,id',
            'kelas_id' => 'required|exists:kelas,id',
            'jurusan_id' => 'required|exists:jurusans,id',
            'siswa' => 'required|array', // Data daftar siswa hadir/alfa
            'siswa.*.siswa_id' => 'required|exists:siswas,id',
            'siswa.*.status' => 'required|in:hadir,sakit,izin,alfa',
        ]);

        try {
            DB::beginTransaction();

            // 2. SIMPAN DATA INDUK ABSENSI
            $absensi = Absensi::create([
                'user_id'           => auth()->id(),
                'mata_pelajaran_id' => $request->mata_pelajaran_id,
                'kelas_id'          => $request->kelas_id,
                'jurusan_id'        => $request->jurusan_id,
                'tanggal'           => now()->toDateString(),
            ]);

            // 3. SIMPAN DETAIL KEHADIRAN SISWA
            foreach ($request->siswa as $item) {
                AbsensiDetail::create([
                    'absensi_id' => $absensi->id,
                    'siswa_id'   => $item['siswa_id'],
                    'status'     => $item['status'],
                ]);
            }

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Absensi berhasil dikirim dan tersimpan di Admin',
                'data'    => $absensi->load('details')
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan absensi: ' . $e->getMessage()
            ], 500);
        }
    }
}
