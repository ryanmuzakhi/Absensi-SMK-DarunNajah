@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">Edit Kelas</div>

    <div class="card-body">
        <form action="/admin/kelas/{{ $kelas->id }}" method="POST">
            @csrf
            @method('PUT')

            <div class="mb-3">
                <label>Nama Kelas</label>
                <input type="text" name="nama_kelas" value="{{ $kelas->nama_kelas }}" class="form-control">
            </div>

            <div class="mb-3">
                <label>Jurusan</label>
                <select name="jurusan_id" class="form-control">
                    @foreach($jurusan as $j)
                        <option value="{{ $j->id }}"
                            {{ $kelas->jurusan_id == $j->id ? 'selected' : '' }}>
                            {{ $j->nama_jurusan }}
                        </option>
                    @endforeach
                </select>
            </div>

            <button class="btn btn-primary">Update</button>
        </form>
    </div>
</div>

@endsection
