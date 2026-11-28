import React, { useState } from 'react';
import {
  ChevronRight,
  Check,
  PhoneCall,
  GraduationCap,
  Building2,
  Megaphone,
  CloudSun,
} from 'lucide-react';
import {
  StatusBar,
  ScreenHeader,
  VillageFooter,
} from '../components/SharedUI';

/* 8. Agriculture Info */
export function AgricultureScreen({ onNavigate }) {
  return (
    <div
      className="flex-1 flex flex-col overflow-y-auto no-scrollbar"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader title="Agriculture Info" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pb-4">
        <div className="rounded-2xl overflow-hidden border border-[#e4f1e9] shadow-sm">
          <img
            src="/images/paddy-field.png"
            alt="Lush green Tamil Nadu rice paddy field"
            className="w-full h-[118px] object-cover"
          />
        </div>

        <h3 className="text-[17px] font-extrabold text-[#0f2419] mt-3">
          Rice Cultivation Guide
        </h3>
        <div className="text-[12px] text-[#557061] leading-relaxed mt-1.5 mb-3 space-y-0.5">
          <div>
            <b className="text-[#0f2419]">Best time:</b> June – July
          </div>
          <div>
            <b className="text-[#0f2419]">Water:</b> 5–10 cm standing level
          </div>
          <div>
            <b className="text-[#0f2419]">Fertilizer:</b> Organic Compost + Urea
          </div>
        </div>

        <button
          type="button"
          onClick={() => onNavigate(6)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer"
        >
          View More Details →
        </button>

        <button
          type="button"
          onClick={() => onNavigate(9)}
          className="w-full mt-2.5 bg-white rounded-2xl px-3.5 py-3 border border-[#e4f1e9] shadow-xs flex justify-between items-center cursor-pointer hover:bg-[#f0fdf4]"
        >
          <span className="text-[13.5px] font-bold text-[#15803d]">
            Crop Disease Detection
          </span>
          <ChevronRight className="w-4 h-4 text-[#15803d]" />
        </button>

        <button
          type="button"
          onClick={() => onNavigate(12)}
          className="w-full mt-2 bg-white rounded-2xl px-3.5 py-3 border border-[#e4f1e9] shadow-xs flex justify-between items-center cursor-pointer hover:bg-[#f0f9ff]"
        >
          <span className="text-[13.5px] font-bold text-[#0284c7]">
            Weather Info
          </span>
          <ChevronRight className="w-4 h-4 text-[#0284c7]" />
        </button>
      </div>
    </div>
  );
}

/* 9. Plant Disease Detection */
export function DiseaseScanScreen({ onNavigate }) {
  const [healthy, setHealthy] = useState(false);

  return (
    <div
      className="flex-1 flex flex-col overflow-y-auto no-scrollbar"
      style={{
        background:
          'linear-gradient(180deg, #f2f9ff 0%, #f9fffb 50%, #ffffff 100%)',
      }}
    >
      <StatusBar />
      <ScreenHeader
        title="Plant Disease Detection"
        onBack={() => onNavigate(8)}
      />
      <div className="px-4.5 pb-4">
        <button
          type="button"
          onClick={() => setHealthy((h) => !h)}
          className="w-full relative rounded-2xl overflow-hidden cursor-pointer block border border-[#d5eadc] shadow-sm"
        >
          <img
            src="/images/leaf-spot.png"
            alt="Crop leaf with brown leaf spots"
            className="w-full h-[142px] object-cover"
          />
          {/* Corner Frame */}
          <div className="absolute inset-3 border-2 border-dashed border-[#4ade80]/90 rounded-xl pointer-events-none" />
          {/* Animated Green Laser Scan Line */}
          <div
            className="animate-scan-beam absolute left-3.5 right-3.5 h-[3px] bg-[#4ade80] rounded-full pointer-events-none"
            style={{ boxShadow: '0 0 12px #4ade80' }}
          />
          <span className="absolute bottom-2 right-2.5 bg-black/65 text-white text-[9.5px] font-bold px-2.5 py-0.5 rounded-full">
            Tap to Re-scan
          </span>
        </button>

        <div
          className={`mt-3 rounded-[14px] px-3 py-2.5 border ${
            healthy
              ? 'bg-[#dcfce7] border-[#86efac]'
              : 'bg-[#fef9c3] border-[#fde047]'
          }`}
        >
          <div
            className={`text-[10.5px] font-extrabold ${
              healthy ? 'text-[#166534]' : 'text-[#854d0e]'
            }`}
          >
            {healthy
              ? 'Healthy Crop (99%)'
              : 'Disease Detected! • 98% Match'}
          </div>
          <div className="text-[14px] font-extrabold text-[#0f2419]">
            {healthy ? 'No Leaf Spot Found' : 'Brown Leaf Spot'}
          </div>
        </div>

        <div className="text-[12px] text-[#557061] leading-relaxed my-3 space-y-1">
          <div>
            <b className="text-[#0f2419]">Symptoms:</b>{' '}
            {healthy ? 'Healthy green foliage' : 'Brown spots on leaves'}
          </div>
          <div>
            <b className="text-[#0f2419]">Prevention:</b> Avoid excess water
          </div>
          <div>
            <b className="text-[#0f2419]">Treatment:</b> Use recommended
            fungicide
          </div>
        </div>

        <button
          type="button"
          onClick={() => onNavigate(6)}
          className="w-full py-3 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13.5px] font-bold shadow-lg shadow-green-600/25 cursor-pointer"
        >
          Get Details
        </button>
      </div>
    </div>
  );
}

/* 10. Government Schemes */
export function GovSchemesScreen({ onNavigate }) {
  const otherSchemes = [
    'Ayushman Bharat',
    'Digital India',
    'Startup India',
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
      <ScreenHeader title="Government Schemes" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pb-4">
        <div
          className="rounded-[18px] p-3.5 border border-[#bae6fd]"
          style={{
            background: 'linear-gradient(135deg, #e0f2fe, #dcfce7)',
          }}
        >
          <div className="flex justify-between items-start">
            <div>
              <h3 className="text-[17px] font-extrabold text-[#0c3b6a] leading-snug">
                PM Kisan
                <br />
                Samman Nidhi
              </h3>
              <p className="text-[12px] text-[#557061] mt-1">
                Financial support
                <br />
                for farmers (₹6,000/yr)
              </p>
            </div>
            {/* Indian Tricolor Emblem */}
            <div className="w-11 h-7.5 rounded-md overflow-hidden border border-[#cbd5e1] flex flex-col shadow-xs shrink-0">
              <div className="flex-1 bg-[#f97316]" />
              <div className="flex-1 bg-white grid place-items-center">
                <span className="w-2 h-2 rounded-full border border-[#1d4ed8]" />
              </div>
              <div className="flex-1 bg-[#16a34a]" />
            </div>
          </div>

          <button
            type="button"
            onClick={() => onNavigate(6)}
            className="w-full mt-3 py-2.5 rounded-2xl bg-gradient-to-r from-[#22c55e] to-[#15803d] text-white text-[13px] font-bold shadow cursor-pointer"
          >
            Check Eligibility →
          </button>
        </div>

        <h4 className="text-[13.5px] font-bold text-[#0f2419] mt-3.5 mb-2">
          Other Schemes
        </h4>
        <div className="space-y-2">
          {otherSchemes.map((s) => (
            <button
              key={s}
              type="button"
              onClick={() => onNavigate(6)}
              className="w-full bg-white rounded-2xl px-3.5 py-3 border border-[#e4f1e9] shadow-xs flex justify-between items-center cursor-pointer hover:bg-[#f0fdf4]"
            >
              <span className="text-[13.5px] font-bold text-[#0f2419]">{s}</span>
              <ChevronRight className="w-4 h-4 text-[#859e8f]" />
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}

/* 11. Healthcare */
export function HealthcareScreen({ onNavigate }) {
  const tips = [
    'Drink clean water',
    'Eat healthy food',
    'Do regular exercise',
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
      <ScreenHeader title="Healthcare" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pb-4">
        <div className="rounded-2xl overflow-hidden border border-[#e4f1e9] shadow-xs">
          <img
            src="/images/healthcare-banner.png"
            alt="Medical stethoscope and heart banner"
            className="w-full h-[104px] object-cover"
          />
        </div>

        <h4 className="text-[13.5px] font-bold text-[#0f2419] mt-3 mb-1.5">
          Health Tips
        </h4>
        <div className="space-y-1.5 mb-3">
          {tips.map((t) => (
            <div
              key={t}
              className="flex items-center gap-2 text-[12px] text-[#557061]"
            >
              <span className="w-4.5 h-4.5 rounded-full bg-[#dcfce7] text-[#16a34a] grid place-items-center shrink-0">
                <Check className="w-3 h-3 stroke-[3]" />
              </span>
              <span>{t}</span>
            </div>
          ))}
        </div>

        <div className="bg-[#fee2e2] border border-[#fca5a5] rounded-[14px] py-2.5 px-3 flex items-center justify-center gap-2 mb-2.5">
          <PhoneCall className="w-4 h-4 text-[#991b1b]" />
          <span className="text-[13.5px] font-extrabold text-[#991b1b]">
            Emergency? Call 108
          </span>
        </div>

        <button
          type="button"
          onClick={() => onNavigate(6)}
          className="w-full bg-white rounded-2xl px-3.5 py-3 border border-[#e4f1e9] shadow-xs text-left cursor-pointer hover:bg-[#f8fffb]"
        >
          <div className="text-[13.5px] font-bold text-[#0f2419]">
            Common Cold Symptoms & Care
          </div>
          <div className="text-[11px] font-bold text-[#15803d] mt-0.5">
            Read More →
          </div>
        </button>
      </div>
    </div>
  );
}

/* 12. Daily Services */
export function DailyServicesScreen({ onNavigate }) {
  const cards = [
    {
      label: 'SCHOOL',
      title: 'Education',
      bg: 'bg-[#e0f2fe]',
      color: 'text-[#0369a1]',
      Icon: GraduationCap,
    },
    {
      label: 'CIVIC',
      title: 'Public Services',
      bg: 'bg-[#dcfce7]',
      color: 'text-[#15803d]',
      Icon: Building2,
    },
    {
      label: 'ALERTS',
      title: 'Important Info',
      bg: 'bg-[#fef3c7]',
      color: 'text-[#b45309]',
      Icon: Megaphone,
    },
    {
      label: '29°C',
      title: 'Weather Info',
      bg: 'bg-[#e0f7ff]',
      color: 'text-[#0284c7]',
      Icon: CloudSun,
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
      <ScreenHeader title="Daily Services" onBack={() => onNavigate(5)} />
      <div className="px-4.5 pt-2 grid grid-cols-2 gap-2.5">
        {cards.map(({ label, title, bg, color, Icon }) => (
          <button
            key={title}
            type="button"
            onClick={() => onNavigate(6)}
            className={`${bg} rounded-2xl py-4.5 px-2 text-center border border-[#e4f1e9] shadow-xs cursor-pointer hover:brightness-97 transition flex flex-col items-center`}
          >
            <Icon className={`w-6 h-6 ${color} mb-1`} />
            <div className={`text-[10.5px] font-extrabold ${color} mb-0.5`}>
              {label}
            </div>
            <div className="text-[13px] font-bold text-[#0f2419]">{title}</div>
          </button>
        ))}
      </div>

      <p className="text-[12px] text-[#557061] text-center mt-3 px-3">
        Today: 29°C • Partly Cloudy
      </p>

      <div className="mt-auto">
        <VillageFooter />
      </div>
    </div>
  );
}
