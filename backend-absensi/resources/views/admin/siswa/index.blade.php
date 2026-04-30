@extends('admin.layouts.admin')

@section('title', 'Data Siswa')

@section('content')
<div class="card shadow-sm border-0">
    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
        <h5 class="mb-0 fw-bold text-primary"><i class="fas fa-user-graduate me-2"></i> Daftar Siswa</h5>
        <a href="/admin/siswa/create" class="btn btn-primary btn-sm shadow-sm">
            <i class="fas fa-plus me-1"></i> Tambah Siswa
        </a>
    </div>
    <div class="card-body">
        @if(session('success'))
            <div class="alert alert-success">{{ session('success') }}</div>
        @endif

        <div class="table-responsive">
            <table class="table table-bordered align-middle">
                <thead style="background-color: #f8f9fa;">
                    <tr>
                        <th class="fw-bold text-center" width="50">No</th>
                        <th class="fw-bold">NIS</th>
                        <th class="fw-bold text-center">Nama Siswa</th>
                        <th class="fw-bold text-center">Kelas</th>
                        <th class="fw-bold text-center">Jurusan</th>
                        <th class="fw-bold text-center" width="180">Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($siswa as $s)
                    <tr>
                        <td class="text-center">{{ $loop->iteration }}</td>
                        <td>{{ $s->nis }}</td>
                        <td class="fw-semibold">{{ $s->nama }}</td>
                        <td class="text-center">{{ $s->kelas->nama_kelas }}</td>
                        <td>{{ $s->kelas->jurusan->nama_jurusan }}</td>
                        <td class="text-center">
                            <a href="/admin/siswa/{{ $s->id }}/edit" class="btn btn-warning btn-sm text-dark fw-bold px-3">
                                Edit
                            </a>
                            <form action="/admin/siswa/{{ $s->id }}" method="POST" class="d-inline" onsubmit="return confirm('Yakin ingin menghapus?')">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="btn btn-danger btn-sm fw-bold px-3">
                                    Hapus
                                </button>
                            </form>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="6" class="text-center py-4 text-muted">Belum ada data siswa.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

<style>
    .table thead th {
        color: #333;
        border-bottom: 2px solid #dee2e6;
        vertical-align: middle;
    }
    .table-bordered td, .table-bordered th {
        border: 1px solid #dee2e6;
    }
    .btn-sm {
        border-radius: 4px;
        font-size: 13px;
    }
</style>
@endsection
