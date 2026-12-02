<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class OwnerSeeder extends Seeder
{
    public function run(): void
    {
        DB::table('users')->insertOrIgnore([
            'name' => 'Owner Laundry Station',
            'username' => 'owner',
            'email' => 'burgrl@gmail.com',
            'phone' => '080000000000',
            'password' => Hash::make('12345678'),
            'role' => 'owner',
            'stamps' => 0,
            'free_wash_balance' => 0,
            'is_active' => true,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
