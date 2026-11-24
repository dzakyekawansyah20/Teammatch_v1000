import React, { useState, useId } from 'react';
import {
  Mail,
  Lock,
  Eye,
  EyeOff,
  ArrowRight,
  ExternalLink,
  GraduationCap,
  ShieldCheck,
  CheckCircle2,
  AlertCircle,
} from 'lucide-react';
import { useApp } from '../context/AppContext';

export const LoginView: React.FC = () => {
  const { login } = useApp();
  const emailInputId = useId();
  const passwordInputId = useId();

  const [email, setEmail] = useState('ahmad.fauzan@student.ac.id');
  const [password, setPassword] = useState('mahasiswa123');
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

  const handleSelectDemo = (role: 'student' | 'admin') => {
    setErrorMsg(null);
    setPortalNotice(null);
    if (role === 'student') {
      setEmail('ahmad.fauzan@student.ac.id');
      setPassword('mahasiswa123');
    } else {
      setEmail('admin.pjbl@kampus.ac.id');
      setPassword('admin123');
    }
  };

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
            background: 'linear-gradient(175deg, #071E56 0%, #0F3894 28%, #1D6AE5 62%, #42B3F5 88%, #67E8F9 100%)',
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
          {/* Decorative Glowing Wave Ribbons */}
          <svg
            style={{
              position: 'absolute',
              inset: 0,
              width: '100%',
              height: '100%',
              pointerEvents: 'none',
              zIndex: 1,
            }}
            viewBox="0 0 400 600"
            fill="none"
            preserveAspectRatio="none"
          >
            <path
              d="M-50 320 C100 260, 220 340, 450 180"
              stroke="rgba(255, 255, 255, 0.22)"
              strokeWidth="28"
              strokeLinecap="round"
            />
            <path
              d="M80 300 L140 270"
              stroke="rgba(255, 255, 255, 0.3)"
              strokeWidth="14"
              strokeLinecap="round"
            />
          </svg>

          {/* Decorative Floating Glass Spheres / Bubbles */}
          <div
            style={{
              position: 'absolute',
              top: '28px',
              right: '24px',
              width: '90px',
              height: '90px',
              borderRadius: '50%',
              background: 'radial-gradient(circle at 35% 35%, rgba(255, 255, 255, 0.45) 0%, rgba(255, 255, 255, 0.1) 60%, rgba(255, 255, 255, 0.02) 100%)',
              border: '1px solid rgba(255, 255, 255, 0.28)',
              backdropFilter: 'blur(3px)',
              pointerEvents: 'none',
              zIndex: 1,
            }}
          />
          <div
            style={{
              position: 'absolute',
              top: '235px',
              right: '38px',
              width: '78px',
              height: '78px',
              borderRadius: '50%',
              background: 'radial-gradient(circle at 35% 35%, rgba(255, 255, 255, 0.5) 0%, rgba(255, 255, 255, 0.12) 60%, rgba(255, 255, 255, 0.02) 100%)',
              border: '1px solid rgba(255, 255, 255, 0.32)',
              backdropFilter: 'blur(4px)',
              boxShadow: '0 8px 24px rgba(0, 0, 0, 0.1)',
              pointerEvents: 'none',
              zIndex: 1,
            }}
          />
          <div
            style={{
              position: 'absolute',
              bottom: '210px',
              left: '-24px',
              width: '100px',
              height: '100px',
              borderRadius: '50%',
              background: 'radial-gradient(circle at 35% 35%, rgba(255, 255, 255, 0.38) 0%, rgba(255, 255, 255, 0.08) 60%, rgba(255, 255, 255, 0) 100%)',
              border: '1px solid rgba(255, 255, 255, 0.22)',
              backdropFilter: 'blur(3px)',
              pointerEvents: 'none',
              zIndex: 1,
            }}
          />

          {/* Glowing Ambient Sparkles */}
          <div
            style={{
              position: 'absolute',
              top: '55px',
              left: '230px',
              width: '4px',
              height: '4px',
              borderRadius: '50%',
              backgroundColor: '#FFFFFF',
              boxShadow: '0 0 10px 3px rgba(255, 255, 255, 0.8)',
              pointerEvents: 'none',
              zIndex: 1,
            }}
          />
          <div
            style={{
              position: 'absolute',
              top: '95px',
              left: '265px',
              width: '3px',
              height: '3px',
              borderRadius: '50%',
              backgroundColor: '#FFFFFF',
              boxShadow: '0 0 8px 2px rgba(255, 255, 255, 0.7)',
              pointerEvents: 'none',
              zIndex: 1,
            }}
          />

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
                filter: 'drop-shadow(0 0 2px rgba(255, 255, 255, 0.55)) drop-shadow(0 0 10px rgba(255, 255, 255, 0.35))',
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
          <form onSubmit={handleSubmit}>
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
                  value={email}
                  onChange={(e) => {
                    setEmail(e.target.value);
                    setErrorMsg(null);
                    setPortalNotice(null);
                  }}
                  placeholder="admin.pjbl@kampus.ac.id atau nama@student.ac.id"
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
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    setErrorMsg(null);
                  }}
                  placeholder="••••••••••••"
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
