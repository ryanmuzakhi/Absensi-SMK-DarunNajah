<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AbsensiGuru;
use Illuminate\Http\Request;
use App\Exports\PresensiGuruExport;
use Maatwebsite\Excel\Facades\Excel;

class PresensiGuruController extends Controller
{
    public function index()
    {
        // Ambil data presensi hari ini
        $presensi = AbsensiGuru::with('user')
                    ->latest()
                    ->paginate(15);

        return view('admin.presensi_guru.index', compact('presensi'));
    }

    public function export()
    {
        return Excel::download(new PresensiGuruExport, 'rekap-presensi-guru-'.date('Y-m-d').'.xlsx');
    }

    public function destroy($id)
    {
        $presensi = AbsensiGuru::findOrFail($id);
        $presensi->delete();

        return back()->with('success', 'Data presensi berhasil dihapus');
    }
}
