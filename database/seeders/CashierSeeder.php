<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class CashierSeeder extends Seeder
{
    public function run(): void
    {
        DB::table('users')->insertOrIgnore([
            'name' => 'Pegawai Laundry Station',
            'username' => 'cashier',
            'email' => 'ibtkgdnk@gmail.com',
            'phone' => '0822332141',
            'password' => Hash::make('12345678'),
            'role' => 'cashier',
            'stamps' => 0,
            'free_wash_balance' => 0,
            'is_active' => true,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
