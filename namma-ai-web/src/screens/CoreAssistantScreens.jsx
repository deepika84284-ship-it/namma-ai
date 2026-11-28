import React, { useState } from 'react';
import {
  Bell,
  MessageSquare,
  Sprout,
  Landmark,
  Heart,
  Calendar,
  Mic,
  Send,
  Star,
  ChevronRight,
  ArrowLeft,
} from 'lucide-react';
import {
  StatusBar,
  ScreenHeader,
  BottomTabBar,
  RobotMascot,
  VillageFooter,
} from '../components/SharedUI';

/* 5. Home Dashboard */
export function HomeScreen({ lang, unreadCount, onNavigate }) {
  const tiles = [
    {
      label: 'AI Chat Assistant',
      screen: 6,
      bg: 'bg-[#e0f2fe]',
      color: 'text-[#0284c7]',
      Icon: MessageSquare,
    },
    {
      label: 'Agriculture Info',
      screen: 8,
      bg: 'bg-[#dcfce7]',
      color: 'text-[#15803d]',
      Icon: Sprout,
    },
    {
      label: 'Government Schemes',
      screen: 10,
      bg: 'bg-[#e0e7ff]',
      color: 'text-[#4338ca]',
      Icon: Landmark,
    },
    {
      label: 'Healthcare',
      screen: 11,
      bg: 'bg-[#fee2e2]',
      color: 'text-[#ef4444]',
      Icon: Heart,
    },
    {
      label: 'Daily Services',
      screen: 12,
      bg: 'bg-[#fef3c7]',
      color: 'text-[#b45309]',
      Icon: Calendar,
    },
    {
      label: 'Voice Assistant',
      screen: 7,
      bg: 'bg-[#16a34a]',
      color: 'text-white',
      Icon: Mic,
    },
  ];

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <div className="px-4.5 pb-3 pt-1 flex-1 overflow-y-auto no-scrollbar">
        <div className="flex justify-between items-start">
          <div>
            <h2 className="text-[17px] font-extrabold text-[#0f2419]">
              {lang === 'ta' ? 'வணக்கம் தீபிகா 👋' : 'Hello Deepika 👋'}
            </h2>
            <p className="text-[10.5px] text-[#859e8f]">
              Let&apos;s build a smarter rural life!
            </p>
          </div>
          <button
            type="button"
            onClick={() => onNavigate(18)}
            className="w-8.5 h-8.5 rounded-[11px] bg-white border border-[#e4f1e9] grid place-items-center relative cursor-pointer hover:bg-[#f0fdf4]"
          >
            <Bell className="w-4 h-4 text-[#15803d]" />
            {unreadCount > 0 && (
              <span className="absolute top-1.5 right-1.5 w-2 h-2 rounded-full bg-[#ef4444]" />
            )}
          </button>
        </div>

        {/* AI Assistant Hero Banner */}
        <button
          type="button"
          onClick={() => onNavigate(6)}
          className="w-full my-3 rounded-[18px] p-3 flex items-center justify-between shadow-md relative overflow-hidden cursor-pointer text-left"
          style={{
            background: 'linear-gradient(135deg, #bae6fd 0%, #bbf7d0 100%)',
          }}
        >
          <RobotMascot size={74} className="shrink-0" />
          <div className="bg-white/95 px-3.5 py-2.5 rounded-[14px] text-[11.5px] font-extrabold text-[#0b5328] shadow-sm leading-snug">
            {lang === 'ta' ? (
              <>
                இன்று நான் எப்படி
                <br />
                உதவ முடியும்?
              </>
            ) : (
              <>
                How can I help
                <br />
                you today?
              </>
            )}
          </div>
        </button>

        {/* 6 Feature Tiles */}
        <div className="grid grid-cols-3 gap-2.5">
          {tiles.map(({ label, screen, bg, color, Icon }) => (
            <button
              key={label}
              type="button"
              onClick={() => onNavigate(screen)}
              className="bg-white rounded-2xl py-3 px-1.5 text-center border border-[#e4f1e9] shadow-xs hover:border-[#16a34a]/50 transition cursor-pointer flex flex-col items-center"
            >
              <div
                className={`w-10.5 h-10.5 rounded-[13px] ${bg} ${color} grid place-items-center mb-1.5`}
              >
                <Icon className="w-[19px] h-[19px]" />
              </div>
              <span className="text-[11px] font-bold leading-tight text-[#0f2419]">
                {label}
              </span>
            </button>
          ))}
        </div>

        {/* Quick Tips Card */}
        <button
          type="button"
          onClick={() => onNavigate(15)}
          className="w-full mt-3 bg-white rounded-2xl p-3 border border-[#e4f1e9] shadow-xs flex items-center gap-2.5 text-left cursor-pointer hover:bg-[#f8fffb]"
        >
          <div className="w-8 h-8 rounded-[10px] bg-[#fef9c3] text-[#ca8a04] grid place-items-center shrink-0">
            <Star className="w-4 h-4 fill-current" />
          </div>
          <div className="flex-1">
            <div className="text-[13px] font-bold text-[#0f2419]">
              Quick Tips
            </div>
            <div className="text-[10.5px] text-[#859e8f]">
              Scan documents or ask in Tamil!
            </div>
          </div>
          <ChevronRight className="w-4 h-4 text-[#15803d]" />
        </button>
      </div>
      <BottomTabBar active="home" lang={lang} onNavigate={onNavigate} />
    </div>
  );
}

/* 6. AI Chat Assistant */
export function ChatScreen({ chats, onSendChat, onNavigate }) {
  const [input, setInput] = useState('');

  const handleSend = () => {
    const clean = input.trim();
    if (!clean) return;
    onSendChat(clean);
    setInput('');
  };

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar light />
      <div
        className="px-4 pb-3 pt-10 -mt-9 text-white flex items-center justify-between shrink-0"
        style={{
          background: 'linear-gradient(135deg, #15803d, #16a34a)',
        }}
      >
        <div className="flex items-center gap-2 text-[14.5px] font-extrabold">
          <button
            type="button"
            onClick={() => onNavigate(5)}
            className="cursor-pointer hover:opacity-80"
          >
            <ArrowLeft className="w-4 h-4" />
          </button>
          <span>AI Chat Assistant</span>
        </div>
        <span className="text-[10.5px] bg-white/20 px-2.5 py-0.5 rounded-full font-semibold">
          Online
        </span>
      </div>

      <div className="flex-1 p-3.5 flex flex-col gap-2.5 overflow-y-auto no-scrollbar">
        {chats.map((msg, i) =>
          msg.role === 'user' ? (
            <div
              key={i}
              className="self-end max-w-[82%] rounded-[16px_16px_4px_16px] px-3 py-2.5 text-[12px] font-semibold text-[#052e16]"
              style={{
                background: 'linear-gradient(135deg, #dcfce7, #bbf7d0)',
              }}
            >
              {msg.text}
            </div>
          ) : (
            <div key={i} className="flex gap-2 items-start">
              <div className="w-6.5 h-6.5 rounded-full bg-[#dcfce7] text-[#15803d] grid place-items-center text-[10px] font-extrabold shrink-0">
                AI
              </div>
              <div className="max-w-[86%] bg-[#eff6ff] border border-[#dbeafe] rounded-[16px_16px_16px_4px] px-3 py-2.5 text-[12px] leading-relaxed text-[#0f2419]">
                {msg.isPaddySample ? (
                  <>
                    <div className="font-bold">Paddy cultivation requires:</div>
                    <ul className="list-disc pl-4 my-1 space-y-0.5">
                      <li>Good quality seeds (ADT-43)</li>
                      <li>Proper water management (5 cm)</li>
                      <li>Balanced organic + NPK fertilizers</li>
                    </ul>
                    <button
                      type="button"
                      onClick={() => onNavigate(8)}
                      className="text-[#15803d] font-bold hover:underline cursor-pointer"
                    >
                      Read More →
                    </button>
                    <div className="text-[9.5px] text-[#557061] mt-1">
                      Sources: Govt. Agri Portal
                    </div>
                  </>
                ) : (
                  msg.text
                )}
              </div>
            </div>
          )
        )}

        {/* Animated Typing Dots */}
        <div className="flex gap-2 items-center">
          <div className="w-6.5 h-6.5 rounded-full bg-[#dcfce7] text-[#15803d] grid place-items-center text-[10px] font-extrabold shrink-0">
            AI
          </div>
          <div className="bg-[#eff6ff] border border-[#dbeafe] rounded-[16px_16px_16px_4px] px-3 py-2 flex gap-1 items-center">
            <span className="w-1.5 h-1.5 rounded-full bg-[#16a34a] animate-typing-dot" />
            <span
              className="w-1.5 h-1.5 rounded-full bg-[#16a34a] animate-typing-dot"
              style={{ animationDelay: '0.2s' }}
            />
            <span
              className="w-1.5 h-1.5 rounded-full bg-[#16a34a] animate-typing-dot"
              style={{ animationDelay: '0.4s' }}
            />
          </div>
        </div>
      </div>

      <div className="px-3 py-2.5 bg-white border-t border-[#e4f1e9] flex gap-1.5 items-center shrink-0">
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && handleSend()}
          placeholder="Ask in Tamil or English..."
          className="flex-1 border border-[#d5eadc] rounded-xl px-3 py-2 text-[12px] outline-none text-[#0f2419]"
        />
        <button
          type="button"
          onClick={handleSend}
          className="w-8.5 h-8.5 rounded-full bg-[#16a34a] text-white grid place-items-center shrink-0 cursor-pointer hover:bg-[#15803d]"
        >
          <Send className="w-3.5 h-3.5" />
        </button>
        <button
          type="button"
          onClick={() => onNavigate(7)}
          className="w-8.5 h-8.5 rounded-full bg-[#dcfce7] text-[#15803d] grid place-items-center shrink-0 cursor-pointer hover:bg-[#bbf7d0]"
        >
          <Mic className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
}

/* 7. Voice Assistant */
export function VoiceScreen({ onNavigate }) {
  const [listening, setListening] = useState(true);
  const bars = Array.from({ length: 14 });

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Voice Assistant" onBack={() => onNavigate(5)} />

      <div className="px-4.5 flex-1 flex flex-col items-center text-center">
        <div className="relative w-34 h-34 mt-4 mb-2 grid place-items-center">
          {listening && (
            <>
              <div className="absolute inset-2.5 rounded-full border-2 border-[#22c55e] animate-ripple" />
              <div
                className="absolute inset-2.5 rounded-full border-2 border-[#22c55e] animate-ripple"
                style={{ animationDelay: '0.8s' }}
              />
            </>
          )}
          <button
            type="button"
            onClick={() => setListening((l) => !l)}
            className="w-[90px] h-[90px] rounded-full z-10 grid place-items-center cursor-pointer shadow-xl shadow-green-600/35"
            style={{
              background: 'radial-gradient(circle at 30% 30%, #4ade80, #15803d)',
            }}
          >
            <Mic className="w-8.5 h-8.5 text-white" />
          </button>
        </div>

        <h3 className="text-[17px] font-extrabold text-[#0f2419]">
          {listening ? 'Tap to Speak' : 'Paused'}
        </h3>
        <p className="text-[12px] text-[#557061] mt-0.5">
          (Or speak in Tamil / தமிழ்)
        </p>

        {/* 14-Bar Audio Equalizer Waveform */}
        <div className="flex items-center justify-center gap-1 h-10 my-4">
          {bars.map((_, idx) => (
            <span
              key={idx}
              className={`w-[3.5px] rounded-full transition-all ${
                listening ? 'animate-eq-bar' : 'h-[7px]'
              }`}
              style={{
                background: 'linear-gradient(180deg, #16a34a, #0ea5e9)',
                animationDelay: `${(idx % 4) * 0.22}s`,
              }}
            />
          ))}
        </div>

        <button
          type="button"
          onClick={() => setListening((l) => !l)}
          className="px-5 py-2 rounded-full bg-[#effcf3] border border-[#c3ecd2] text-[#0b5328] text-[12.5px] font-bold cursor-pointer"
        >
          {listening ? '● Listening...' : 'Paused – Tap Mic'}
        </button>
      </div>

      <VillageFooter />
    </div>
  );
}
