@extends('admin.layouts.admin')

@section('title', 'Data Guru')

@section('content')
<div class="container-fluid px-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold text-dark mb-0">Data Guru</h4>
            <p class="text-muted small mb-0">Daftar tenaga pengajar SMK Darun Najah</p>
        </div>
        <a href="{{ route('guru.create') }}" class="btn btn-primary shadow-sm px-4">
            <i class="fas fa-plus me-2"></i> Tambah Guru
        </a>
    </div>

    <div class="card shadow-sm border-0">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-bordered align-middle mb-0">
                    <thead class="bg-light">
                        <tr class="text-center">
                            <th width="5%">No</th>
                            <th width="30%">Nama Guru</th>
                            <th width="25%">No. WhatsApp</th>
                            <th width="20%">Status Akun</th>
                            <th width="20%">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($guru as $index => $item)
                        <tr>
                            <td class="text-center">{{ $index + 1 }}</td>
                            <td class="fw-bold ps-3">
                                {{ $item->user->name ?? 'User Terhapus' }}
                            </td>
                            <td class="text-center">{{ $item->no_hp ?? '-' }}</td>
                            <td class="text-center">
                                @php $status = $item->user->status ?? 'aktif'; @endphp
                                <span class="badge {{ $status == 'aktif' ? 'bg-success' : 'bg-danger' }} px-3">
                                    {{ strtoupper($status) }}
                                </span>
                            </td>
                            <td class="text-center">
                                <div class="d-flex justify-content-center gap-2">
                                    <a href="{{ route('guru.edit', $item->id) }}" class="btn btn-warning btn-sm fw-bold px-3 text-white">
                                        Edit
                                    </a>
                                    <form action="{{ route('guru.destroy', $item->id) }}" method="POST" class="d-inline">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="btn btn-danger btn-sm fw-bold px-3" onclick="return confirm('Hapus data guru ini?')">
                                            Hapus
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="6" class="text-center py-4 text-muted">Data tidak ditemukan</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<style>
    .table thead th {
        font-weight: 600;
        color: #333;
        border-bottom: 2px solid #dee2e6;
        vertical-align: middle;
    }
    .btn-warning {
        background-color: #ffc107;
        border-color: #ffc107;
    }
    .btn-warning:hover {
        background-color: #e0a800;
        color: white;
    }
    .table-bordered td, .table-bordered th {
        border: 1px solid #dee2e6 !important;
    }
</style>
@endsection
