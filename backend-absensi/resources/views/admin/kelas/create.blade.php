@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">Tambah Kelas</div>

    <div class="card-body">
        <form action="/admin/kelas" method="POST">
            @csrf

            <div class="mb-3">
                <label>Nama Kelas</label>
                <input type="text" name="nama_kelas" class="form-control">
            </div>

            <div class="mb-3">
                <label>Jurusan</label>
                <select name="jurusan_id" class="form-control">
                    <option value="">-- pilih jurusan --</option>
                    @foreach($jurusan as $j)
                        <option value="{{ $j->id }}">{{ $j->nama_jurusan }}</option>
                    @endforeach
                </select>
            </div>

            <button class="btn btn-success">Simpan</button>
        </form>
    </div>
</div>

@endsection
