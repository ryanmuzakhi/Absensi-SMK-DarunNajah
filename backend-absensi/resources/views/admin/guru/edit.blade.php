@extends('admin.layouts.admin')

@section('title', 'Edit Guru')

@section('content')
<div class="container-fluid px-4">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="d-flex align-items-center mb-4">
                <a href="{{ route('guru.index') }}" class="btn btn-outline-secondary btn-sm rounded-circle me-3">
                    <i class="fas fa-arrow-left"></i>
                </a>
                <h4 class="fw-bold text-dark mb-0">Edit Data Guru</h4>
            </div>

            <div class="card shadow-sm border-0 rounded-3">
                <div class="card-body p-4">
                    <form action="{{ route('guru.update', $guru->id) }}" method="POST">
                        @csrf
                        @method('PUT')
                        <div class="row g-3">
                            <div class="col-md-12 text-center mb-3">
                                @if($guru->foto)
                                    <img src="{{ url('/api/get-foto/' . $guru->foto) }}" class="rounded-circle shadow-sm border" width="100" height="100" style="object-fit: cover;">
                                @else
                                    <div class="mx-auto rounded-circle bg-light text-muted d-flex align-items-center justify-content-center" style="width: 100px; height: 100px; font-size: 2rem;">
                                        <i class="fas fa-user"></i>
                                    </div>
                                @endif
                                <p class="small text-muted mt-2">ID Guru: #{{ str_pad($guru->id, 4, '0', STR_PAD_LEFT) }}</p>
                            </div>

                            <div class="col-md-12">
                                <label class="form-label fw-bold small text-muted text-uppercase">Nama Lengkap</label>
                                <input type="text" name="name" class="form-control @error('name') is-invalid @enderror" value="{{ old('name', $guru->name) }}" required>
                                @error('name') <div class="invalid-feedback">{{ $message }}</div> @enderror
                            </div>

                            <div class="col-md-12">
                                <label class="form-label fw-bold small text-muted text-uppercase">Email</label>
                                <input type="email" name="email" class="form-control @error('email') is-invalid @enderror" value="{{ old('email', $guru->email) }}" required>
                                @error('email') <div class="invalid-feedback">{{ $message }}</div> @enderror
                            </div>

                            <div class="col-md-6">
                                <label class="form-label fw-bold small text-muted text-uppercase">Role / Hak Akses</label>
                                <select name="role" class="form-select">
                                    <option value="guru" {{ $guru->role == 'guru' ? 'selected' : '' }}>Guru</option>
                                    <option value="admin" {{ $guru->role == 'admin' ? 'selected' : '' }}>Administrator</option>
                                </select>
                            </div>

                            <div class="col-md-6">
                                <label class="form-label fw-bold small text-muted text-uppercase">Status Akun</label>
                                <select name="status" class="form-select">
                                    <option value="aktif" {{ ($guru->status ?? 'aktif') == 'aktif' ? 'selected' : '' }}>Aktif</option>
                                    <option value="nonaktif" {{ ($guru->status ?? 'aktif') == 'nonaktif' ? 'selected' : '' }}>Nonaktif</option>
                                </select>
                            </div>

                            <div class="col-md-12 mt-4">
                                <div class="alert alert-info border-0 small">
                                    <i class="fas fa-info-circle me-2"></i> Biarkan password kosong jika tidak ingin mengubahnya.
                                </div>
                                <label class="form-label fw-bold small text-muted text-uppercase">Password Baru (Opsional)</label>
                                <input type="password" name="password" class="form-control @error('password') is-invalid @enderror" placeholder="Masukkan password baru...">
                                @error('password') <div class="invalid-feedback">{{ $message }}</div> @enderror
                            </div>

                            <div class="col-md-12 mt-4">
                                <button type="submit" class="btn btn-primary w-100 py-2 fw-bold shadow-sm">
                                    <i class="fas fa-sync me-2"></i> Perbarui Data Guru
                                </button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
