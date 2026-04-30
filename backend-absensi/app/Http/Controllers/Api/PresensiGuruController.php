<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\AbsensiGuru;
use App\Models\Setting;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;

class PresensiGuruController extends Controller
{
    public function getConfig()
    {
        $setting = Setting::first();
        return response()->json(['success' => true, 'data' => $setting]);
    }

    public function history()
    {
        $history = AbsensiGuru::where('guru_id', auth()->id())
                    ->orderBy('tanggal', 'desc')
                    ->get();

        $events = [];
        foreach ($history as $item) {
            // Entitas Masuk (atau Izin/Sakit)
            $events[] = [
                'id' => $item->id,
                'tipe' => $item->status == 'hadir' ? 'Masuk' : ucfirst($item->status),
                'tanggal' => $item->tanggal,
                'jam' => $item->jam_masuk ?? '--:--',
                'foto' => $item->foto_masuk,
                'status' => $item->status,
                'lat' => $item->latitude_masuk,
                'long' => $item->longitude_masuk,
                'keterangan' => $item->keterangan ?? ($item->status == 'hadir' ? 'Hadir Tepat Waktu' : '-'),
            ];

            // Entitas Pulang (Hanya jika sudah absen pulang)
            if ($item->jam_pulang) {
                $events[] = [
                    'id' => $item->id,
                    'tipe' => 'Pulang',
                    'tanggal' => $item->tanggal,
                    'jam' => $item->jam_pulang,
                    'foto' => $item->foto_pulang ?? $item->foto_masuk, // Fallback ke foto masuk jika tidak ada foto pulang
                    'status' => 'hadir',
                    'lat' => $item->latitude_pulang,
                    'long' => $item->longitude_pulang,
                    'keterangan' => 'Selesai Tugas',
                ];
            }
        }

        return response()->json([
            'success' => true,
            'data' => $events
        ]);
    }

    public function getFoto($filename)
    {
        // Cek di folder presensi (untuk foto absen/izin)
        $path = storage_path('app/public/presensi/' . $filename);
        if (!file_exists($path)) {
            // Cek di root public (untuk foto profil)
            $path = storage_path('app/public/' . $filename);
            if (!file_exists($path)) {
                // Jika tidak ada, kembalikan gambar placeholder atau 404
                return response()->json(['message' => 'File tidak ditemukan'], 404);
            }
        }
        $file = file_get_contents($path);
        $type = mime_content_type($path);
        return response($file)->header('Content-Type', $type);
    }

    public function store(Request $request)
    {
        $request->validate([
            'status' => 'required|in:hadir,izin,sakit',
            'latitude' => 'nullable',
            'longitude' => 'nullable',
            'foto' => 'nullable|image|mimes:jpeg,png,jpg',
        ]);

        $setting = Setting::first();
        $user = auth()->user();
        $today = Carbon::today()->toDateString();

        if ($request->status == 'hadir') {
            if (!$request->latitude || !$request->longitude) {
                return response()->json(['success' => false, 'message' => 'Lokasi tidak terdeteksi'], 400);
            }
            $jarak = $this->calculateDistance($request->latitude, $request->longitude, $setting->latitude, $setting->longitude);
            if ($jarak > $setting->radius) {
                return response()->json(['success' => false, 'message' => 'Di luar radius!'], 400);
            }
        }

        $cek = AbsensiGuru::where('guru_id', $user->id)->where('tanggal', $today)->first();
        if ($cek) return response()->json(['success' => false, 'message' => 'Sudah absen hari ini'], 400);

        $data = ['guru_id' => $user->id, 'tanggal' => $today, 'status' => $request->status, 'keterangan' => $request->keterangan];

        if ($request->status == 'hadir') {
            $data['jam_masuk'] = Carbon::now()->toTimeString();
            $data['latitude_masuk'] = $request->latitude;
            $data['longitude_masuk'] = $request->longitude;
        }

        if ($request->hasFile('foto')) {
            $file = $request->file('foto');
            $prefix = $request->status == 'hadir' ? 'masuk_' : ($request->status . '_');
            $filename = $prefix . time() . '.' . $file->getClientOriginalExtension();
            $file->storeAs('public/presensi', $filename);
            $data['foto_masuk'] = $filename; // Foto izin/sakit disimpan di foto_masuk
        }

        $presensi = AbsensiGuru::create($data);
        return response()->json(['success' => true, 'message' => 'Berhasil absen', 'data' => $presensi]);
    }

    public function pulang(Request $request)
    {
        $request->validate(['latitude' => 'required', 'longitude' => 'required', 'foto' => 'nullable|image']);

        $setting = Setting::first();
        $jarak = $this->calculateDistance($request->latitude, $request->longitude, $setting->latitude, $setting->longitude);

        if ($jarak > $setting->radius) return response()->json(['success' => false, 'message' => 'Di luar radius!'], 400);

        $presensi = AbsensiGuru::where('guru_id', auth()->id())->where('tanggal', Carbon::today()->toDateString())->first();
        if (!$presensi) return response()->json(['success' => false, 'message' => 'Belum absen masuk'], 400);

        $updateData = [
            'jam_pulang' => Carbon::now()->toTimeString(),
            'latitude_pulang' => $request->latitude,
            'longitude_pulang' => $request->longitude,
        ];

        if ($request->hasFile('foto')) {
            $file = $request->file('foto');
            $filename = 'pulang_' . time() . '.' . $file->getClientOriginalExtension();
            $file->storeAs('public/presensi', $filename);
            $updateData['foto_pulang'] = $filename;
        }

        $presensi->update($updateData);
        return response()->json(['success' => true, 'message' => 'Berhasil pulang']);
    }

    private function calculateDistance($lat1, $lon1, $lat2, $lon2)
    {
        $theta = $lon1 - $lon2;
        $dist = sin(deg2rad($lat1)) * sin(deg2rad($lat2)) +  cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * cos(deg2rad($theta));
        $dist = acos($dist); $dist = rad2deg($dist);
        $miles = $dist * 60 * 1.1515;
        return ($miles * 1.609344) * 1000;
    }

    public function downloadReport(Request $request)
    {
        $guruId = auth()->id();
        return response()->json(['success' => true, 'url' => url("admin/presensi-guru-export?guru_id=$guruId")]);
    }
}
