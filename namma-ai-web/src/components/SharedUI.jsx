import React from 'react';
import { ChevronLeft, Home, History, User, Wifi, Signal } from 'lucide-react';

export function RobotMascot({ size = 88, className = '' }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 130 130"
      fill="none"
      className={className}
    >
      <circle cx="65" cy="12" r="6" fill="#22c55e" />
      <rect x="62.5" y="17" width="5" height="9" rx="2.5" fill="#94a3b8" />
      <rect
        x="30"
        y="25"
        width="70"
        height="48"
        rx="23"
        fill="#fff"
        stroke="#a7f3d0"
        strokeWidth="2.5"
      />
      <rect x="39" y="35" width="52" height="27" rx="13" fill="#064e3b" />
      <ellipse cx="52" cy="48" rx="5" ry="5.5" fill="#4ade80" />
      <circle cx="50.5" cy="46" r="1.8" fill="#fff" />
      <ellipse cx="78" cy="48" rx="5" ry="5.5" fill="#4ade80" />
      <circle cx="76.5" cy="46" r="1.8" fill="#fff" />
      <path
        d="M58 57 Q65 62 72 57"
        stroke="#34d399"
        strokeWidth="2.5"
        strokeLinecap="round"
      />
      <rect x="21" y="41" width="9" height="17" rx="4.5" fill="#16a34a" />
      <rect x="100" y="41" width="9" height="17" rx="4.5" fill="#16a34a" />
      <rect
        x="39"
        y="76"
        width="52"
        height="36"
        rx="17"
        fill="#fff"
        stroke="#a7f3d0"
        strokeWidth="2.5"
      />
      <circle
        cx="65"
        cy="94"
        r="9.5"
        fill="#dcfce7"
        stroke="#16a34a"
        strokeWidth="2.5"
      />
      <circle cx="65" cy="94" r="4" fill="#22c55e" />
      <rect
        x="17"
        y="73"
        width="14"
        height="23"
        rx="7"
        transform="rotate(-18 17 73)"
        fill="#f0fdf4"
        stroke="#16a34a"
        strokeWidth="2"
      />
      <rect
        x="97"
        y="78"
        width="14"
        height="23"
        rx="7"
        transform="rotate(14 97 78)"
        fill="#f0fdf4"
        stroke="#16a34a"
        strokeWidth="2"
      />
    </svg>
  );
}

export function VillageFooter({ className = '' }) {
  return (
    <svg
      viewBox="0 0 320 76"
      className={`w-full block shrink-0 ${className}`}
      preserveAspectRatio="none"
    >
      <path d="M0 38 Q75 14 160 36 T320 28 L320 76 L0 76 Z" fill="#bbf7d0" />
      <path d="M0 48 Q95 26 195 44 T320 38 L320 76 L0 76 Z" fill="#4ade80" />
      <path d="M0 58 Q140 46 320 54 L320 76 L0 76 Z" fill="#15803d" />
      <circle cx="34" cy="40" r="11" fill="#16a34a" />
      <circle cx="48" cy="42" r="9" fill="#15803d" />
      <rect x="39" y="47" width="4" height="10" fill="#78350f" />
      <rect x="210" y="36" width="32" height="21" rx="2" fill="#fffbeb" />
      <polygon points="205,36 226,21 247,36" fill="#ea580c" />
      <rect x="222" y="45" width="7" height="12" fill="#78350f" />
      <rect x="252" y="41" width="24" height="16" rx="2" fill="#fffbeb" />
      <polygon points="248,41 264,29 280,41" fill="#f97316" />
      <circle cx="294" cy="40" r="10" fill="#15803d" />
    </svg>
  );
}

export function StatusBar({ light = false }) {
  return (
    <div
      className={`h-9 px-5 pt-2.5 pb-1 flex items-center justify-between text-[11.5px] font-bold shrink-0 z-20 ${
        light ? 'text-white' : 'text-[#0f2419]'
      }`}
    >
      <span>9:41</span>
      <div className="flex items-center gap-1.5">
        <Signal className="w-3.5 h-3.5" />
        <Wifi className="w-3.5 h-3.5" />
        <span className="text-[10px] font-extrabold px-1 py-0.2 rounded border border-current/40 leading-tight">
          100
        </span>
      </div>
    </div>
  );
}

export function ScreenHeader({ title, onBack, right }) {
  return (
    <div className="px-4 py-2 flex items-center justify-between shrink-0">
      <div className="flex items-center gap-2.5">
        {onBack && (
          <button
            type="button"
            onClick={onBack}
            className="w-8 h-8 rounded-[10px] bg-white border border-[#e4f1e9] grid place-items-center text-[#15803d] hover:bg-[#f0fdf4] transition cursor-pointer"
          >
            <ChevronLeft className="w-4 h-4 stroke-[2.6]" />
          </button>
        )}
        <h2 className="text-[15.5px] font-extrabold text-[#0f2419] tracking-tight">
          {title}
        </h2>
      </div>
      {right}
    </div>
  );
}

export function BottomTabBar({ active, lang, onNavigate }) {
  const tabs = [
    { id: 'home', screen: 5, label: lang === 'ta' ? 'முகப்பு' : 'Home', Icon: Home },
    { id: 'history', screen: 14, label: lang === 'ta' ? 'வரலாறு' : 'History', Icon: History },
    { id: 'profile', screen: 19, label: lang === 'ta' ? 'சுயவிவரம்' : 'Profile', Icon: User },
  ];

  return (
    <div className="h-[60px] bg-white border-t border-[#e4f1e9] flex items-center justify-around shrink-0 px-2 pb-1">
      {tabs.map(({ id, screen, label, Icon }) => {
        const isActive = active === id;
        return (
          <button
            key={id}
            type="button"
            onClick={() => onNavigate(screen)}
            className={`flex flex-col items-center gap-0.5 px-4 py-1 rounded-xl text-[10.5px] font-bold transition cursor-pointer ${
              isActive
                ? 'text-[#16a34a] bg-[#effdf4]'
                : 'text-[#859e8f] hover:text-[#15803d]'
            }`}
          >
            <Icon className="w-[18px] h-[18px]" strokeWidth={isActive ? 2.4 : 2} />
            <span>{label}</span>
          </button>
        );
      })}
    </div>
  );
}

export function GoogleLogo() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24">
      <path
        fill="#EA4335"
        d="M12 5c1.6 0 3 .6 4.1 1.6l3.1-3.1C17.3 1.7 14.8 1 12 1 7.4 1 3.5 3.6 1.6 7.4l3.7 2.8C6.2 7.2 8.9 5 12 5z"
      />
      <path
        fill="#4285F4"
        d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.8-2.4 3.6l3.7 2.9c2.2-2 3.7-5 3.7-8.7z"
      />
      <path
        fill="#FBBC05"
        d="M5.3 14.8c-.2-.8-.4-1.8-.4-2.8s.2-2 .4-2.8L1.6 6.4C.6 8.4 0 10.6 0 13s.6 4.6 1.6 6.6l3.7-2.8z"
      />
      <path
        fill="#34A853"
        d="M12 24c3.2 0 6-1.1 8-3l-3.7-2.9c-1.1.7-2.5 1.2-4.3 1.2-3.1 0-5.8-2.1-6.7-5l-3.7 2.9C3.5 21.4 7.4 24 12 24z"
      />
    </svg>
  );
}
