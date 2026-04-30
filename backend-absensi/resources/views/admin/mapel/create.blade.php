@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">Tambah Mata Pelajaran</div>

    <div class="card-body">
        <form action="/admin/mapel" method="POST">
            @csrf

            <div class="mb-3">
                <label>Nama Mapel</label>
                <input type="text" name="nama_mata_pelajaran" class="form-control" required>
            </div>

            <button class="btn btn-success">Simpan</button>
        </form>
    </div>
</div>

@endsection
