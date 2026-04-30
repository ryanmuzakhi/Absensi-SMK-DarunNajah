@extends('admin.layouts.admin')

@section('title', 'Data Mata Pelajaran')

@section('content')
<div class="card shadow-sm border-0">
    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
        <h5 class="mb-0 fw-bold text-primary"><i class="fas fa-book me-2"></i> Daftar Mata Pelajaran</h5>
        <a href="/admin/mapel/create" class="btn btn-primary btn-sm shadow-sm">
            <i class="fas fa-plus me-1"></i> Tambah Mapel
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
                        <th class="fw-bold px-4">Nama Mata Pelajaran</th>
                        <th class="fw-bold text-center" width="180">Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($mapel as $m)
                    <tr>
                        <td class="text-center">{{ $loop->iteration }}</td>
                        <td class="fw-semibold px-4">{{ $m->nama_mata_pelajaran }}</td>
                        <td class="text-center">
                            <a href="/admin/mapel/{{ $m->id }}/edit" class="btn btn-warning btn-sm text-dark fw-bold px-3">
                                Edit
                            </a>
                            <form action="/admin/mapel/{{ $m->id }}" method="POST" class="d-inline" onsubmit="return confirm('Yakin ingin menghapus?')">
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
                        <td colspan="3" class="text-center py-4 text-muted">Belum ada data mata pelajaran.</td>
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
