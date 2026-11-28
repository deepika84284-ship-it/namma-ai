import React, { useEffect, useState } from 'react';
import { Check, ShieldCheck } from 'lucide-react';
import {
  StatusBar,
  RobotMascot,
  VillageFooter,
  GoogleLogo,
} from '../components/SharedUI';

/* 1. Splash Screen */
export function SplashScreen({ onNavigate }) {
  return (
    <div
      className="flex-1 flex flex-col justify-between text-white text-center relative overflow-hidden"
      style={{
        background:
          'linear-gradient(180deg, #38bdf8 0%, #bae6fd 38%, #86efac 70%, #15803d 100%)',
      }}
    >
      <StatusBar light />
      <div className="px-5 pt-6 flex flex-col items-center">
        <div className="animate-float-slow bg-white/25 backdrop-blur-sm p-4 rounded-[30px] border border-white/45 mb-3.5 shadow-lg">
          <RobotMascot size={96} />
        </div>
        <h1 className="text-[28px] font-extrabold tracking-tight drop-shadow-sm">
          Namma AI
        </h1>
        <p className="text-[13px] font-semibold mt-0.5 opacity-95">
          Your Rural AI Assistant
        </p>
        <div className="mt-2.5 text-[11px] font-bold bg-white/20 px-3.5 py-1 rounded-full">
          — Ask • Learn • Grow —
        </div>
      </div>

      <button
        type="button"
        onClick={() => onNavigate(2)}
        className="pb-7 pt-3 flex flex-col items-center cursor-pointer group"
      >
        <div className="w-7 h-7 rounded-full border-[3px] border-white/30 border-t-white animate-spin mb-1.5" />
        <span className="text-[11px] font-bold group-hover:underline">
          Tap to Start
        </span>
      </button>
    </div>
  );
}

/* 2. Language Selection Screen */
export function LanguageScreen({ lang, setLang, onNavigate }) {
  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #8ad8ff 0%, #e1f3ff 42%, #f8fffb 100%)',
      }}
    >
      <StatusBar />
      <div className="px-5 pt-5 text-center">
        <h2 className="text-[21px] font-extrabold leading-tight text-[#0f2419]">
          Welcome to
          <br />
          Namma AI
        </h2>
        <p className="text-[12px] text-[#557061] mt-1.5">Choose your language</p>

        <div className="grid grid-cols-2 gap-3.5 my-5">
          <button
            type="button"
            onClick={() => setLang('ta')}
            className={`relative rounded-[20px] p-5 text-center border-2 transition cursor-pointer ${
              lang === 'ta'
                ? 'border-[#16a34a] bg-gradient-to-b from-[#f0fdf4] to-white shadow-md'
                : 'border-[#d7ede0] bg-white'
            }`}
          >
            {lang === 'ta' && (
              <span className="absolute -top-2 -right-2 w-5.5 h-5.5 rounded-full bg-[#16a34a] text-white grid place-items-center shadow">
                <Check className="w-3.5 h-3.5 stroke-[3]" />
              </span>
            )}
            <div className="text-[30px] font-extrabold text-[#15803d]">அ</div>
            <div className="text-[13.5px] font-bold mt-1.5 text-[#0f2419]">
              தமிழ்
            </div>
            <div className="text-[10.5px] text-[#859e8f]">(Tamil)</div>
          </button>

          <button
            type="button"
            onClick={() => setLang('en')}
            className={`relative rounded-[20px] p-5 text-center border-2 transition cursor-pointer ${
              lang === 'en'
                ? 'border-[#16a34a] bg-gradient-to-b from-[#f0fdf4] to-white shadow-md'
                : 'border-[#d7ede0] bg-white'
            }`}
          >
            {lang === 'en' && (
              <span className="absolute -top-2 -right-2 w-5.5 h-5.5 rounded-full bg-[#16a34a] text-white grid place-items-center shadow">
                <Check className="w-3.5 h-3.5 stroke-[3]" />
              </span>
            )}
            <div className="w-8.5 h-8.5 mx-auto mt-1 mb-1.5 rounded-full bg-[#e0f2fe] grid place-items-center text-[#0284c7] font-extrabold text-[13px]">
              EN
            </div>
            <div className="text-[13.5px] font-bold text-[#0f2419]">
              English
            </div>
            <div className="text-[10.5px] text-[#859e8f]">(English)</div>
          </button>
        </div>
      </div>

      <div className="mt-auto">
        <VillageFooter />
        <div className="bg-[#15803d] px-4.5 pt-2 pb-5">
          <button
            type="button"
            onClick={() => onNavigate(3)}
            className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#16a34a] text-white text-[13.5px] font-bold shadow-lg cursor-pointer hover:brightness-105 transition"
          >
            {lang === 'ta' ? 'தொடரவும் (Continue) →' : 'Continue →'}
          </button>
        </div>
      </div>
    </div>
  );
}

