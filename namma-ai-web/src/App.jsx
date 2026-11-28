import React, { useState } from 'react';
import {
  SplashScreen,
  LanguageScreen,
  LoginScreen,
  OtpScreen,
} from './screens/OnboardingScreens';
import {
  HomeScreen,
  ChatScreen,
  VoiceScreen,
} from './screens/CoreAssistantScreens';
import {
  AgricultureScreen,
  DiseaseScanScreen,
  GovSchemesScreen,
  HealthcareScreen,
  DailyServicesScreen,
} from './screens/RuralServicesScreens';
import {
  OfflineScreen,
  HistoryScreen,
  DocScannerScreen,
  NearbyScreen,
  SavedScreen,
  NotificationsScreen,
  ProfileScreen,
} from './screens/UtilityAccountScreens';

const SCREEN_LIST = [
  { id: 1, title: 'Splash' },
  { id: 2, title: 'Language' },
  { id: 3, title: 'Login / Signup' },
  { id: 4, title: 'OTP Verify' },
  { id: 5, title: 'Home Dashboard' },
  { id: 6, title: 'AI Chat' },
  { id: 7, title: 'Voice Assistant' },
  { id: 8, title: 'Agriculture' },
  { id: 9, title: 'Disease Scan' },
  { id: 10, title: 'Gov Schemes' },
  { id: 11, title: 'Healthcare' },
  { id: 12, title: 'Daily Services' },
  { id: 13, title: 'Offline Info' },
  { id: 14, title: 'Chat History' },
  { id: 15, title: 'Doc Scanner' },
  { id: 16, title: 'Nearby Services' },
  { id: 17, title: 'Saved Info' },
  { id: 18, title: 'Notifications' },
  { id: 19, title: 'Profile' },
];

