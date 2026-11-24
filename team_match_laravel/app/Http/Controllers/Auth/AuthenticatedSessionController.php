<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AuthenticatedSessionController extends Controller
{
    public function create(): Response|RedirectResponse
    {
        if (Auth::check()) {
            $destination = Auth::user()->portalRouteName();

            if ($destination !== null) {
                return redirect()->route($destination);
            }
        }

        return response()
            ->view('auth.login')
            ->header('Cache-Control', 'no-cache, no-store, max-age=0, must-revalidate')
            ->header('Pragma', 'no-cache');
    }

    public function store(Request $request): RedirectResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        if (! Auth::attempt($credentials)) {
            return $this->invalidCredentials();
        }

        $user = Auth::user();
        $destination = $user->portalRouteName();

        if ($destination === null) {
            Auth::logout();

            return back()
                ->withErrors(['email' => 'Akun ini belum terhubung ke portal mahasiswa atau admin.'])
                ->onlyInput('email');
        }

        $request->session()->regenerate();

        return redirect()->route($destination);
    }

    private function invalidCredentials(): RedirectResponse
    {
        return back()
            ->withErrors(['email' => 'Email atau password tidak sesuai.'])
            ->onlyInput('email');
    }

    public function destroy(Request $request): RedirectResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}
