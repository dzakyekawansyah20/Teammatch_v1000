import React, { useState, useId } from 'react';
import {
  Mail,
  Lock,
  Eye,
  EyeOff,
  ArrowRight,
  ExternalLink,
  GraduationCap,
  AlertCircle,
} from 'lucide-react';
import { useAdmin } from '../context/AdminContext';

export const LoginView: React.FC = () => {
  const { login } = useAdmin();
  const emailInputId = useId();
  const passwordInputId = useId();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [portalNotice, setPortalNotice] = useState<string | null>(null);

  // Real-time role detection based on email input
  const detectedRole = (() => {
    const trimmed = email.trim().toLowerCase();
    if (
      trimmed.includes('student') ||
      trimmed.endsWith('@student.ac.id') ||
      /^\d{8,12}/.test(trimmed)
    ) {
      return 'student';
    }
    if (
      trimmed.includes('admin') ||
      trimmed.includes('dosen') ||
      trimmed.includes('koordinator') ||
      trimmed.endsWith('@kampus.ac.id')
    ) {
      return 'admin';
    }
    return 'unknown';
  })();

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);
    setPortalNotice(null);

    if (!email.trim()) {
      setErrorMsg('Silakan masukkan alamat email kampus.');
      return;
    }
    if (!password) {
      setErrorMsg('Silakan masukkan kata sandi.');
      return;
    }

    // Role detection notification for student attempting admin portal
    if (detectedRole === 'student') {
      setPortalNotice(
        'Email ini terdeteksi sebagai Akun Mahasiswa. Anda berada di Portal Admin (Port 5174). Anda dapat beralih ke Portal Mahasiswa di Port 5173, atau klik lanjut demo di sini.'
      );
      return;
    }

    const res = login(email, password);
    if (!res.success) {
      setErrorMsg(res.message || 'Gagal masuk ke akun.');
    }
  };

  const handleForceLogin = () => {
    // Allows proceeding in demo mode even if flagged
    const res = login(email, password);
    if (!res.success) {
      setErrorMsg(res.message || 'Gagal masuk ke akun.');
    }
  };

  return (
    <div
      style={{
        minHeight: '100vh',
        width: '100%',
        backgroundColor: '#0A0F1D',
        backgroundImage: 'linear-gradient(rgba(10, 15, 29, 0.55), rgba(10, 15, 29, 0.55)), url("/bgblurlogin.webp")',
        backgroundSize: 'cover',
        backgroundPosition: 'center',
        backgroundRepeat: 'no-repeat',
        backgroundAttachment: 'fixed',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px 16px',
        boxSizing: 'border-box',
        fontFamily: 'Inter, system-ui, -apple-system, sans-serif',
      }}
    >
      {/* Outer Floating Split Card */}
      <div
        style={{
          width: '100%',
          maxWidth: '1000px',
          backgroundColor: '#FFFFFF',
          borderRadius: '28px',
          boxShadow: '0 25px 60px -12px rgba(0, 0, 0, 0.55), 0 0 0 1px rgba(255, 255, 255, 0.15)',
          display: 'flex',
          flexDirection: 'row',
          overflow: 'hidden',
          minHeight: '620px',
          position: 'relative',
        }}
        className="login-split-card"
      >
        {/* ================= LEFT VISUAL PANEL (MATCHING REFERENCE DESIGN) ================= */}
        <div
          style={{
            flex: '0 0 46%',
            margin: '12px',
            borderRadius: '26px',
            background:
              'radial-gradient(120% 45% at 70% 100%, rgba(37,99,235,.55) 0%, rgba(37,99,235,0) 70%), ' +
              'radial-gradient(50% 30% at 50% 75%, rgba(59,130,246,.25) 0%, rgba(59,130,246,0) 100%), ' +
              'linear-gradient(180deg, #061a4d 0%, #08236b 45%, #0a2f8f 80%, #0d3fb5 100%)',
            position: 'relative',
            overflow: 'hidden',
            padding: '42px 34px 28px',
            display: 'flex',
            flexDirection: 'column',
            justifyContent: 'space-between',
            color: '#FFFFFF',
            boxShadow: 'inset 0 1px 2px rgba(255, 255, 255, 0.45), 0 16px 36px rgba(7, 30, 86, 0.35)',
          }}
          className="login-left-panel"
        >
                    {/* Decorative SVG Layer */}
          <svg
            className="panel-decor"
            style={{
              position: 'absolute',
              inset: 0,
              width: '100%',
              height: '100%',
              pointerEvents: 'none',
              overflow: 'hidden',
              zIndex: 1,
            }}
            viewBox="0 0 688 883"
            preserveAspectRatio="xMidYMid slice"
            aria-hidden="true"
          >
            <defs>
              <linearGradient id="rib" x1="0" y1="1" x2="1" y2="0">
                <stop offset="0" stopColor="#fff" stopOpacity="0" />
                <stop offset=".5" stopColor="#fff" stopOpacity=".22" />
                <stop offset="1" stopColor="#fff" stopOpacity=".05" />
              </linearGradient>
              <linearGradient id="tile" x1="0" y1="0" x2="1" y2="1">
                <stop offset="0" stopColor="#fff" stopOpacity=".30" />
                <stop offset="1" stopColor="#fff" stopOpacity=".08" />
              </linearGradient>
              <filter id="glow" x="-100%" y="-100%" width="300%" height="300%">
                <feGaussianBlur stdDeviation="4" result="b" />
                <feMerge>
                  <feMergeNode in="b" />
                  <feMergeNode in="SourceGraphic" />
                </feMerge>
              </filter>
            </defs>

            {/* pita gelombang tengah (kiri-bawah naik ke kanan-atas) */}
            <path
              d="M0 500 C150 520 300 470 430 400 S620 260 688 240 L688 300 C600 320 480 420 340 480 S100 560 0 560Z"
              fill="url(#rib)"
            />
            {/* pita gelombang kanan-bawah */}
            <path
              d="M300 883 C420 840 560 800 688 700 L688 760 C580 840 450 870 380 883Z"
              fill="url(#rib)"
            />
            <path
              d="M400 883 C500 860 600 820 688 770 L688 883Z"
              fill="url(#rib)"
              opacity=".7"
            />

            {/* jaringan kanan atas */}
            <g stroke="#fff" strokeOpacity=".4" strokeWidth="1.2" fill="none">
              <line x1="502" y1="121" x2="594" y2="63" />
              <line x1="594" y1="63" x2="688" y2="76" />
              <line x1="594" y1="63" x2="587" y2="139" />
              <line x1="502" y1="121" x2="541" y2="170" />
            </g>
            <g fill="#bfe3ff" filter="url(#glow)">
              <circle cx="594" cy="63" r="11" />
              <circle cx="502" cy="121" r="7" />
            </g>

            {/* jaringan kiri bawah */}
            <g stroke="#fff" strokeOpacity=".4" strokeWidth="1.2" fill="none">
              <line x1="0" y1="735" x2="58" y2="722" />
              <line x1="58" y1="722" x2="134" y2="786" />
              <line x1="134" y1="786" x2="224" y2="823" />
              <line x1="134" y1="786" x2="0" y2="800" />
              <line x1="134" y1="786" x2="95" y2="883" />
            </g>
            <g fill="#bfe3ff" filter="url(#glow)">
              <circle cx="58" cy="722" r="9" />
              <circle cx="134" cy="786" r="12" />
              <circle cx="224" cy="823" r="8" />
            </g>

            {/* 3 ikon kaca */}
            <g fill="url(#tile)" stroke="#fff" strokeOpacity=".45" strokeWidth="1.5">
              <rect x="541" y="139" width="92" height="92" rx="22" />
              <rect x="476" y="336" width="92" height="92" rx="22" />
              <rect x="76" y="384" width="92" height="92" rx="22" />
            </g>
            <g stroke="#fff" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round" fill="none">
              {/* users */}
              <circle cx="587" cy="174" r="8" />
              <path d="M570 206 q0-16 17-16 t17 16" />
              <circle cx="566" cy="180" r="5" />
              <circle cx="608" cy="180" r="5" />
              {/* code */}
              <path d="M504 370 l-14 12 14 12 M548 370 l14 12 -14 12 M532 364 l-12 36" />
              {/* clipboard */}
              <rect x="104" y="402" width="36" height="44" rx="6" />
              <rect x="114" y="396" width="16" height="9" rx="3" />
              <path d="M112 418 l4 4 7-8 M112 436 l4 4 7-8 M128 420 h6 M128 438 h6" />
            </g>
          </svg>

          {/* Top Content: Headline & Subheadline (1:1 Reference Text) */}
          <div style={{ position: 'relative', zIndex: 2 }}>
            <h1
              style={{
                fontSize: '31px',
                fontWeight: 800,
                lineHeight: 1.22,
                letterSpacing: '-0.5px',
                margin: '0 0 16px 0',
                color: '#FFFFFF',
                textShadow: '0 2px 10px rgba(0, 0, 0, 0.18)',
              }}
            >
              Mulai Perjalanan<br />Kolaborasi Tim
            </h1>

            <p
              style={{
                fontSize: '13.5px',
                lineHeight: 1.6,
                color: 'rgba(255, 255, 255, 0.92)',
                margin: 0,
                maxWidth: '320px',
                textShadow: '0 1px 6px rgba(0, 0, 0, 0.15)',
              }}
            >
              Satu pintu masuk cerdas untuk mahasiswa. Temukan tim proyek terbaik Anda, kembangkan ide, dan capai kesuksesan bersama.
            </p>
          </div>

          {/* Illustration / Logo Image (Centered at Bottom like reference) */}
          <div
            style={{
              position: 'relative',
              zIndex: 2,
              marginTop: '36px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: '100%',
              paddingBottom: '8px',
            }}
          >
            <img
              src="/logorv.png"
              alt="TeamMatch"
              style={{
                width: '100%',
                maxWidth: '220px',
                maxHeight: '220px',
                objectFit: 'contain',
                filter: 'drop-shadow(0 0 1px rgba(255,255,255,.9)) drop-shadow(0 0 3px rgba(255,255,255,.7)) drop-shadow(0 0 14px rgba(255,255,255,.35))',
                display: 'block',
              }}
            />
          </div>
        </div>

        {/* ================= RIGHT FORM PANEL ================= */}
        <div
          style={{
            flex: '0 0 54%',
            padding: '40px 44px',
            display: 'flex',
            flexDirection: 'column',
            justifyContent: 'center',
            boxSizing: 'border-box',
            position: 'relative',
            overflow: 'hidden',
          }}
          className="login-right-panel"
        >
          {/* Subtle Ambient Blue Radial Glow in Top-Right (Reference Image Style) */}
          <div
            style={{
              position: 'absolute',
              top: '-50px',
              right: '-50px',
              width: '260px',
              height: '260px',
              borderRadius: '50%',
              background: 'radial-gradient(circle, rgba(96, 165, 250, 0.35) 0%, rgba(147, 197, 253, 0.18) 45%, transparent 75%)',
              filter: 'blur(32px)',
              pointerEvents: 'none',
              zIndex: 0,
            }}
          />

          {/* 3 Tasteful Decorative Elements / Ornaments to make it vibrant */}
          {/* 1. Soft Glass Bubble near top-right corner */}
          <div
            style={{
              position: 'absolute',
              top: '28px',
              right: '34px',
              width: '48px',
              height: '48px',
              borderRadius: '50%',
              background: 'radial-gradient(circle at 30% 30%, rgba(255, 255, 255, 0.85) 0%, rgba(191, 219, 254, 0.45) 50%, rgba(147, 197, 253, 0.15) 100%)',
              border: '1.5px solid rgba(255, 255, 255, 0.85)',
              boxShadow: '0 8px 20px rgba(37, 99, 235, 0.12), inset 0 2px 4px rgba(255, 255, 255, 0.6)',
              backdropFilter: 'blur(4px)',
              pointerEvents: 'none',
              zIndex: 0,
            }}
          />

          {/* 2. Tiny Floating Accent Orb */}
          <div
            style={{
              position: 'absolute',
              top: '84px',
              right: '88px',
              width: '18px',
              height: '18px',
              borderRadius: '50%',
              background: 'linear-gradient(135deg, rgba(147, 197, 253, 0.7) 0%, rgba(37, 99, 235, 0.3) 100%)',
              border: '1px solid rgba(255, 255, 255, 0.7)',
              boxShadow: '0 4px 10px rgba(37, 99, 235, 0.1)',
              pointerEvents: 'none',
              zIndex: 0,
            }}
          />

          {/* 3. Subtle Soft Blue Accent on Bottom-Left */}
          <div
            style={{
              position: 'absolute',
              bottom: '-25px',
              left: '-25px',
              width: '120px',
              height: '120px',
              borderRadius: '50%',
              background: 'radial-gradient(circle, rgba(191, 219, 254, 0.25) 0%, transparent 70%)',
              filter: 'blur(20px)',
              pointerEvents: 'none',
              zIndex: 0,
            }}
          />

          {/* Header Title */}
          <div style={{ marginBottom: '24px', textAlign: 'center', position: 'relative', zIndex: 1 }}>
            <h2
              style={{
                fontSize: '26px',
                fontWeight: 800,
                color: '#0F172A',
                letterSpacing: '-0.5px',
                margin: '0 0 6px 0',
              }}
            >
              Selamat datang kembali di TeamMatch.
            </h2>
            <p
              style={{
                fontSize: '13.5px',
                color: '#64748B',
                margin: 0,
              }}
            >
              Masukkan email kampus Anda untuk masuk ke sistem TeamMatch.
            </p>
          </div>

          {/* Form */}
          <form onSubmit={handleSubmit} autoComplete="off">
            {/* Email Field */}
            <div style={{ marginBottom: '16px' }}>
              <div
                style={{
                  marginBottom: '6px',
                }}
              >
                <label
                  htmlFor={emailInputId}
                  style={{
                    fontSize: '12.5px',
                    fontWeight: 600,
                    color: '#334155',
                  }}
                >
                  Email Kampus / NIDN
                </label>
              </div>

              <div style={{ position: 'relative' }}>
                <div
                  style={{
                    position: 'absolute',
                    left: '12px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    color: '#94A3B8',
                    display: 'flex',
                    alignItems: 'center',
                  }}
                >
                  <Mail size={16} />
                </div>
                <input
                  id={emailInputId}
                  type="text"
                  autoComplete="off"
                  value={email}
                  onChange={(e) => {
                    setEmail(e.target.value);
                    setErrorMsg(null);
                    setPortalNotice(null);
                  }}
                  placeholder="admin@kampus.ac.id"
                  style={{
                    width: '100%',
                    padding: '11px 12px 11px 38px',
                    borderRadius: '12px',
                    border: '1.5px solid #E2E8F0',
                    fontSize: '13.5px',
                    color: '#0F172A',
                    backgroundColor: '#FFFFFF',
                    outline: 'none',
                    boxSizing: 'border-box',
                    transition: 'border-color 0.15s ease, box-shadow 0.15s ease',
                  }}
                  onFocus={(e) => {
                    e.currentTarget.style.borderColor = '#2563EB';
                    e.currentTarget.style.boxShadow = '0 0 0 3px rgba(37, 99, 235, 0.12)';
                  }}
                  onBlur={(e) => {
                    e.currentTarget.style.borderColor = '#E2E8F0';
                    e.currentTarget.style.boxShadow = 'none';
                  }}
                />
              </div>
            </div>

            {/* Password Field */}
            <div style={{ marginBottom: '14px' }}>
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  marginBottom: '6px',
                }}
              >
                <label
                  htmlFor={passwordInputId}
                  style={{
                    fontSize: '12.5px',
                    fontWeight: 600,
                    color: '#334155',
                  }}
                >
                  Kata Sandi
                </label>
              </div>

              <div style={{ position: 'relative' }}>
                <div
                  style={{
                    position: 'absolute',
                    left: '12px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    color: '#94A3B8',
                    display: 'flex',
                    alignItems: 'center',
                  }}
                >
                  <Lock size={16} />
                </div>
                <input
                  id={passwordInputId}
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="new-password"
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    setErrorMsg(null);
                  }}
                  placeholder="Masukkan password"
                  style={{
                    width: '100%',
                    padding: '11px 40px 11px 38px',
                    borderRadius: '12px',
                    border: '1.5px solid #E2E8F0',
                    fontSize: '13.5px',
                    color: '#0F172A',
                    backgroundColor: '#FFFFFF',
                    outline: 'none',
                    boxSizing: 'border-box',
                    transition: 'border-color 0.15s ease, box-shadow 0.15s ease',
                  }}
                  onFocus={(e) => {
                    e.currentTarget.style.borderColor = '#2563EB';
                    e.currentTarget.style.boxShadow = '0 0 0 3px rgba(37, 99, 235, 0.12)';
                  }}
                  onBlur={(e) => {
                    e.currentTarget.style.borderColor = '#E2E8F0';
                    e.currentTarget.style.boxShadow = 'none';
                  }}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  style={{
                    position: 'absolute',
                    right: '12px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    background: 'none',
                    border: 'none',
                    cursor: 'pointer',
                    color: '#94A3B8',
                    display: 'flex',
                    alignItems: 'center',
                    padding: '2px',
                  }}
                  title={showPassword ? 'Sembunyikan sandi' : 'Tampilkan sandi'}
                >
                  {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
              <div style={{ fontSize: '11px', color: '#94A3B8', marginTop: '5px' }}>
                Minimal 6 karakter kombinasi huruf dan angka.
              </div>
            </div>

            {/* Remember Me & Forgot Password Row */}
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                marginBottom: '18px',
              }}
            >
              <label
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                  cursor: 'pointer',
                  fontSize: '12.5px',
                  color: '#475569',
                  userSelect: 'none',
                }}
              >
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                  style={{
                    width: '15px',
                    height: '15px',
                    accentColor: '#2563EB',
                    borderRadius: '4px',
                    cursor: 'pointer',
                  }}
                />
                <span>Ingat saya</span>
              </label>

              <button
                type="button"
                onClick={() => alert('Fitur reset kata sandi telah disimulasikan. Silakan gunakan kredensial demo default.')}
                style={{
                  background: 'none',
                  border: 'none',
                  color: '#2563EB',
                  fontSize: '12.5px',
                  fontWeight: 600,
                  cursor: 'pointer',
                  padding: 0,
                }}
              >
                Lupa sandi?
              </button>
            </div>

            {/* Error Message */}
            {errorMsg && (
              <div
                style={{
                  backgroundColor: '#FEF2F2',
                  border: '1px solid #FECACA',
                  borderRadius: '10px',
                  padding: '10px 12px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                  marginBottom: '14px',
                  color: '#991B1B',
                  fontSize: '12px',
                  lineHeight: 1.4,
                }}
              >
                <AlertCircle size={16} color="#DC2626" style={{ flexShrink: 0 }} />
                <span>{errorMsg}</span>
              </div>
            )}

            {/* Portal Redirection Notice (If student email entered in admin app) */}
            {portalNotice && (
              <div
                style={{
                  backgroundColor: '#EFF6FF',
                  border: '1px solid #BFDBFE',
                  borderRadius: '12px',
                  padding: '12px 14px',
                  marginBottom: '16px',
                  color: '#1E40AF',
                  fontSize: '12px',
                  lineHeight: 1.45,
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '8px' }}>
                  <GraduationCap size={16} color="#2563EB" />
                  <strong>Terdeteksi Akun Mahasiswa</strong>
                </div>
                <div style={{ marginBottom: '10px' }}>{portalNotice}</div>
                <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                  <a
                    href="http://localhost:5173"
                    target="_blank"
                    rel="noreferrer"
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '5px',
                      backgroundColor: '#2563EB',
                      color: '#FFFFFF',
                      padding: '6px 12px',
                      borderRadius: '8px',
                      fontSize: '11.5px',
                      fontWeight: 700,
                      textDecoration: 'none',
                    }}
                  >
                    <span>Buka Web Mahasiswa (Port 5173)</span>
                    <ExternalLink size={13} />
                  </a>
                  <button
                    type="button"
                    onClick={handleForceLogin}
                    style={{
                      backgroundColor: '#FFFFFF',
                      border: '1px solid #CBD5E1',
                      color: '#334155',
                      padding: '6px 12px',
                      borderRadius: '8px',
                      fontSize: '11.5px',
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    Tetap Lanjut Demo di Sini
                  </button>
                </div>
              </div>
            )}

            {/* Main Submit Button (1:1 Reference Blue Button) */}
            <button
              type="submit"
              style={{
                width: '100%',
                padding: '12px 18px',
                borderRadius: '12px',
                backgroundColor: '#2563EB',
                color: '#FFFFFF',
                border: 'none',
                fontSize: '14px',
                fontWeight: 700,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                gap: '8px',
                cursor: 'pointer',
                boxShadow: '0 4px 14px rgba(37, 99, 235, 0.35)',
                transition: 'all 0.15s ease',
              }}
              onMouseEnter={(e) => {
                e.currentTarget.style.backgroundColor = '#1D4ED8';
                e.currentTarget.style.transform = 'translateY(-1px)';
              }}
              onMouseLeave={(e) => {
                e.currentTarget.style.backgroundColor = '#2563EB';
                e.currentTarget.style.transform = 'none';
              }}
            >
              <span>Masuk ke Akun</span>
              <ArrowRight size={16} />
            </button>
          </form>

          {/* Footer Terms */}
          <div
            style={{
              marginTop: '22px',
              textAlign: 'center',
              fontSize: '11px',
              color: '#94A3B8',
              lineHeight: 1.5,
            }}
          >
            Dengan masuk, Anda menyetujui Ketentuan Layanan dan Kebijakan Privasi Portal TeamMatch Kampus.
          </div>
        </div>
      </div>
    </div>
  );
};
