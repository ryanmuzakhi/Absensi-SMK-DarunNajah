<?php

namespace App\Exports;

use App\Models\AbsensiGuru;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class PresensiGuruExport implements FromCollection, WithHeadings, WithMapping
{
    public function collection()
    {
        return AbsensiGuru::with('user')->get();
    }

    public function headings(): array
    {
        return [
            'No',
            'Nama Guru',
            'Tanggal',
            'Jam Masuk',
            'Jam Pulang',
            'Status',
            'Keterangan'
        ];
    }

    public function map($presensi): array
    {
        static $no = 1;
        return [
            $no++,
            $presensi->user->name ?? 'N/A',
            $presensi->tanggal,
            $presensi->jam_masuk ?? '-',
            $presensi->jam_pulang ?? '-',
            strtoupper($presensi->status),
            $presensi->keterangan ?? '-'
        ];
    }
}
