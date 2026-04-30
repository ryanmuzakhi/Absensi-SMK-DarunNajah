@extends('admin.layouts.admin')

@section('title', 'Edit Jurusan')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3">
                <h5 class="mb-0 fw-bold text-primary"><i class="fas fa-edit me-2"></i> Edit Nama Jurusan</h5>
            </div>
            <div class="card-body p-4">
                <form action="/admin/jurusan/{{ $jurusan->id }}" method="POST">
                    @csrf
                    @method('PUT')

                    <div class="mb-4">
                        <label class="form-label fw-bold">Nama Jurusan</label>
                        <input type="text" name="nama_jurusan" value="{{ $jurusan->nama_jurusan }}" class="form-control @error('nama_jurusan') is-invalid @enderror" placeholder="Contoh: Rekayasa Perangkat Lunak" required>
                        @error('nama_jurusan')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="d-flex justify-content-between">
                        <a href="/admin/jurusan" class="btn btn-light px-4 border">Batal</a>
                        <button type="submit" class="btn btn-primary px-4 shadow-sm">Simpan Perubahan</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection
