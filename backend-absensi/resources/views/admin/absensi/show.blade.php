@extends('admin.layouts.admin')

@section('title', 'Detail Absensi Siswa')

@section('content')
<div class="mb-3">
    <a href="/admin/absensi" class="btn btn-light border shadow-sm btn-sm">
        <i class="fas fa-arrow-left me-1"></i> Kembali ke Daftar
    </a>
</div>

<div class="row">
    <!-- Informasi Utama -->
    <div class="col-md-4">
        <div class="card shadow-sm border-0 mb-4">
            <div class="card-header bg-white py-3">
                <h6 class="mb-0 fw-bold text-primary"><i class="fas fa-info-circle me-2"></i> Info Absensi</h6>
            </div>
            <div class="card-body">
                <div class="mb-3">
                    <label class="text-muted small d-block">Guru Pengajar</label>
                    <span class="fw-bold text-dark">{{ $absensi->user->name ?? 'N/A' }}</span>
                </div>
                <div class="mb-3">
                    <label class="text-muted small d-block">Mata Pelajaran</label>
                    <span class="fw-bold text-dark">{{ $absensi->mapel->nama_mata_pelajaran ?? 'N/A' }}</span>
                </div>
                <div class="mb-3">
                    <label class="text-muted small d-block">Kelas</label>
                    <span class="badge bg-primary px-3">{{ $absensi->kelas->nama_kelas ?? 'N/A' }}</span>
                </div>
                <div class="mb-0">
                    <label class="text-muted small d-block">Waktu Absensi</label>
                    <span class="fw-bold text-secondary">{{ $absensi->created_at->format('d M Y, H:i') }} WIB</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Tabel Daftar Hadir Siswa -->
    <div class="col-md-8">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3">
                <h6 class="mb-0 fw-bold text-primary"><i class="fas fa-users me-2"></i> Kehadiran Siswa</h6>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-bordered align-middle table-hover">
                        <thead class="bg-light text-center">
                            <tr>
                                <th width="50" class="fw-bold">No</th>
                                <th class="fw-bold">Nama Siswa</th>
                                <th width="150" class="fw-bold">Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($absensi->details as $detail)
                            <tr>
                                <td class="text-center">{{ $loop->iteration }}</td>
                                <td class="fw-semibold text-dark">{{ $detail->siswa->nama ?? 'N/A' }}</td>
                                <td class="text-center">
                                    @if($detail->status == 'hadir')
                                        <span class="badge bg-success w-100 py-2">Hadir</span>
                                    @elseif($detail->status == 'sakit')
                                        <span class="badge bg-warning text-dark w-100 py-2">Sakit</span>
                                    @elseif($detail->status == 'izin')
                                        <span class="badge bg-info text-white w-100 py-2">Izin</span>
                                    @else
                                        <span class="badge bg-danger w-100 py-2">Alfa</span>
                                    @endif
                                </td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="3" class="text-center py-4 text-muted">Data kehadiran siswa tidak ditemukan.</td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<style>
    .table thead th {
        font-size: 13px;
        text-transform: uppercase;
        color: #555;
    }
    .badge {
        font-weight: 600;
        font-size: 11px;
        border-radius: 4px;
    }
</style>
@endsection