/* 3. Login / Signup Screen */
export function LoginScreen({ lang, email, setEmail, onNavigate }) {
  return (
    <div
      className="flex-1 flex flex-col overflow-y-auto no-scrollbar"
      style={{
        background:
          'linear-gradient(180deg, #8ad8ff 0%, #e1f3ff 42%, #f8fffb 100%)',
      }}
    >
      <StatusBar />
      <div className="px-4.5 py-2 flex-1 flex flex-col">
        <h2 className="text-[21px] font-extrabold text-[#0f2419]">
          {lang === 'ta' ? 'நல்வரவு!' : 'Welcome Back!'}
        </h2>
        <p className="text-[12px] text-[#557061] mb-3">Login to continue</p>

        <div className="mb-3.5 rounded-[20px] overflow-hidden border-[1.5px] border-white/85 shadow-lg bg-[#dcfce7]">
          <img
            src="/images/farmer-login.png"
            alt="Tamil farmer with Namma AI robot mascot"
            className="w-full h-[174px] object-cover"
          />
        </div>

        <button
          type="button"
          onClick={() => onNavigate(5)}
          className="w-full bg-white rounded-2xl py-3 px-4 border border-[#e4f1e9] shadow-sm flex items-center justify-center gap-2.5 text-[13px] font-bold text-[#0f2419] hover:bg-[#f8fffb] transition cursor-pointer mb-2.5"
        >
          <GoogleLogo />
          <span>Login using Google</span>
        </button>

        <div className="text-center text-[10.5px] text-[#859e8f] mb-2.5">
          — or —
        </div>

        <div className="bg-white rounded-2xl px-3.5 py-2.5 border border-[#e4f1e9] shadow-sm flex items-center gap-2 mb-3">
          <span className="font-bold text-[#16a34a] text-sm">@</span>
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="deepika@gmail.com"
            className="w-full text-[12.5px] font-semibold text-[#0f2419] outline-none bg-transparent"
          />
        </div>

        <button
          type="button"
          onClick={() => onNavigate(4)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer hover:brightness-105 transition"
        >
          Send OTP to Email
        </button>

        <div className="text-center text-[12px] text-[#557061] mt-3.5 pb-2">
          New User?{' '}
          <button
            type="button"
            onClick={() => onNavigate(4)}
            className="font-bold text-[#15803d] hover:underline cursor-pointer"
          >
            Sign Up
          </button>
        </div>
      </div>
    </div>
  );
}

/* 4. OTP Verification Screen */
export function OtpScreen({ email, otp, setOtp, onNavigate }) {
  const [seconds, setSeconds] = useState(59);

  useEffect(() => {
    const id = setInterval(() => {
      setSeconds((s) => (s > 0 ? s - 1 : 0));
    }, 1000);
    return () => clearInterval(id);
  }, []);

  const handleBoxChange = (idx, val) => {
    const clean = val.replace(/\D/g, '').slice(-1);
    const next = [...otp];
    next[idx] = clean;
    setOtp(next);
  };

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #8ad8ff 0%, #e1f3ff 42%, #f8fffb 100%)',
      }}
    >
      <StatusBar />
      <div className="px-5 pt-4 text-center flex-1 flex flex-col">
        <div className="inline-flex flex-col items-center mx-auto bg-white px-7 pt-3.5 pb-1.5 rounded-[22px] border border-[#ccead7] shadow-sm">
          <div className="w-10.5 h-10.5 rounded-[14px] bg-gradient-to-br from-[#22c55e] to-[#15803d] text-white grid place-items-center mb-1.5 shadow">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <RobotMascot size={74} />
        </div>

        <h2 className="text-[17px] font-extrabold text-[#0f2419] mt-3.5">
          Verify OTP
        </h2>
        <p className="text-[12px] text-[#557061] mt-1 leading-relaxed">
          Enter the 6 digit code sent
          <br />
          to <span className="font-semibold text-[#0f2419]">{email || 'deepika@gmail.com'}</span>
        </p>

        <div className="flex gap-2 justify-center my-4">
          {otp.map((digit, i) => (
            <input
              key={i}
              type="text"
              inputMode="numeric"
              maxLength={1}
              value={digit}
              placeholder="•"
              onChange={(e) => handleBoxChange(i, e.target.value)}
              className={`w-10 h-12 rounded-xl border-[1.5px] text-center font-extrabold text-[17px] outline-none transition ${
                digit
                  ? 'border-[#16a34a] bg-[#f0fdf4] text-[#0b5328]'
                  : 'border-[#cde5d6] bg-white text-[#0f2419]'
              }`}
            />
          ))}
        </div>

        <p className="text-[12px] text-[#557061] mb-4">
          Resend OTP{' '}
          <button
            type="button"
            onClick={() => setSeconds(59)}
            className="font-bold text-[#15803d] cursor-pointer"
          >
            (00:{String(seconds).padStart(2, '0')})
          </button>
        </p>

        <button
          type="button"
          onClick={() => onNavigate(5)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer hover:brightness-105 transition"
        >
          Verify Now
        </button>
      </div>
    </div>
  );
}
