@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">Tambah Siswa</div>

    <div class="card-body">
        <form action="/admin/siswa" method="POST">
            @csrf

            <div class="mb-3">
                <label>NIS</label>
                <input type="text" name="nis" class="form-control">
            </div>

            <div class="mb-3">
                <label>Nama</label>
                <input type="text" name="nama" class="form-control">
            </div>

            <div class="mb-3">
                <label>Kelas</label>
                <select name="kelas_id" class="form-control">
                    <option value="">-- pilih kelas --</option>
                    @foreach($kelas as $k)
                        <option value="{{ $k->id }}">
                            {{ $k->nama_kelas }} - {{ $k->jurusan->nama_jurusan }}
                        </option>
                    @endforeach
                </select>
            </div>

            <button class="btn btn-success">Simpan</button>
        </form>
    </div>
</div>

@endsection
