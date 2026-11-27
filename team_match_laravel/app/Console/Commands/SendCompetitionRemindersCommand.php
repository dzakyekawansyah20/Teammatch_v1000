<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\Notification;
use App\Models\Student;
use App\Services\NotificationService;
use Carbon\Carbon;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

class SendCompetitionRemindersCommand extends Command
{
    protected $signature = 'app:send-competition-reminders';
    protected $description = 'Kirim pengingat notifikasi batas waktu kompetisi/lomba H-3 kepada mahasiswa';

    public function handle(): int
    {
        $this->info('Memeriksa deadline lomba H-3...');

        // Ambil daftar kompetisi (dari database jika ada tabel, atau fallback ke default kompetisi resmi)
        $competitions = $this->getCompetitionsList();
        $students = Student::all();

        if ($students->isEmpty()) {
            $this->info('Tidak ada data mahasiswa.');
            return 0;
        }

        $sentCount = 0;
        $now = Carbon::now('Asia/Jakarta');

        foreach ($competitions as $comp) {
            $deadline = Carbon::parse($comp['deadline'], 'Asia/Jakarta');
            
            // Hitung selisih hari menuju deadline: exactly 3 days (H-3)
            // Misalnya jika deadline 3 hari lagi (antara 2.0 hari s.d. 3.99 hari)
            $diffInDays = $now->diffInDays($deadline, false);
            
            // Cek apakah masuk kriteria pengingat H-3
            if ($diffInDays == 3 || ($diffInDays >= 2 && $diffInDays <= 3 && !$deadline->isPast())) {
                foreach ($students as $student) {
                    $relasiId = "comp_deadline_{$comp['id']}_{$student->id}";
                    
                    // Pastikan idempoten: cek apakah sudah pernah dikirimkan
                    $alreadyNotified = Notification::where('relasi_id', $relasiId)->exists();
                    if ($alreadyNotified) {
                        continue;
                    }

                    NotificationService::notifyCompetitionDeadline((int) $student->id, [
                        'id' => (string) $comp['id'],
                        'title' => (string) $comp['title'],
                        'deadline' => $deadline->toDateString(),
                    ]);
                    $sentCount++;
                }
            }
        }

        $this->info("Pengingat lomba berhasil diproses. Notifikasi terkirim: {$sentCount}");
        return 0;
    }

    private function getCompetitionsList(): array
    {
        if (Schema::hasTable('competitions')) {
            return DB::table('competitions')->get()->map(fn($c) => (array) $c)->toArray();
        }

        // Default data kompetisi resmi TeamMatch
        $now = Carbon::now('Asia/Jakarta');
        return [
            [
                'id' => 'comp-1',
                'title' => 'Gemastik XIX - Divisi UX Design & Software Development',
                'deadline' => $now->copy()->addDays(3)->toDateString(),
            ],
            [
                'id' => 'comp-2',
                'title' => 'BRI Hackathon 2026 - FinTech & AI Innovation',
                'deadline' => $now->copy()->addDays(5)->toDateString(),
            ],
            [
                'id' => 'comp-3',
                'title' => 'COMPFEST 18 - Software Engineering Academy & Hackathon',
                'deadline' => $now->copy()->addDays(12)->toDateString(),
            ],
        ];
    }
}
