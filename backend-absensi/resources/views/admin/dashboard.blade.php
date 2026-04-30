@extends('admin.layouts.admin')

@section('title', 'Dashboard Overview')

@section('content')
<div class="row">
    <!-- Card Statistik -->
    <div class="col-md-3 mb-4">
        <div class="card bg-info text-white h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="text-uppercase mb-1">Total Guru</h6>
                        <h2 class="mb-0">{{ \App\Models\User::where('role', 'guru')->count() }}</h2>
                    </div>
                    <i class="fas fa-chalkboard-teacher fa-2x opacity-50"></i>
                </div>
            </div>
            <div class="card-footer d-flex align-items-center justify-content-between small">
                <a class="text-white stretched-link" href="/admin/guru">Lihat Detail</a>
                <i class="fas fa-angle-right"></i>
            </div>
        </div>
    </div>

    <div class="col-md-3 mb-4">
        <div class="card bg-primary text-white h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="text-uppercase mb-1">Total Jurusan</h6>
                        <h2 class="mb-0">{{ \App\Models\Jurusan::count() }}</h2>
                    </div>
                    <i class="fas fa-tags fa-2x opacity-50"></i>
                </div>
            </div>
            <div class="card-footer d-flex align-items-center justify-content-between small">
                <a class="text-white stretched-link" href="/admin/jurusan">Lihat Detail</a>
                <i class="fas fa-angle-right"></i>
            </div>
        </div>
    </div>

    <div class="col-md-3 mb-4">
        <div class="card bg-success text-white h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="text-uppercase mb-1">Total Kelas</h6>
                        <h2 class="mb-0">{{ \App\Models\Kelas::count() }}</h2>
                    </div>
                    <i class="fas fa-door-open fa-2x opacity-50"></i>
                </div>
            </div>
            <div class="card-footer d-flex align-items-center justify-content-between small">
                <a class="text-white stretched-link" href="/admin/kelas">Lihat Detail</a>
                <i class="fas fa-angle-right"></i>
            </div>
        </div>
    </div>

    <div class="col-md-3 mb-4">
        <div class="card bg-warning text-dark h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="text-uppercase mb-1">Total Siswa</h6>
                        <h2 class="mb-0">{{ \App\Models\Siswa::count() }}</h2>
                    </div>
                    <i class="fas fa-user-graduate fa-2x opacity-50"></i>
                </div>
            </div>
            <div class="card-footer d-flex align-items-center justify-content-between small">
                <a class="text-dark stretched-link" href="/admin/siswa">Lihat Detail</a>
                <i class="fas fa-angle-right"></i>
            </div>
        </div>
    </div>

    <div class="col-md-3 mb-4">
        <div class="card bg-danger text-white h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="text-uppercase mb-1">Mata Pelajaran</h6>
                        <h2 class="mb-0">{{ \App\Models\MataPelajaran::count() }}</h2>
                    </div>
                    <i class="fas fa-book fa-2x opacity-50"></i>
                </div>
            </div>
            <div class="card-footer d-flex align-items-center justify-content-between small">
                <a class="text-white stretched-link" href="/admin/mapel">Lihat Detail</a>
                <i class="fas fa-angle-right"></i>
            </div>
        </div>
    </div>
</div>

<div class="row mt-2">
    <!-- Hasil Riwayat Presensi Siswa -->
    <div class="col-lg-6">
        <div class="card mb-4 shadow-sm">
            <div class="card-header bg-white font-weight-bold">
                <i class="fas fa-user-graduate me-1 text-primary"></i> Riwayat Presensi Siswa Terbaru
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Guru</th>
                                <th>Mapel</th>
                                <th>Kelas</th>
                                <th>Tanggal</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($riwayatPresensiSiswa as $row)
                            <tr>
                                <td>{{ $row->user->name ?? '-' }}</td>
                                <td>{{ $row->mapel->nama_mata_pelajaran ?? '-' }}</td>
                                <td>{{ $row->kelas->nama_kelas ?? '-' }}</td>
                                <td>{{ date('d/m/Y', strtotime($row->tanggal)) }}</td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="4" class="text-center py-3">Belum ada riwayat presensi siswa</td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="card-footer bg-white text-center">
                <a href="/admin/absensi" class="small text-primary">Lihat Semua Riwayat</a>
            </div>
        </div>
    </div>

    <!-- Hasil Presensi Guru -->
    <div class="col-lg-6">
        <div class="card mb-4 shadow-sm">
            <div class="card-header bg-white font-weight-bold">
                <i class="fas fa-user-tie me-1 text-success"></i> Riwayat Presensi Guru Terbaru
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Guru</th>
                                <th>Status</th>
                                <th>Waktu</th>
                                <th>Ket</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($riwayatPresensiGuru as $row)
                            <tr>
                                <td class="fw-bold">{{ $row->user->name ?? '-' }}</td>
                                <td>
                                    @if($row->status == 'hadir')
                                        <span class="badge bg-success">Hadir</span>
                                    @else
                                        <span class="badge bg-warning">{{ ucfirst($row->status) }}</span>
                                    @endif
                                </td>
                                <td>{{ $row->jam_masuk ?? '-' }}</td>
                                <td><small>{{ $row->keterangan ?? '-' }}</small></td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="4" class="text-center py-3">Belum ada presensi guru hari ini</td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="card-footer bg-white text-center">
                <a href="/admin/presensi-guru" class="small text-success">Lihat Semua Presensi</a>
            </div>
        </div>
    </div>
</div>
@endsection