export default function App() {
  const [view, setView] = useState('live'); // 'live' | 'all'
  const [activeScreen, setActiveScreen] = useState(3);
  const [lang, setLang] = useState('ta');
  const [email, setEmail] = useState('deepika@gmail.com');
  const [otp, setOtp] = useState(['4', '8', '2', '9', '', '']);
  const [unreadCount, setUnreadCount] = useState(2);

  const [history, setHistory] = useState([
    { id: 1, tag: 'Agri', title: 'Paddy cultivation tips', date: 'Today, 09:30 AM' },
    { id: 2, tag: 'Govt', title: 'Government schemes', date: 'Yesterday, 07:15 PM' },
    { id: 3, tag: 'Health', title: 'Health tips', date: '24 Nov, 2025' },
  ]);

  const [chats, setChats] = useState([
    {
      role: 'ai',
      text: 'வணக்கம்! எப்படி உங்களுக்கு உதவலாம்? (Hello! How can I help you?)',
    },
    { role: 'user', text: 'Tell me about paddy cultivation.' },
    { role: 'ai', isPaddySample: true },
  ]);

  const handleSendChat = (text) => {
    setChats((prev) => [
      ...prev,
      { role: 'user', text },
      {
        role: 'ai',
        text: `Namma AI Guidance for "${text}": Ensure timely soil moisture check and consult your nearest e-Sevai / Agri officer for Tamil Nadu subsidies.`,
      },
    ]);
  };

  const renderScreenContent = (id) => {
    switch (id) {
      case 1:
        return <SplashScreen onNavigate={setActiveScreen} />;
      case 2:
        return (
          <LanguageScreen
            lang={lang}
            setLang={setLang}
            onNavigate={setActiveScreen}
          />
        );
      case 3:
        return (
          <LoginScreen
            lang={lang}
            email={email}
            setEmail={setEmail}
            onNavigate={setActiveScreen}
          />
        );
      case 4:
        return (
          <OtpScreen
            email={email}
            otp={otp}
            setOtp={setOtp}
            onNavigate={setActiveScreen}
          />
        );
      case 5:
        return (
          <HomeScreen
            lang={lang}
            unreadCount={unreadCount}
            onNavigate={setActiveScreen}
          />
        );
      case 6:
        return (
          <ChatScreen
            chats={chats}
            onSendChat={handleSendChat}
            onNavigate={setActiveScreen}
          />
        );
      case 7:
        return <VoiceScreen onNavigate={setActiveScreen} />;
      case 8:
        return <AgricultureScreen onNavigate={setActiveScreen} />;
      case 9:
        return <DiseaseScanScreen onNavigate={setActiveScreen} />;
      case 10:
        return <GovSchemesScreen onNavigate={setActiveScreen} />;
      case 11:
        return <HealthcareScreen onNavigate={setActiveScreen} />;
      case 12:
        return <DailyServicesScreen onNavigate={setActiveScreen} />;
      case 13:
        return <OfflineScreen onNavigate={setActiveScreen} />;
      case 14:
        return (
          <HistoryScreen
            lang={lang}
            history={history}
            onDelete={(hid) =>
              setHistory((prev) => prev.filter((item) => item.id !== hid))
            }
            onClear={() => setHistory([])}
            onNavigate={setActiveScreen}
          />
        );
      case 15:
        return <DocScannerScreen onNavigate={setActiveScreen} />;
      case 16:
        return <NearbyScreen onNavigate={setActiveScreen} />;
      case 17:
        return <SavedScreen onNavigate={setActiveScreen} />;
      case 18:
        return (
          <NotificationsScreen
            unreadCount={unreadCount}
            onMarkAllRead={() => setUnreadCount(0)}
            onNavigate={setActiveScreen}
          />
        );
      case 19:
        return <ProfileScreen lang={lang} onNavigate={setActiveScreen} />;
      default:
        return (
          <HomeScreen
            lang={lang}
            unreadCount={unreadCount}
            onNavigate={setActiveScreen}
          />
        );
    }
  };

  return (
    <div className="min-h-screen px-3.5 pt-4.5 pb-12">
      {/* Clean Minimal Top Header */}
      <header className="max-w-[1360px] mx-auto mb-6 flex items-center justify-between flex-wrap gap-3 px-4.5 py-2.5 bg-white/90 backdrop-blur-md border border-[#d1ecd9] rounded-[18px] shadow-xs">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#22c55e] to-[#15803d] grid place-items-center shadow-sm">
            <svg width="24" height="24" viewBox="0 0 40 40" fill="none">
              <rect x="6" y="10" width="28" height="21" rx="10" fill="#fff" />
              <rect x="11" y="15" width="18" height="10" rx="5" fill="#064e3b" />
              <circle cx="16" cy="20" r="2.2" fill="#4ade80" />
              <circle cx="24" cy="20" r="2.2" fill="#4ade80" />
            </svg>
          </div>
          <div>
            <h1 className="text-[16px] font-extrabold text-[#052e16] leading-tight">
              Namma AI
            </h1>
            <span className="text-[11.5px] text-[#557061] font-semibold block">
              Your Rural AI Assistant • Ask • Learn • Grow
            </span>
          </div>
        </div>

        <div className="flex gap-1 bg-[#eaf7ef] p-1 rounded-xl border border-[#d1ecd9]">
          <button
            type="button"
            onClick={() => setView('live')}
            className={`px-4 py-1.5 rounded-[9px] text-[12.5px] font-bold transition cursor-pointer ${
              view === 'live'
                ? 'bg-gradient-to-br from-[#22c55e] to-[#15803d] text-white shadow-xs'
                : 'text-[#0b5328] hover:bg-white/60'
            }`}
          >
            Live App
          </button>
          <button
            type="button"
            onClick={() => setView('all')}
            className={`px-4 py-1.5 rounded-[9px] text-[12.5px] font-bold transition cursor-pointer ${
              view === 'all'
                ? 'bg-gradient-to-br from-[#22c55e] to-[#15803d] text-white shadow-xs'
                : 'text-[#0b5328] hover:bg-white/60'
            }`}
          >
            All 19 Screens
          </button>
        </div>
      </header>

      {/* LIVE APP MODE */}
      {view === 'live' ? (
        <div className="max-w-[1020px] mx-auto flex items-start justify-center gap-9 flex-wrap">
          {/* iPhone 15 Pro Mockup (360×748px) */}
          <div className="w-[360px] h-[748px] bg-white rounded-[48px] border-[8px] border-[#121c16] shadow-[0_24px_54px_rgba(5,46,22,0.22)] overflow-hidden relative flex flex-col shrink-0">
            {/* Dynamic Island */}
            <div className="absolute top-[9px] left-1/2 -translate-x-1/2 w-[88px] h-[20px] bg-[#0a120d] rounded-full z-30" />
            {renderScreenContent(activeScreen)}
          </div>

          {/* 19-Screen Side Navigation List */}
          <aside className="w-[260px] bg-white border border-[#d6eedf] rounded-[22px] p-3.5 shadow-sm">
            <div className="text-[11px] font-extrabold uppercase tracking-wider text-[#557061] px-2 pt-1 pb-2">
              App Screens (19)
            </div>
            <div className="flex flex-col gap-0.5">
              {SCREEN_LIST.map((s) => (
                <button
                  key={s.id}
                  type="button"
                  onClick={() => setActiveScreen(s.id)}
                  className={`w-full text-left px-2.5 py-1.5 rounded-[10px] text-[12px] flex items-center gap-2 transition cursor-pointer ${
                    activeScreen === s.id
                      ? 'bg-gradient-to-br from-[#22c55e] to-[#15803d] text-white font-bold'
                      : 'text-[#0f2419] font-semibold hover:bg-[#effbf3]'
                  }`}
                >
                  <span className="opacity-65 text-[11px] w-4.5">
                    {String(s.id).padStart(2, '0')}
                  </span>
                  <span>{s.title}</span>
                </button>
              ))}
            </div>
          </aside>
        </div>
      ) : (
        /* ALL 19 SCREENS GRID MODE */
        <div className="max-w-[1620px] mx-auto grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 2xl:grid-cols-5 gap-7 justify-items-center">
          {SCREEN_LIST.map((s) => (
            <div key={s.id} className="flex flex-col items-center gap-2.5">
              <div
                onClick={() => {
                  setActiveScreen(s.id);
                  setView('live');
                }}
                className="w-[360px] h-[748px] origin-top scale-[0.78] -mb-[164px] bg-white rounded-[48px] border-[8px] border-[#121c16] shadow-[0_20px_44px_rgba(5,46,22,0.18)] overflow-hidden relative flex flex-col cursor-pointer hover:ring-4 hover:ring-[#22c55e]/50 transition"
              >
                <div className="absolute top-[9px] left-1/2 -translate-x-1/2 w-[88px] h-[20px] bg-[#0a120d] rounded-full z-30" />
                {renderScreenContent(s.id)}
              </div>
              <span className="text-[12px] font-bold text-[#0b5328] bg-white px-3.5 py-1 rounded-full border border-[#d4ecdc] shadow-2xs">
                {String(s.id).padStart(2, '0')}. {s.title}
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
