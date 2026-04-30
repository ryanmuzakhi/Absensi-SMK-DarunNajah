@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">
        <h5>Tambah Jurusan</h5>
    </div>

    <div class="card-body">
        <form action="/admin/jurusan" method="POST">
            @csrf

            <div class="mb-3">
                <label>Nama Jurusan</label>
                <input type="text" name="nama_jurusan" class="form-control">
            </div>

            <button class="btn btn-success">Simpan</button>
            <a href="/admin/jurusan" class="btn btn-secondary">Kembali</a>
        </form>
    </div>
</div>

@endsection
