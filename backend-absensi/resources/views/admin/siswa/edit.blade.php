@extends('admin.layouts.admin')

@section('content')

<div class="card">
    <div class="card-header">Edit Siswa</div>

    <div class="card-body">
        <form action="/admin/siswa/{{ $siswa->id }}" method="POST">
            @csrf
            @method('PUT')

            <div class="mb-3">
                <label>NIS</label>
                <input type="text" name="nis" value="{{ $siswa->nis }}" class="form-control">
            </div>

            <div class="mb-3">
                <label>Nama</label>
                <input type="text" name="nama" value="{{ $siswa->nama }}" class="form-control">
            </div>

            <div class="mb-3">
                <label>Kelas</label>
                <select name="kelas_id" class="form-control">
                    @foreach($kelas as $k)
                        <option value="{{ $k->id }}"
                            {{ $siswa->kelas_id == $k->id ? 'selected' : '' }}>
                            {{ $k->nama_kelas }}
                        </option>
                    @endforeach
                </select>
            </div>

            <button class="btn btn-primary">Update</button>
        </form>
    </div>
</div>

@endsection
