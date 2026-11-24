<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Masuk - TeamMatch</title>
    <link rel="icon" type="image/png" href="{{ asset('logon.png') }}">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        body {
            min-height: 100vh;
            width: 100%;
            background-color: #0A0F1D;
            background-image:
                linear-gradient(rgba(10, 15, 29, 0.55), rgba(10, 15, 29, 0.55)),
                url("{{ asset('bgblurlogin.webp') }}");
            background-size: cover;
            background-position: center;
            background-repeat: no-repeat;
            background-attachment: fixed;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px 16px;
            color: #0F172A;
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
            font-size: 16px;
            line-height: 1.5;
        }
        .login-split-card {
            width: 100%;
            max-width: 1000px;
            background-color: #FFFFFF;
            border-radius: 28px;
            box-shadow: 0 25px 60px -12px rgba(0, 0, 0, 0.55), 0 0 0 1px rgba(255, 255, 255, 0.15);
            display: flex;
            flex-direction: row;
            overflow: hidden;
            min-height: 620px;
            position: relative;
        }
        .login-left-panel {
            flex: 0 0 46%;
            margin: 12px;
            border-radius: 26px;
            background:
                radial-gradient(120% 45% at 70% 100%, rgba(37,99,235,.55) 0%, rgba(37,99,235,0) 70%),
                radial-gradient(50% 30% at 50% 75%, rgba(59,130,246,.25) 0%, rgba(59,130,246,0) 100%),
                linear-gradient(180deg, #061a4d 0%, #08236b 45%, #0a2f8f 80%, #0d3fb5 100%);
            position: relative;
            overflow: hidden;
            padding: 42px 34px 28px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            color: #FFFFFF;
            box-shadow: inset 0 1px 2px rgba(255, 255, 255, 0.45), 0 16px 36px rgba(7, 30, 86, 0.35);
        }
        .login-right-panel {
            flex: 0 0 54%;
            padding: 40px 44px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            position: relative;
            overflow: hidden;
        }
        .input-wrapper {
            position: relative;
        }
        .input-icon {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: #94A3B8;
            display: flex;
            align-items: center;
            pointer-events: none;
        }
        .form-input {
            width: 100%;
            height: 39px;
            padding: 0 12px 0 38px;
            border-radius: 12px;
            border: 1.5px solid #E2E8F0;
            font-size: 13.5px;
            color: #0F172A;
            background-color: #FFFFFF;
            outline: none;
            box-sizing: border-box;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
            font-family: inherit;
        }
        .form-input:focus {
            border-color: #2563EB;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12);
        }
        .form-input-password {
            padding: 0 40px 0 38px;
        }
        .btn-submit {
            width: 100%;
            height: 40px;
            padding: 0 18px;
            border-radius: 12px;
            background-color: #2563EB;
            color: #FFFFFF;
            border: none;
            font-size: 14px;
            font-weight: 700;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            cursor: pointer;
            box-shadow: 0 4px 14px rgba(37, 99, 235, 0.35);
            transition: all 0.15s ease;
            font-family: inherit;
        }
        .btn-submit:hover {
            background-color: #1D4ED8;
            transform: translateY(-1px);
        }
        .error-box {
            background-color: #FEF2F2;
            border: 1px solid #FECACA;
            border-radius: 10px;
            padding: 10px 12px;
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 14px;
            color: #991B1B;
            font-size: 12px;
            line-height: 1.4;
        }
        @keyframes floatDecor {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-6px); }
        }
        @media (prefers-reduced-motion: no-preference) {
            .panel-decor g[fill="url(#tile)"],
            .panel-decor g[stroke-width="3.5"] {
                animation: floatDecor 7s ease-in-out infinite;
            }
        }
        @media (max-width: 820px) {
            .login-split-card {
                flex-direction: column;
                max-width: 480px;
            }
            .login-left-panel {
                display: none;
            }
            .login-right-panel {
                flex: 1 1 100%;
                padding: 32px 24px;
            }
        }
    </style>
