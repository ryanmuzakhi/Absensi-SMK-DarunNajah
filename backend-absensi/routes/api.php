<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\MasterDataController;
use App\Http\Controllers\Api\AbsensiController;
use App\Http\Controllers\Api\AbsensiDetailController;
use App\Http\Controllers\Api\PresensiGuruController;

// LOGIN
Route::post('/login', [AuthController::class, 'login']);

// JALUR KHUSUS AMBIL GAMBAR (SULUSI 403)
Route::get('/get-foto/{filename}', [PresensiGuruController::class, 'getFoto']);

Route::middleware('auth:sanctum')->group(function () {
    // DATA USER & PROFILE
    Route::get('/user', function (Request $request) {
        $user = $request->user()->load('guru');
        return response()->json(['success' => true, 'data' => $user]);
    });
    Route::post('/user/update-password', [AuthController::class, 'updatePassword']);
    Route::post('/user/update-status', [AuthController::class, 'updateStatus']);
    Route::post('/user/update-photo', [AuthController::class, 'updatePhoto']);

    // PRESENSI GURU (MASUK/PULANG/IZIN)
    Route::get('/presensi-guru/config', [PresensiGuruController::class, 'getConfig']);
    Route::get('/history-guru', [PresensiGuruController::class, 'history']);
    Route::get('/download-report', [PresensiGuruController::class, 'downloadReport']);
    Route::post('/presensi-guru', [PresensiGuruController::class, 'store']);
    Route::post('/presensi-guru/pulang', [PresensiGuruController::class, 'pulang']);

    // ABSENSI SISWA
    Route::post('/absensi', [AbsensiController::class, 'store']);

    // MASTER DATA
    Route::get('/jurusan', [MasterDataController::class, 'jurusan']);
    Route::get('/kelas/{jurusan_id}', [MasterDataController::class, 'kelas']);
    Route::get('/mapel', [MasterDataController::class, 'mapel']);
    Route::get('/siswa', [MasterDataController::class, 'siswa']);

});
