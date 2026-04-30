<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use Illuminate\Http\Request;

class AbsensiController extends Controller
{
    public function index()
    {
        // Ambil data absensi terbaru, relasikan dengan user (guru), kelas, dan mapel
        $absensi = Absensi::with(['user', 'kelas', 'mapel'])
                    ->latest()
                    ->paginate(10);

        return view('admin.absensi.index', compact('absensi'));
    }

    public function show($id)
    {
        $absensi = Absensi::with(['user', 'kelas', 'mapel', 'details.siswa'])->findOrFail($id);
        return view('admin.absensi.show', compact('absensi'));
    }

    public function destroy($id)
    {
        $absensi = Absensi::findOrFail($id);
        $absensi->delete();

        return redirect()->route('absensi.index')->with('success', 'Data absensi berhasil dihapus');
    }
}