</head>
<body>
    <div class="login-split-card">
        <!-- ================= LEFT VISUAL PANEL ================= -->
        <div class="login-left-panel">
                        <!-- Decorative SVG Layer -->
            <svg class="panel-decor" style="position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none; overflow: hidden; z-index: 1;" viewBox="0 0 688 883" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
              <defs>
                <linearGradient id="rib" x1="0" y1="1" x2="1" y2="0">
                  <stop offset="0" stop-color="#fff" stop-opacity="0"/>
                  <stop offset=".5" stop-color="#fff" stop-opacity=".22"/>
                  <stop offset="1" stop-color="#fff" stop-opacity=".05"/>
                </linearGradient>
                <linearGradient id="tile" x1="0" y1="0" x2="1" y2="1">
                  <stop offset="0" stop-color="#fff" stop-opacity=".30"/>
                  <stop offset="1" stop-color="#fff" stop-opacity=".08"/>
                </linearGradient>
                <filter id="glow" x="-100%" y="-100%" width="300%" height="300%">
                  <feGaussianBlur stdDeviation="4" result="b"/>
                  <feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
                </filter>
              </defs>

              <!-- pita gelombang tengah (kiri-bawah naik ke kanan-atas) -->
              <path d="M0 500 C150 520 300 470 430 400 S620 260 688 240 L688 300 C600 320 480 420 340 480 S100 560 0 560Z" fill="url(#rib)"/>
              <!-- pita gelombang kanan-bawah -->
              <path d="M300 883 C420 840 560 800 688 700 L688 760 C580 840 450 870 380 883Z" fill="url(#rib)"/>
              <path d="M400 883 C500 860 600 820 688 770 L688 883Z" fill="url(#rib)" opacity=".7"/>

              <!-- jaringan kanan atas -->
              <g stroke="#fff" stroke-opacity=".4" stroke-width="1.2" fill="none">
                <line x1="502" y1="121" x2="594" y2="63"/>
                <line x1="594" y1="63" x2="688" y2="76"/>
                <line x1="594" y1="63" x2="587" y2="139"/>
                <line x1="502" y1="121" x2="541" y2="170"/>
              </g>
              <g fill="#bfe3ff" filter="url(#glow)">
                <circle cx="594" cy="63" r="11"/>
                <circle cx="502" cy="121" r="7"/>
              </g>

              <!-- jaringan kiri bawah -->
              <g stroke="#fff" stroke-opacity=".4" stroke-width="1.2" fill="none">
                <line x1="0" y1="735" x2="58" y2="722"/>
                <line x1="58" y1="722" x2="134" y2="786"/>
                <line x1="134" y1="786" x2="224" y2="823"/>
                <line x1="134" y1="786" x2="0" y2="800"/>
                <line x1="134" y1="786" x2="95" y2="883"/>
              </g>
              <g fill="#bfe3ff" filter="url(#glow)">
                <circle cx="58" cy="722" r="9"/>
                <circle cx="134" cy="786" r="12"/>
                <circle cx="224" cy="823" r="8"/>
              </g>

              <!-- 3 ikon kaca -->
              <g fill="url(#tile)" stroke="#fff" stroke-opacity=".45" stroke-width="1.5">
                <rect x="541" y="139" width="92" height="92" rx="22"/>  <!-- pengguna -->
                <rect x="476" y="336" width="92" height="92" rx="22"/>  <!-- kode -->
                <rect x="76"  y="384" width="92" height="92" rx="22"/>  <!-- checklist -->
              </g>
              <g stroke="#fff" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round" fill="none">
                <!-- users -->
                <circle cx="587" cy="174" r="8"/><path d="M570 206 q0-16 17-16 t17 16"/>
                <circle cx="566" cy="180" r="5"/><circle cx="608" cy="180" r="5"/>
                <!-- code -->
                <path d="M504 370 l-14 12 14 12 M548 370 l14 12 -14 12 M532 364 l-12 36"/>
                <!-- clipboard -->
                <rect x="104" y="402" width="36" height="44" rx="6"/><rect x="114" y="396" width="16" height="9" rx="3"/>
                <path d="M112 418 l4 4 7-8 M112 436 l4 4 7-8 M128 420 h6 M128 438 h6"/>
              </g>
            </svg>

            <!-- Top Content: Headline & Subheadline -->
            <div style="position: relative; z-index: 2;">
                <h1 style="font-size: 31px; font-weight: 800; line-height: 1.22; letter-spacing: -0.5px; margin: 0 0 16px 0; color: #FFFFFF; text-shadow: 0 2px 10px rgba(0, 0, 0, 0.18);">
                    Mulai Perjalanan<br>Kolaborasi Tim
                </h1>
                <p style="font-size: 13.5px; line-height: 1.6; color: rgba(255, 255, 255, 0.92); margin: 0; max-width: 320px; text-shadow: 0 1px 6px rgba(0, 0, 0, 0.15);">
                    Satu pintu masuk cerdas untuk mahasiswa. Temukan tim proyek terbaik Anda, kembangkan ide, dan capai kesuksesan bersama.
                </p>
            </div>

            <!-- Centered Logo at Bottom -->
            <div style="position: relative; z-index: 2; margin-top: 36px; display: flex; align-items: center; justify-content: center; width: 100%; padding-bottom: 8px;">
                <img src="{{ asset('logorv.png') }}" alt="TeamMatch" style="width: 100%; max-width: 220px; max-height: 220px; object-fit: contain; filter: drop-shadow(0 0 1px rgba(255,255,255,.9)) drop-shadow(0 0 3px rgba(255,255,255,.7)) drop-shadow(0 0 14px rgba(255,255,255,.35)); display: block;">
            </div>
        </div>

        <!-- ================= RIGHT FORM PANEL ================= -->
        <div class="login-right-panel">
            <!-- Subtle Ambient Blue Glow in Top-Right -->
            <div style="position: absolute; top: -50px; right: -50px; width: 260px; height: 260px; border-radius: 50%; background: radial-gradient(circle, rgba(96, 165, 250, 0.35) 0%, rgba(147, 197, 253, 0.18) 45%, transparent 75%); filter: blur(32px); pointer-events: none; z-index: 0;"></div>

            <!-- 3 Decorative Ornaments -->
            <div style="position: absolute; top: 28px; right: 34px; width: 48px; height: 48px; border-radius: 50%; background: radial-gradient(circle at 30% 30%, rgba(255, 255, 255, 0.85) 0%, rgba(191, 219, 254, 0.45) 50%, rgba(147, 197, 253, 0.15) 100%); border: 1.5px solid rgba(255, 255, 255, 0.85); box-shadow: 0 8px 20px rgba(37, 99, 235, 0.12), inset 0 2px 4px rgba(255, 255, 255, 0.6); backdrop-filter: blur(4px); pointer-events: none; z-index: 0;"></div>
            <div style="position: absolute; top: 84px; right: 88px; width: 18px; height: 18px; border-radius: 50%; background: linear-gradient(135deg, rgba(147, 197, 253, 0.7) 0%, rgba(37, 99, 235, 0.3) 100%); border: 1px solid rgba(255, 255, 255, 0.7); box-shadow: 0 4px 10px rgba(37, 99, 235, 0.1); pointer-events: none; z-index: 0;"></div>
            <div style="position: absolute; bottom: -25px; left: -25px; width: 120px; height: 120px; border-radius: 50%; background: radial-gradient(circle, rgba(191, 219, 254, 0.25) 0%, transparent 70%); filter: blur(20px); pointer-events: none; z-index: 0;"></div>

            <!-- Header Title Centered -->
            <div style="margin-bottom: 24px; text-align: center; position: relative; z-index: 1;">
                <h2 style="font-size: 26px; font-weight: 800; color: #0F172A; letter-spacing: -0.5px; margin: 0 0 6px 0; line-height: 1.25;">
                    Selamat datang kembali di TeamMatch.
                </h2>
                <p style="font-size: 13.5px; color: #64748B; margin: 0; line-height: 1.5;">
                    Masukkan email kampus Anda untuk masuk ke sistem TeamMatch.
                </p>
            </div>

            <!-- Error Alerts -->
            @if ($errors->any())
                <div class="error-box" role="alert" style="position: relative; z-index: 1;">
                    <i data-lucide="alert-circle" style="width: 16px; height: 16px; color: #DC2626; flex-shrink: 0;"></i>
                    <span>{{ $errors->first() }}</span>
                </div>
            @endif

            <!-- Form -->
            <form method="POST" action="{{ route('login') }}" style="position: relative; z-index: 1;">
                @csrf

                <!-- Email Field -->
                <div style="margin-bottom: 16px;">
                    <div style="margin-bottom: 6px;">
                        <label for="email" style="font-size: 12.5px; font-weight: 600; color: #334155;">
                            Email Kampus / NIDN
                        </label>
                    </div>
                    <div class="input-wrapper">
                        <div class="input-icon">
                            <i data-lucide="mail" style="width: 16px; height: 16px;"></i>
                        </div>
                        <input
                            id="email"
                            name="email"
                            type="text"
                            value="{{ old('email', 'admin.pjbl@kampus.ac.id') }}"
                            placeholder="admin.pjbl@kampus.ac.id atau nama@student.ac.id"
                            autocomplete="username"
                            required
                            autofocus
                            class="form-input"
                        >
                    </div>
                </div>

                <!-- Password Field -->
                <div style="margin-bottom: 14px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 6px;">
                        <label for="password" style="font-size: 12.5px; font-weight: 600; color: #334155;">
                            Kata Sandi
                        </label>
                    </div>
                    <div class="input-wrapper">
                        <div class="input-icon">
                            <i data-lucide="lock" style="width: 16px; height: 16px;"></i>
                        </div>
                        <input
                            id="password"
                            name="password"
                            type="password"
                            value="admin123"
                            placeholder="••••••••••••"
                            autocomplete="current-password"
                            required
                            class="form-input form-input-password"
                        >
                        <button
                            type="button"
                            id="togglePassword"
                            style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); background: none; border: none; cursor: pointer; color: #94A3B8; display: flex; align-items: center; padding: 2px;"
                            title="Tampilkan sandi"
                        >
                            <i id="eyeIcon" data-lucide="eye" style="width: 16px; height: 16px;"></i>
                        </button>
                    </div>
                    <div style="font-size: 11px; font-weight: 400; color: #94A3B8; margin-top: 5px; line-height: 1.5;">
                        Minimal 6 karakter kombinasi huruf dan angka.
                    </div>
                </div>

                <!-- Remember Me & Forgot Password Row -->
                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px;">
                    <label style="display: flex; align-items: center; gap: 8px; cursor: pointer; font-size: 12.5px; font-weight: 400; color: #475569; user-select: none;">
                        <input
                            type="checkbox"
                            name="remember"
                            id="remember"
                            checked
                            style="width: 15px; height: 15px; accent-color: #2563EB; border-radius: 4px; cursor: pointer;"
                        >
                        <span>Ingat saya</span>
                    </label>

                    <button
                        type="button"
                        onclick="alert('Fitur reset kata sandi telah disimulasikan. Silakan gunakan password default akun Anda.');"
                        style="background: none; border: none; color: #2563EB; font-size: 12.5px; font-weight: 600; cursor: pointer; padding: 0; font-family: inherit;"
                    >
                        Lupa sandi?
                    </button>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="btn-submit">
                    <span>Masuk ke Akun</span>
                    <i data-lucide="arrow-right" style="width: 16px; height: 16px;"></i>
                </button>
            </form>

            <!-- Footer Terms -->
            <div style="margin-top: 22px; text-align: center; font-size: 11px; font-weight: 400; color: #94A3B8; line-height: 1.5; position: relative; z-index: 1;">
                Dengan masuk, Anda menyetujui Ketentuan Layanan dan Kebijakan Privasi Portal TeamMatch Kampus.
            </div>
        </div>
    </div>

    <script>
        if (window.lucide) {
            window.lucide.createIcons();
        }
        const toggleBtn = document.getElementById('togglePassword');
        const passInput = document.getElementById('password');
        const eyeIcon = document.getElementById('eyeIcon');
        if (toggleBtn && passInput && eyeIcon) {
            toggleBtn.addEventListener('click', () => {
                const isPassword = passInput.type === 'password';
                passInput.type = isPassword ? 'text' : 'password';
                eyeIcon.setAttribute('data-lucide', isPassword ? 'eye-off' : 'eye');
                if (window.lucide) {
                    window.lucide.createIcons();
                }
            });
        }
    </script>
</body>
</html>
