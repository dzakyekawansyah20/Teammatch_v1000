<?php

use Illuminate\Support\Facades\Route;
use App\Livewire\Student\StudentPortal;
use App\Livewire\Admin\AdminPortal;
use App\Http\Controllers\Auth\AuthenticatedSessionController;
use App\Http\Controllers\StudentInviteController;

Route::get('/login', [AuthenticatedSessionController::class, 'create'])->name('login');
Route::post('/login', [AuthenticatedSessionController::class, 'store'])->middleware('throttle:5,1');
Route::post('/logout', [AuthenticatedSessionController::class, 'destroy'])
    ->middleware('auth')
    ->name('logout');

Route::get('/', StudentPortal::class)
    ->middleware(['auth', 'portal:student'])
    ->name('student.portal');

Route::get('/admin', AdminPortal::class)
    ->middleware(['auth', 'portal:admin'])
    ->name('admin.portal');

Route::middleware(['auth'])->group(function (): void {
    Route::post('/student/invitations', [StudentInviteController::class, 'store'])
        ->middleware('portal:student')
        ->name('student.invite.store');

    Route::get('/dashboard', fn () => redirect()->route('admin.portal'))
        ->middleware('portal:admin')
        ->name('admin.dashboard');

    Route::get('/mahasiswa/dashboard', fn () => redirect()->route('student.portal'))
        ->middleware('portal:student')
        ->name('mahasiswa.dashboard');

    Route::get('/mahasiswa', fn () => redirect()->route('student.portal'))
        ->middleware('portal:student')
        ->name('mahasiswa');
});

Route::get('/register', function () {
    return redirect()->route('login');
})->name('register');

