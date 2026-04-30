<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('absensi_gurus', function (Blueprint $table) {
            $table->string('latitude_masuk')->nullable()->after('status');
            $table->string('longitude_masuk')->nullable()->after('latitude_masuk');
            $table->string('latitude_pulang')->nullable()->after('longitude_masuk');
            $table->string('longitude_pulang')->nullable()->after('latitude_pulang');
            $table->string('foto_masuk')->nullable()->after('longitude_pulang');
            $table->string('foto_pulang')->nullable()->after('foto_masuk');
        });
    }

    public function down(): void
    {
        Schema::table('absensi_gurus', function (Blueprint $table) {
            $table->dropColumn(['latitude_masuk', 'longitude_masuk', 'latitude_pulang', 'longitude_pulang', 'foto_masuk', 'foto_pulang']);
        });
    }
};
