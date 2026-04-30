<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        // 1. Validasi input
        $validated = $request->validate([
            'email' => 'required|email',
            'password' => 'required'
        ]);

        // 2. Cari user manual (lebih aman untuk debug)
        $user = User::where('email', $validated['email'])->first();

        if (!$user || !Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'message' => 'Login gagal'
            ], 401);
        }

        // 3. Hapus token lama (optional tapi disarankan)
        $user->tokens()->delete();

        // 4. Generate token baru
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Login berhasil',
            'user' => $user,
            'token' => $token
        ]);
    }

    public function updatePassword(Request $request)
    {
        $request->validate([
            'old_password' => 'required',
            'new_password' => 'required|min:8',
        ]);

        $user = auth()->user();

        if (!Hash::check($request->old_password, $user->password)) {
            return response()->json(['success' => false, 'message' => 'Password lama salah'], 400);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        return response()->json(['success' => true, 'message' => 'Password berhasil diperbarui']);
    }

    public function updateStatus(Request $request)
    {
        $request->validate(['status' => 'required|in:aktif,nonaktif', 'user_id' => 'required']);

        // Pastikan yang mengakses adalah admin
        if (auth()->user()->role !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $user = User::find($request->user_id);
        if (!$user) return response()->json(['success' => false, 'message' => 'User tidak ditemukan'], 404);

        $user->update(['status' => $request->status]);

        return response()->json(['success' => true, 'message' => 'Status berhasil diubah menjadi ' . $request->status]);
    }

    public function updatePhoto(Request $request)
    {
        $request->validate([
            'foto' => 'required|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $user = auth()->user();

        if ($request->hasFile('foto')) {
            $file = $request->file('foto');
            $filename = 'profile_' . time() . '.' . $file->getClientOriginalExtension();
            $file->storeAs('public/profile', $filename);

            $user->update(['foto' => $filename]);

            return response()->json([
                'success' => true,
                'message' => 'Foto profil diperbarui',
                'foto' => $filename
            ]);
        }

        return response()->json(['success' => false, 'message' => 'File tidak ditemukan'], 400);
    }
}
