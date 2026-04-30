@extends('admin.layouts.admin')

@section('title', 'Edit Mata Pelajaran')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3">
                <h5 class="mb-0 fw-bold text-primary"><i class="fas fa-edit me-2"></i> Edit Mata Pelajaran</h5>
            </div>
            <div class="card-body p-4">
                <form action="/admin/mapel/{{ $mapel->id }}" method="POST">
                    @csrf
                    @method('PUT')

                    <div class="mb-4">
                        <label class="form-label fw-bold">Nama Mata Pelajaran</label>
                        <input type="text" name="nama_mata_pelajaran" value="{{ $mapel->nama_mata_pelajaran }}" class="form-control @error('nama_mata_pelajaran') is-invalid @enderror" placeholder="Contoh: Matematika" required>
                        @error('nama_mata_pelajaran')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="d-flex justify-content-between">
                        <a href="/admin/mapel" class="btn btn-light px-4">Batal</a>
                        <button type="submit" class="btn btn-primary px-4 shadow-sm">Simpan Perubahan</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection
