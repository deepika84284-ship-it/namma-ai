import React, { useState } from 'react';
import {
  WifiOff,
  Search,
  Trash2,
  Camera,
  Image as ImageIcon,
  FileText,
  ChevronRight,
  MapPin,
} from 'lucide-react';
import {
  StatusBar,
  ScreenHeader,
  BottomTabBar,
  VillageFooter,
} from '../components/SharedUI';

/* 13. Offline Information */
export function OfflineScreen({ onNavigate }) {
  const savedItems = [
    { label: 'Agriculture Info', screen: 8 },
    { label: 'Schemes', screen: 10 },
    { label: 'Health Tips', screen: 11 },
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
      <ScreenHeader
        title="Offline Information"
        onBack={() => onNavigate(5)}
      />

      <div className="px-4.5 flex-1 text-center">
        <div className="w-14.5 h-14.5 rounded-full bg-[#dcfce7] text-[#15803d] grid place-items-center mx-auto mt-1.5 mb-2.5">
          <WifiOff className="w-6.5 h-6.5" />
        </div>
        <h3 className="text-[17px] font-extrabold text-[#0f2419]">
          You are Offline
        </h3>
        <p className="text-[12px] text-[#557061] mb-3.5">
          No internet connection
        </p>

        <div className="text-[13.5px] font-bold text-[#0f2419] text-left mb-2">
          Saved Information
        </div>
        <div className="space-y-1.5 mb-3.5">
          {savedItems.map(({ label, screen }) => (
            <button
              key={label}
              type="button"
              onClick={() => onNavigate(screen)}
              className="w-full bg-white rounded-2xl px-3.5 py-2.5 border border-[#e4f1e9] shadow-xs text-left text-[13px] font-bold text-[#0f2419] flex justify-between items-center cursor-pointer hover:bg-[#f0fdf4]"
            >
              <span>{label}</span>
              <ChevronRight className="w-4 h-4 text-[#859e8f]" />
            </button>
          ))}
        </div>

        <button
          type="button"
          onClick={() => onNavigate(17)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer"
        >
          View Offline Data
        </button>
      </div>

      <VillageFooter />
    </div>
  );
}

/* 14. Chat History */
export function HistoryScreen({
  lang,
  history,
  onDelete,
  onClear,
  onNavigate,
}) {
  const [search, setSearch] = useState('');
  const filtered = history.filter((h) =>
    h.title.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Chat History" onBack={() => onNavigate(5)} />

      <div className="px-4.5 pb-3 flex-1 flex flex-col overflow-y-auto no-scrollbar">
        <div className="flex items-center gap-2 bg-[#edf5f0] rounded-xl px-3 py-2 mb-2.5">
          <Search className="w-3.5 h-3.5 text-[#64748b] shrink-0" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search chats..."
            className="w-full bg-transparent text-[12px] outline-none text-[#0f2419]"
          />
        </div>

        <div className="space-y-2 flex-1">
          {filtered.length > 0 ? (
            filtered.map((h) => (
              <div
                key={h.id}
                className="bg-white rounded-2xl p-3 border border-[#e4f1e9] shadow-xs flex items-center gap-2.5"
              >
                <span className="text-[10px] font-extrabold bg-[#dcfce7] text-[#15803d] px-2 py-1 rounded-[7px]">
                  {h.tag}
                </span>
                <button
                  type="button"
                  onClick={() => onNavigate(6)}
                  className="flex-1 text-left cursor-pointer"
                >
                  <div className="text-[13px] font-bold text-[#0f2419]">
                    {h.title}
                  </div>
                  <div className="text-[10.5px] text-[#859e8f]">{h.date}</div>
                </button>
                <button
                  type="button"
                  onClick={() => onDelete(h.id)}
                  className="text-[#94a3b8] hover:text-[#dc2626] p-1 cursor-pointer"
                  aria-label="Delete item"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                </button>
              </div>
            ))
          ) : (
            <p className="text-[12px] text-[#557061] text-center mt-8">
              No chat history
            </p>
          )}
        </div>

        <button
          type="button"
          onClick={onClear}
          className="w-full mt-3 py-2.5 rounded-[14px] bg-[#fef2f2] border border-[#fecaca] text-[#b91c1c] text-[13px] font-bold cursor-pointer hover:bg-[#fee2e2]"
        >
          Clear History
        </button>
      </div>

      <BottomTabBar active="history" lang={lang} onNavigate={onNavigate} />
    </div>
  );
}

/* 15. Document Scanner */
export function DocScannerScreen({ onNavigate }) {
  const actions = [
    { label: 'Camera', color: 'text-[#0284c7]', Icon: Camera },
    { label: 'Gallery', color: 'text-[#15803d]', Icon: ImageIcon },
    { label: 'PDF', color: 'text-[#dc2626]', Icon: FileText },
  ];

  return (
    <div
      className="flex-1 flex flex-col overflow-y-auto no-scrollbar"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Document Scanner" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pb-4">
        <div
          className="relative h-[106px] rounded-2xl border-[1.5px] border-dashed border-[#38bdf8] grid place-items-center overflow-hidden"
          style={{
            background: 'linear-gradient(135deg, #bae6fd, #e0f2fe)',
          }}
        >
          <div className="w-[62px] h-[76px] bg-white rounded-lg p-2 shadow-sm">
            <div className="h-1.5 bg-[#38bdf8] rounded mb-1.5" />
            <div className="h-1 bg-[#cbd5e1] rounded mb-1.5" />
            <div className="h-1 bg-[#cbd5e1] rounded w-3/4" />
          </div>
          <div
            className="animate-scan-beam absolute left-3.5 right-3.5 h-[3px] bg-[#4ade80] rounded-full"
            style={{ boxShadow: '0 0 12px #4ade80', animationDuration: '1.8s' }}
          />
        </div>

        <h4 className="text-[13.5px] font-bold text-[#0f2419] text-center mt-3 mb-2">
          Upload or Scan Document
        </h4>

        <div className="grid grid-cols-3 gap-2 mb-3">
          {actions.map(({ label, color, Icon }) => (
            <div
              key={label}
              className="bg-white rounded-2xl py-2.5 px-1 border border-[#e4f1e9] shadow-xs flex flex-col items-center gap-1"
            >
              <Icon className={`w-4 h-4 ${color}`} />
              <span className={`text-[11.5px] font-bold ${color}`}>
                {label}
              </span>
            </div>
          ))}
        </div>

        <div className="text-[13.5px] font-bold text-[#0f2419] mb-1.5">
          Extracted Text
        </div>
        <div className="bg-white rounded-2xl p-3 border border-[#e4f1e9] shadow-xs text-[12px] text-[#557061] mb-3">
          <b className="text-[#0f2419]">PM-Kisan Eligibility Form...</b>
          <br />
          Beneficiary verification &amp; land record summary.
        </div>

        <button
          type="button"
          onClick={() => onNavigate(6)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer"
        >
          Ask AI
        </button>
      </div>
    </div>
  );
}

/* 16. Nearby Services */
export function NearbyScreen({ onNavigate }) {
  const places = [
    { name: 'Agri Store', dist: '1.2 km', color: 'text-[#15803d]' },
    { name: 'Health Center', dist: '2.4 km', color: 'text-[#dc2626]' },
    { name: 'Ration Shop', dist: '3.1 km', color: 'text-[#2563eb]' },
  ];

  return (
    <div
      className="flex-1 flex flex-col overflow-y-auto no-scrollbar"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Nearby Services" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pb-4">
        <div className="rounded-2xl overflow-hidden border border-[#ccebd8] relative bg-[#e9f5eb]">
          <svg viewBox="0 0 300 184" className="w-full block">
            <rect width="300" height="184" fill="#e9f5eb" />
            <path
              d="M0 148 Q90 126 175 152 T300 134 L300 184 L0 184 Z"
              fill="#bae6fd"
            />
            <path
              d="M0 68 H300 M120 0 V184 M30 0 L246 184"
              stroke="#fff"
              strokeWidth="11"
              strokeLinecap="round"
            />
            <path
              d="M120 90 L195 44"
              stroke="#2563eb"
              strokeWidth="3.5"
              strokeDasharray="5 5"
            />
            {/* Pulsing GPS Blue Dot */}
            <circle cx="120" cy="90" r="18" fill="#3b82f6" opacity="0.22" />
            <circle
              cx="120"
              cy="90"
              r="7"
              fill="#2563eb"
              stroke="#fff"
              strokeWidth="3"
            />
            {/* Service Pins */}
            <circle
              cx="56"
              cy="44"
              r="11"
              fill="#16a34a"
              stroke="#fff"
              strokeWidth="2.5"
            />
            <circle
              cx="195"
              cy="44"
              r="11"
              fill="#ef4444"
              stroke="#fff"
              strokeWidth="2.5"
            />
            <circle
              cx="228"
              cy="116"
              r="11"
              fill="#2563eb"
              stroke="#fff"
              strokeWidth="2.5"
            />
          </svg>
        </div>

        <h4 className="text-[13.5px] font-bold text-[#0f2419] mt-3 mb-2">
          Nearby Services
        </h4>
        <div className="space-y-2">
          {places.map((p) => (
            <div
              key={p.name}
              className="bg-white rounded-2xl px-3.5 py-3 border border-[#e4f1e9] shadow-xs flex justify-between items-center"
            >
              <div className="flex items-center gap-2">
                <MapPin className={`w-4 h-4 ${p.color}`} />
                <span className={`text-[13px] font-bold ${p.color}`}>
                  {p.name}
                </span>
              </div>
              <span className="text-[12px] text-[#557061]">{p.dist}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

/* 17. Saved Information */
export function SavedScreen({ onNavigate }) {
  const [tab, setTab] = useState('All');
  const allItems = [
    {
      cat: 'Agriculture',
      title: 'Organic Farming Tips',
      date: 'Saved on 24 Nov • 10:15 AM',
    },
    {
      cat: 'Schemes',
      title: 'PM Kisan Scheme',
      date: 'Saved on 23 Nov • 04:40 PM',
    },
    {
      cat: 'Health',
      title: 'Health Tips',
      date: 'Saved on 20 Nov • 09:05 AM',
    },
  ];
  const visible =
    tab === 'All' ? allItems : allItems.filter((x) => x.cat === tab);

  return (
    <div
      className="flex-1 flex flex-col"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Saved Information" onBack={() => onNavigate(5)} />

      <div className="px-4.5 flex-1">
        <div className="flex gap-2 mb-3">
          {['All', 'Agriculture', 'Schemes'].map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTab(t)}
              className={`px-3 py-1 rounded-full text-[11px] font-bold border cursor-pointer transition ${
                tab === t
                  ? 'bg-[#16a34a] text-white border-[#16a34a]'
                  : 'bg-white text-[#0f2419] border-[#d5eadc]'
              }`}
            >
              {t}
            </button>
          ))}
        </div>

        <div className="space-y-2">
          {visible.map((s) => (
            <div
              key={s.title}
              className="bg-white rounded-2xl p-3.5 border border-[#e4f1e9] shadow-xs"
            >
              <div className="text-[13.5px] font-bold text-[#0f2419]">
                {s.title}
              </div>
              <div className="text-[10.5px] text-[#859e8f] mt-0.5">
                {s.date}
              </div>
            </div>
          ))}
        </div>
      </div>

      <VillageFooter />
    </div>
  );
}

/* 18. Notifications */
export function NotificationsScreen({ unreadCount, onMarkAllRead, onNavigate }) {
  const items = [
    {
      title: 'New Scheme Update',
      sub: 'Check latest details • Today 10:00 AM',
      unread: unreadCount > 0,
    },
    {
      title: 'Weather Alert',
      sub: 'Heavy Rain Expected • Today 08:30 AM',
      unread: unreadCount > 0,
    },
    {
      title: 'AI Response Ready',
      sub: 'View your answer • Yesterday',
      unread: false,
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
      <ScreenHeader title="Notifications" onBack={() => onNavigate(5)} />

      <div className="px-4.5 flex-1">
        <div className="space-y-2 mb-3.5">
          {items.map((n) => (
            <div
              key={n.title}
              className="bg-white rounded-2xl p-3.5 border border-[#e4f1e9] shadow-xs flex justify-between items-center"
            >
              <div>
                <div className="text-[13.5px] font-bold text-[#0f2419]">
                  {n.title}
                </div>
                <div className="text-[10.5px] text-[#859e8f]">{n.sub}</div>
              </div>
              {n.unread && (
                <span className="w-2 h-2 rounded-full bg-[#16a34a] shrink-0" />
              )}
            </div>
          ))}
        </div>

        <button
          type="button"
          onClick={onMarkAllRead}
          className="w-full py-2.5 rounded-[14px] bg-[#effcf3] border border-[#c3ecd2] text-[#0b5328] text-[13px] font-bold cursor-pointer hover:bg-[#dcfce7]"
        >
          {unreadCount > 0 ? 'Mark All as Read' : 'All Notifications Read ✓'}
        </button>
      </div>

      <VillageFooter />
    </div>
  );
}

/* 19. Profile */
export function ProfileScreen({ lang, onNavigate }) {
  const menu = [
    { label: 'My History', screen: 14 },
    { label: 'Saved Info', screen: 17 },
    { label: 'App Settings', screen: 2 },
    { label: 'Help & Support', screen: 11 },
    { label: 'About Namma AI', screen: 1 },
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
      <ScreenHeader title="Profile" onBack={() => onNavigate(5)} />

      <div className="px-4.5 flex-1 text-center overflow-y-auto no-scrollbar">
        <div className="w-[74px] h-[74px] rounded-full overflow-hidden border-[2.5px] border-[#22c55e] mx-auto mb-1.5 shadow-sm">
          <img
            src="/images/avatar-deepika.png"
            alt="M Deepika"
            className="w-full h-full object-cover"
          />
        </div>
        <h3 className="text-[17px] font-extrabold text-[#0f2419]">M Deepika</h3>
        <p className="text-[10.5px] text-[#859e8f] mb-3">deepika@gmail.com</p>

        <div className="bg-white rounded-2xl px-3.5 py-1 border border-[#e4f1e9] shadow-xs text-left text-[12.5px] font-semibold">
          {menu.map((item) => (
            <button
              key={item.label}
              type="button"
              onClick={() => onNavigate(item.screen)}
              className="w-full py-2.5 border-b border-[#eef5f0] flex justify-between items-center text-[#0f2419] cursor-pointer hover:text-[#15803d]"
            >
              <span>{item.label}</span>
              <ChevronRight className="w-4 h-4 text-[#859e8f]" />
            </button>
          ))}
          <button
            type="button"
            onClick={() => onNavigate(3)}
            className="w-full py-2.5 text-left text-[#dc2626] font-extrabold cursor-pointer"
          >
            Logout
          </button>
        </div>

        <div className="text-[10.5px] font-extrabold text-[#15803d] mt-2.5 pb-2">
          Namma AI • Ask • Learn • Grow
        </div>
      </div>

      <BottomTabBar active="profile" lang={lang} onNavigate={onNavigate} />
    </div>
  );
}
