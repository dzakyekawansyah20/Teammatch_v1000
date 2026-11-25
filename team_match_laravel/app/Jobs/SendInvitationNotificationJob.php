<?php

namespace App\Jobs;

use App\Models\Notification;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;

class SendInvitationNotificationJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public function __construct(
        public int $targetUserId,
        public string $projectTitle,
        public string $senderName,
        public string $roleOffered
    ) {}

    public function handle(): void
    {
        Notification::create([
            'user_id' => $this->targetUserId,
            'judul' => 'Undangan Tim Baru',
            'pesan' => "{$this->senderName} mengundang Anda bergabung ke proyek \"{$this->projectTitle}\" sebagai {$this->roleOffered}.",
            'waktu' => now()->setTimezone('Asia/Jakarta'),
            'dibaca' => false,
        ]);
    }
}
