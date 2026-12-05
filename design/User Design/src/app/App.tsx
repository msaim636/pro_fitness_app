import { useState } from "react";
import type { ReactNode } from "react";
import {
  Bell, Home, Calendar, QrCode, User,
  ArrowLeft, Check, Flame, Zap, ChevronRight,
} from "lucide-react";

// ─── palette ────────────────────────────────────────────────────────────────
const C = {
  bg:     "#0A0A0A",
  card:   "#1C1C1E",
  card2:  "#2C2C2E",
  card3:  "#3A3A3C",
  orange: "#FF5722",
  green:  "#A8E063",
  yellow: "#FFD54F",
  red:    "#FF3B30",
  muted:  "#6B6B6B",
  dim:    "#484848",
};

// ─── data ────────────────────────────────────────────────────────────────────
const MEMBER = {
  name: "Sarah Khan",
  id: "PFS-2024-0847",
  plan: "Monthly Plan",
  expiryDate: "Sep 15, 2026",
  daysRemaining: 20,
  totalDays: 30,
  visits: 14,
  streak: 7,
  status: "active" as "active" | "expiring" | "expired",
};

const DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

const SLOTS = [
  { id: 1, time: "6:00 – 7:00 AM",     booked: 8,  cap: 20 },
  { id: 2, time: "7:30 – 8:30 AM",     booked: 15, cap: 20 },
  { id: 3, time: "9:00 – 10:00 AM",    booked: 20, cap: 20 },
  { id: 4, time: "11:00 AM – 12:00 PM",booked: 5,  cap: 20 },
  { id: 5, time: "4:00 – 5:00 PM",     booked: 12, cap: 20 },
  { id: 6, time: "6:00 – 7:00 PM",     booked: 18, cap: 20 },
  { id: 7, time: "7:30 – 8:30 PM",     booked: 20, cap: 20 },
];

const WORKOUT = [
  { id: 1, icon: "🏃", name: "Treadmill Run",            detail: "10 mins · Warm-up",      coach: "Coach Ahmed", done: false },
  { id: 2, icon: "💪", name: "Barbell Bench Press",       detail: "4 sets × 10 reps",       coach: "Coach Ahmed", done: true  },
  { id: 3, icon: "🏋️", name: "Dumbbell Shoulder Press",  detail: "3 sets × 12 reps",       coach: "Coach Ahmed", done: true  },
  { id: 4, icon: "⚡", name: "Plank Hold",               detail: "3 rounds × 60 secs",    coach: "Coach Ahmed", done: false },
  { id: 5, icon: "🧘", name: "Static Stretching",        detail: "10 mins · Cool-down",    coach: "Coach Ahmed", done: false },
];

const DIET = [
  { id: 1, icon: "🌾", name: "Oats with Banana",         detail: "350 kcal · Carbs & Fiber",  coach: "Coach Nadia", done: true  },
  { id: 2, icon: "🥛", name: "Protein Shake",            detail: "180 kcal · 30g Protein",    coach: "Coach Nadia", done: true  },
  { id: 3, icon: "🍗", name: "Grilled Chicken Bowl",     detail: "520 kcal · High Protein",   coach: "Coach Nadia", done: false },
  { id: 4, icon: "🥜", name: "Almonds & Apple",          detail: "220 kcal · Healthy Fats",   coach: "Coach Nadia", done: false },
  { id: 5, icon: "🐟", name: "Salmon with Greens",       detail: "480 kcal · Omega-3 Rich",   coach: "Coach Nadia", done: false },
];

// ─── QR matrix ──────────────────────────────────────────────────────────────
function buildQR(): boolean[][] {
  const N = 25;
  const g: boolean[][] = Array.from({ length: N }, () => new Array<boolean>(N).fill(false));

  const finder = (r: number, c: number) => {
    for (let dr = 0; dr < 7; dr++) {
      for (let dc = 0; dc < 7; dc++) {
        if (r + dr < N && c + dc < N) {
          const border = dr === 0 || dr === 6 || dc === 0 || dc === 6;
          const core   = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
          g[r + dr][c + dc] = border || core;
        }
      }
    }
  };
  finder(0, 0); finder(0, N - 7); finder(N - 7, 0);

  for (let i = 8; i < N - 8; i++) { g[6][i] = i % 2 === 0; g[i][6] = i % 2 === 0; }

  for (let dr = -2; dr <= 2; dr++)
    for (let dc = -2; dc <= 2; dc++) {
      const b = Math.abs(dr) === 2 || Math.abs(dc) === 2;
      g[16 + dr][16 + dc] = b || (dr === 0 && dc === 0);
    }

  const reserved = (r: number, c: number) =>
    (r < 8 && (c < 8 || c >= N - 8)) ||
    (r >= N - 8 && c < 8) ||
    r === 6 || c === 6 ||
    (r >= 14 && r <= 18 && c >= 14 && c <= 18);

  let s = 0x1a2b3c4d;
  const rnd = () => { s ^= s << 13; s ^= s >> 17; s ^= s << 5; return (s >>> 0) / 4294967295; };

  for (let r = 0; r < N; r++)
    for (let c = 0; c < N; c++)
      if (!reserved(r, c)) g[r][c] = rnd() > 0.42;

  return g;
}
const QR_MATRIX = buildQR();

// ─── sub-components ──────────────────────────────────────────────────────────
function QRGraphic({ size = 140, dark = "#0A0A0A" }: { size?: number; dark?: string }) {
  const cell = size / QR_MATRIX.length;
  return (
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} style={{ display: "block" }}>
      {QR_MATRIX.flatMap((row, r) =>
        row.map((on, c) =>
          on ? <rect key={`${r}-${c}`} x={c * cell} y={r * cell} width={cell} height={cell} fill={dark} /> : null
        )
      )}
    </svg>
  );
}

function Ring({ days, total, color, size = 92 }: { days: number; total: number; color: string; size?: number }) {
  const sw = 7, r = (size - sw) / 2, circ = 2 * Math.PI * r;
  const offset = circ - Math.min(days / total, 1) * circ;
  const cx = size / 2;
  return (
    <div className="relative flex-shrink-0" style={{ width: size, height: size }}>
      <svg width={size} height={size} className="absolute inset-0">
        <circle cx={cx} cy={cx} r={r} fill="none" stroke={C.card2} strokeWidth={sw} />
        <circle cx={cx} cy={cx} r={r} fill="none" stroke={color} strokeWidth={sw}
          strokeDasharray={circ} strokeDashoffset={offset} strokeLinecap="round"
          transform={`rotate(-90 ${cx} ${cx})`}
          style={{ filter: `drop-shadow(0 0 6px ${color}aa)` }}
        />
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span style={{ fontSize: 22, fontWeight: 700, color: "#fff", lineHeight: 1, fontFamily: "'Rajdhani', sans-serif" }}>{days}</span>
        <span style={{ fontSize: 9, color: C.muted, marginTop: 2 }}>days left</span>
      </div>
    </div>
  );
}

function StatusBar() {
  return (
    <div className="flex items-center justify-between" style={{ padding: "10px 18px 4px" }}>
      <span style={{ fontSize: 12, fontWeight: 600, color: "#fff" }}>9:41</span>
      <div className="flex items-center gap-1.5">
        <svg width="17" height="12" viewBox="0 0 17 12" fill="none">
          <rect x="0"    y="7" width="3"   height="5" rx="0.8" fill="white" />
          <rect x="4.5"  y="4" width="3"   height="8" rx="0.8" fill="white" />
          <rect x="9"    y="1" width="3"   height="11" rx="0.8" fill="white" />
          <rect x="13.5" y="0" width="3.5" height="12" rx="0.8" fill="white" fillOpacity="0.3" />
        </svg>
        <svg width="16" height="11" viewBox="0 0 16 11" fill="none">
          <path d="M8 3.5C9.9 3.5 11.6 4.3 12.9 5.6l1.3-1.3C12.5 2.6 10.4 1.5 8 1.5S3.5 2.6 1.8 4.3L3.1 5.6C4.4 4.3 6.1 3.5 8 3.5z" fill="white"/>
          <path d="M8 6C9.3 6 10.4 6.5 11.2 7.4l1.3-1.3C11.2 4.8 9.7 4 8 4S4.8 4.8 3.5 6.1L4.8 7.4C5.6 6.5 6.7 6 8 6z" fill="white"/>
          <circle cx="8" cy="9.5" r="1.5" fill="white"/>
        </svg>
        <div className="flex items-center">
          <div className="rounded-sm border flex items-center p-0.5" style={{ width: 26, height: 13, borderColor: "rgba(255,255,255,0.55)" }}>
            <div className="rounded-sm" style={{ width: 17, height: 8, background: "#4CD964" }} />
          </div>
          <div className="rounded-r-sm" style={{ width: 2, height: 6, background: "rgba(255,255,255,0.45)" }} />
        </div>
      </div>
    </div>
  );
}

function DynamicIsland() {
  return (
    <div className="flex justify-center" style={{ paddingTop: 12 }}>
      <div style={{ width: 104, height: 30, borderRadius: 20, background: "#000" }} />
    </div>
  );
}

function HomeBar() {
  return (
    <div className="flex justify-center" style={{ paddingBottom: 8, paddingTop: 4 }}>
      <div style={{ width: 110, height: 4, borderRadius: 2, background: "rgba(255,255,255,0.22)" }} />
    </div>
  );
}

function BottomNav({ active, onNav }: { active: string; onNav: (s: string) => void }) {
  const tabs = [
    { id: "home",     Icon: Home,     label: "Home" },
    { id: "schedule", Icon: Calendar, label: "Schedule" },
    { id: "qr",       Icon: QrCode,   label: "QR" },
    { id: "profile",  Icon: User,     label: "Profile" },
  ];
  return (
    <div className="flex items-center" style={{ borderTop: `1px solid ${C.card2}`, background: "#111113", paddingTop: 7, paddingBottom: 7 }}>
      {tabs.map(({ id, Icon, label }) => {
        const on = active === id;
        return (
          <button key={id} onClick={() => onNav(id)} className="flex flex-col items-center justify-center flex-1 gap-0.5">
            <Icon size={19} color={on ? C.orange : C.muted} strokeWidth={on ? 2.5 : 1.8} />
            <span style={{ fontSize: 9, color: on ? C.orange : C.muted, fontWeight: on ? 600 : 400 }}>{label}</span>
          </button>
        );
      })}
    </div>
  );
}

function PhoneShell({ children }: { children: ReactNode }) {
  return (
    <div style={{
      width: 300, height: 642, borderRadius: 50, flexShrink: 0,
      background: "linear-gradient(160deg, #3a3a3a 0%, #1c1c1c 55%, #3a3a3a 100%)",
      padding: 4,
      boxShadow: "0 50px 100px rgba(0,0,0,0.85), 0 0 0 1px rgba(255,255,255,0.06), inset 0 1px 0 rgba(255,255,255,0.14)",
      position: "relative",
    }}>
      {/* side buttons */}
      {[{ t: 90, h: 26 }, { t: 126, h: 54 }, { t: 190, h: 54 }].map(({ t, h }, i) => (
        <div key={i} style={{ position: "absolute", left: -3, top: t, width: 3, height: h, borderRadius: "3px 0 0 3px", background: "#2a2a2a" }} />
      ))}
      <div style={{ position: "absolute", right: -3, top: 148, width: 3, height: 74, borderRadius: "0 3px 3px 0", background: "#2a2a2a" }} />
      {/* screen */}
      <div style={{ width: "100%", height: "100%", borderRadius: 46, overflow: "hidden", background: C.bg, display: "flex", flexDirection: "column" }}>
        {children}
      </div>
    </div>
  );
}

// ─── screens ─────────────────────────────────────────────────────────────────
function HomeScreen({ onNav }: { onNav: (s: string) => void }) {
  const sc = MEMBER.status === "active" ? C.green : MEMBER.status === "expiring" ? C.yellow : C.red;
  const sl = MEMBER.status === "active" ? "Active" : MEMBER.status === "expiring" ? "Expiring Soon" : "Expired";

  return (
    <div className="flex flex-col h-full" style={{ background: C.bg, fontFamily: "'DM Sans', sans-serif" }}>
      <DynamicIsland />
      <StatusBar />

      <div className="flex-1 overflow-y-auto flex flex-col gap-2.5" style={{ padding: "8px 14px 6px", scrollbarWidth: "none" }}>
        {/* header */}
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="flex items-center justify-center font-bold text-white flex-shrink-0"
              style={{ width: 40, height: 40, borderRadius: 20, background: `linear-gradient(135deg, ${C.orange} 0%, #FF8A50 100%)`, fontSize: 14 }}>
              SK
            </div>
            <div>
              <p style={{ fontSize: 10, color: C.muted, marginBottom: 1 }}>Good Morning 👋</p>
              <p style={{ fontSize: 14, fontWeight: 600, color: "#fff", lineHeight: 1.2 }}>{MEMBER.name}</p>
            </div>
          </div>
          <div style={{ position: "relative" }}>
            <div className="flex items-center justify-center" style={{ width: 36, height: 36, borderRadius: 18, background: C.card }}>
              <Bell size={16} color="#fff" />
            </div>
            <div style={{ position: "absolute", top: 8, right: 8, width: 8, height: 8, borderRadius: 4, background: C.orange, border: `2px solid ${C.bg}` }} />
          </div>
        </div>

        {/* membership card */}
        <div style={{ background: C.card, borderRadius: 20, padding: "14px 14px 12px", boxShadow: `0 0 28px ${sc}1a` }}>
          <p style={{ fontSize: 9, color: C.muted, textTransform: "uppercase", letterSpacing: "0.09em", marginBottom: 10 }}>Membership Status</p>
          <div className="flex items-center gap-3">
            <Ring days={MEMBER.daysRemaining} total={MEMBER.totalDays} color={sc} size={90} />
            <div className="flex-1 min-w-0">
              <div className="inline-flex items-center gap-1 rounded-full" style={{ padding: "3px 8px", background: `${sc}28`, marginBottom: 6 }}>
                <div style={{ width: 6, height: 6, borderRadius: 3, background: sc }} />
                <span style={{ fontSize: 10, fontWeight: 600, color: sc }}>{sl}</span>
              </div>
              <p style={{ fontSize: 13, fontWeight: 600, color: "#fff", marginBottom: 2 }}>{MEMBER.plan}</p>
              <p style={{ fontSize: 10, color: C.muted }}>Expires {MEMBER.expiryDate}</p>
              <div style={{ marginTop: 8, height: 4, borderRadius: 2, background: C.card2 }}>
                <div style={{ height: "100%", borderRadius: 2, width: `${(MEMBER.daysRemaining / MEMBER.totalDays) * 100}%`, background: sc, boxShadow: `0 0 8px ${sc}99` }} />
              </div>
              <p style={{ fontSize: 9, color: C.dim, marginTop: 4 }}>{MEMBER.daysRemaining}/{MEMBER.totalDays} days remaining</p>
            </div>
          </div>
        </div>

        {/* QR preview card */}
        <button onClick={() => onNav("qr")} className="flex items-center gap-3 w-full text-left"
          style={{ background: C.card, borderRadius: 18, padding: "12px 14px", boxShadow: `0 0 18px ${C.orange}0d` }}>
          <div className="flex items-center justify-center flex-shrink-0" style={{ width: 52, height: 52, borderRadius: 12, background: "#fff" }}>
            <QRGraphic size={40} dark={C.bg} />
          </div>
          <div className="flex-1">
            <p style={{ fontSize: 13, fontWeight: 600, color: "#fff" }}>My QR Code</p>
            <p style={{ fontSize: 10, color: C.muted, marginTop: 2 }}>Show at Reception</p>
          </div>
          <ChevronRight size={15} color={C.muted} />
        </button>

        {/* quick stats */}
        <div className="grid grid-cols-2 gap-2.5">
          {[
            { icon: <Zap size={11} color={C.orange} />, label: "This Month's Visits", value: MEMBER.visits, sub: "sessions" },
            { icon: <Flame size={11} color={C.orange} />, label: "Streak", value: MEMBER.streak, sub: "days in a row 🔥" },
          ].map(({ icon, label, value, sub }) => (
            <div key={label} style={{ background: C.card, borderRadius: 16, padding: "12px 12px" }}>
              <div className="flex items-center gap-1 mb-1">
                {icon}
                <span style={{ fontSize: 9, color: C.muted, textTransform: "uppercase", letterSpacing: "0.06em" }}>{label}</span>
              </div>
              <p style={{ fontSize: 28, fontWeight: 700, color: "#fff", lineHeight: 1, fontFamily: "'Rajdhani', sans-serif" }}>{value}</p>
              <p style={{ fontSize: 9, color: C.dim, marginTop: 3 }}>{sub}</p>
            </div>
          ))}
        </div>

        {/* next session teaser */}
        <div style={{ background: C.card, borderRadius: 16, padding: "12px 14px" }}>
          <p style={{ fontSize: 9, color: C.muted, textTransform: "uppercase", letterSpacing: "0.09em", marginBottom: 8 }}>Next Session</p>
          <div className="flex items-center justify-between">
            <div>
              <p style={{ fontSize: 12, fontWeight: 600, color: "#fff" }}>Ladies Morning Yoga</p>
              <p style={{ fontSize: 10, color: C.muted, marginTop: 2 }}>Tomorrow · 9:00 – 10:00 AM</p>
            </div>
            <button onClick={() => onNav("schedule")}
              style={{ background: C.orange, color: "#fff", borderRadius: 10, padding: "6px 13px", fontSize: 10, fontWeight: 600 }}>
              View
            </button>
          </div>
        </div>
      </div>

      <BottomNav active="home" onNav={onNav} />
      <HomeBar />
    </div>
  );
}

function QRScreen({ onNav }: { onNav: (s: string) => void }) {
  const sc  = MEMBER.status === "active" ? C.green : C.red;
  const sl  = MEMBER.status === "active" ? "Active Member" : "Expired";

  return (
    <div className="flex flex-col h-full" style={{ background: C.bg, fontFamily: "'DM Sans', sans-serif" }}>
      <DynamicIsland />
      <StatusBar />

      <div className="flex items-center gap-2" style={{ padding: "6px 14px 0" }}>
        <button onClick={() => onNav("home")} className="flex items-center justify-center"
          style={{ width: 32, height: 32, borderRadius: 16, background: C.card, flexShrink: 0 }}>
          <ArrowLeft size={15} color="#fff" />
        </button>
        <span style={{ fontSize: 14, fontWeight: 600, color: "#fff" }}>My QR Code</span>
      </div>

      <div className="flex-1 flex flex-col items-center justify-center" style={{ padding: "0 18px" }}>
        {/* glow card */}
        <div className="w-full flex flex-col items-center"
          style={{ background: C.card, borderRadius: 24, padding: "20px 20px 18px", boxShadow: `0 0 60px ${sc}26, 0 0 0 1px ${sc}18` }}>

          <div className="flex items-center gap-1.5 rounded-full" style={{ padding: "5px 13px", background: `${sc}28`, marginBottom: 16 }}>
            <div style={{ width: 7, height: 7, borderRadius: 4, background: sc, animation: "pulse 2s infinite" }} />
            <span style={{ fontSize: 11, fontWeight: 600, color: sc }}>{sl}</span>
          </div>

          <div style={{ background: "#fff", borderRadius: 16, padding: 14, boxShadow: `0 0 40px ${sc}30` }}>
            <QRGraphic size={150} dark={C.bg} />
          </div>

          <div className="text-center mt-4">
            <p style={{ fontSize: 15, fontWeight: 700, color: "#fff" }}>{MEMBER.name}</p>
            <p style={{ fontSize: 11, color: C.muted, marginTop: 3, fontFamily: "monospace", letterSpacing: "0.06em" }}>{MEMBER.id}</p>
          </div>

          <div style={{ width: "100%", height: 1, background: C.card2, margin: "14px 0" }} />

          <div className="flex items-center gap-2">
            <Flame size={13} color={C.orange} />
            <span style={{ fontSize: 10, color: C.muted }}>Pro Fitness Studio · {MEMBER.plan}</span>
          </div>
        </div>

        <p style={{ fontSize: 10, color: "#3a3a3a", marginTop: 14, textAlign: "center" }}>
          Present this at check-in · Refreshes every 30s
        </p>
      </div>

      <HomeBar />
    </div>
  );
}

function ScheduleScreen({ onNav }: { onNav: (s: string) => void }) {
  const [selDay, setSelDay] = useState(2);
  const [booked, setBooked] = useState<Set<number>>(new Set());
  const [toast, setToast] = useState<string | null>(null);

  const book = (slot: typeof SLOTS[0]) => {
    if (slot.booked >= slot.cap || booked.has(slot.id)) return;
    setBooked(prev => new Set([...prev, slot.id]));
    setToast(slot.time);
    setTimeout(() => setToast(null), 3000);
  };

  return (
    <div className="flex flex-col h-full" style={{ background: C.bg, fontFamily: "'DM Sans', sans-serif" }}>
      <DynamicIsland />
      <StatusBar />

      <div className="flex items-center gap-2" style={{ padding: "6px 14px 0" }}>
        <button onClick={() => onNav("home")} className="flex items-center justify-center flex-shrink-0"
          style={{ width: 32, height: 32, borderRadius: 16, background: C.card }}>
          <ArrowLeft size={15} color="#fff" />
        </button>
        <div>
          <p style={{ fontSize: 14, fontWeight: 600, color: "#fff" }}>Ladies Timing</p>
          <p style={{ fontSize: 9, color: C.muted }}>Book your slot</p>
        </div>
      </div>

      {/* day selector */}
      <div className="flex gap-2" style={{ padding: "10px 14px 0", overflowX: "auto", scrollbarWidth: "none" }}>
        {DAYS.map((d, i) => (
          <button key={d} onClick={() => setSelDay(i)}
            style={{ flexShrink: 0, padding: "5px 12px", borderRadius: 12, fontSize: 11, fontWeight: 600,
              background: selDay === i ? C.orange : C.card, color: selDay === i ? "#fff" : C.muted }}>
            {d}
          </button>
        ))}
      </div>

      {/* toast */}
      {toast && (
        <div className="flex items-center gap-2"
          style={{ margin: "8px 14px 0", padding: "8px 12px", borderRadius: 14, background: `${C.green}1e`, border: `1px solid ${C.green}38` }}>
          <div className="flex items-center justify-center flex-shrink-0"
            style={{ width: 20, height: 20, borderRadius: 10, background: C.green }}>
            <Check size={11} color={C.bg} strokeWidth={3} />
          </div>
          <p style={{ fontSize: 10, fontWeight: 500, color: C.green }}>Booked: {toast}</p>
        </div>
      )}

      {/* slots */}
      <div className="flex-1 flex flex-col gap-2" style={{ padding: "8px 14px 6px", overflowY: "auto", scrollbarWidth: "none" }}>
        {SLOTS.map(slot => {
          const full     = slot.booked >= slot.cap;
          const isBooked = booked.has(slot.id);
          const pct      = (slot.booked / slot.cap) * 100;
          const bar      = full ? C.red : pct > 80 ? C.yellow : C.green;

          return (
            <div key={slot.id} style={{ background: C.card, borderRadius: 16, padding: "10px 12px" }}>
              <div className="flex items-center justify-between mb-2">
                <span style={{ fontSize: 12, fontWeight: 600, color: "#fff" }}>{slot.time}</span>
                {full ? (
                  <span style={{ fontSize: 10, fontWeight: 600, color: C.red, background: `${C.red}1e`, padding: "3px 9px", borderRadius: 8 }}>Full</span>
                ) : isBooked ? (
                  <div className="flex items-center gap-1" style={{ background: `${C.green}1e`, padding: "3px 9px", borderRadius: 8 }}>
                    <Check size={9} color={C.green} strokeWidth={3} />
                    <span style={{ fontSize: 10, fontWeight: 600, color: C.green }}>Booked</span>
                  </div>
                ) : (
                  <button onClick={() => book(slot)}
                    style={{ background: C.orange, color: "#fff", padding: "4px 13px", borderRadius: 9, fontSize: 10, fontWeight: 600 }}>
                    Book
                  </button>
                )}
              </div>
              <div className="flex items-center gap-2">
                <div style={{ flex: 1, height: 4, borderRadius: 2, background: C.card2 }}>
                  <div style={{ height: "100%", borderRadius: 2, width: `${pct}%`, background: bar }} />
                </div>
                <span style={{ fontSize: 9, color: C.muted, flexShrink: 0 }}>{slot.booked}/{slot.cap}</span>
              </div>
            </div>
          );
        })}
      </div>

      <HomeBar />
    </div>
  );
}

function PlanScreen({ onNav }: { onNav: (s: string) => void }) {
  const [tab, setTab] = useState<"workout" | "diet">("workout");
  const [doneW, setDoneW] = useState<Set<number>>(new Set(WORKOUT.filter(i => i.done).map(i => i.id)));
  const [doneD, setDoneD] = useState<Set<number>>(new Set(DIET.filter(i => i.done).map(i => i.id)));

  const toggle = (id: number) => {
    const setter = tab === "workout" ? setDoneW : setDoneD;
    setter(prev => { const n = new Set(prev); n.has(id) ? n.delete(id) : n.add(id); return n; });
  };

  const items   = tab === "workout" ? WORKOUT : DIET;
  const doneSet = tab === "workout" ? doneW : doneD;
  const doneN   = doneSet.size;

  return (
    <div className="flex flex-col h-full" style={{ background: C.bg, fontFamily: "'DM Sans', sans-serif" }}>
      <DynamicIsland />
      <StatusBar />

      <div className="flex items-center gap-2" style={{ padding: "6px 14px 0" }}>
        <button onClick={() => onNav("home")} className="flex items-center justify-center flex-shrink-0"
          style={{ width: 32, height: 32, borderRadius: 16, background: C.card }}>
          <ArrowLeft size={15} color="#fff" />
        </button>
        <div>
          <p style={{ fontSize: 14, fontWeight: 600, color: "#fff" }}>My Plan</p>
          <p style={{ fontSize: 9, color: C.muted }}>{"Today's schedule"}</p>
        </div>
      </div>

      {/* tabs */}
      <div className="flex" style={{ borderBottom: `1px solid ${C.card2}`, margin: "8px 14px 0" }}>
        {(["workout", "diet"] as const).map(t => (
          <button key={t} onClick={() => setTab(t)}
            style={{ flex: 1, padding: "8px 0", fontSize: 12, fontWeight: 600,
              color: tab === t ? C.orange : C.muted,
              borderBottom: tab === t ? `2px solid ${C.orange}` : "2px solid transparent",
              marginBottom: -1 }}>
            {t === "workout" ? "💪 Workout" : "🥗 Diet"}
          </button>
        ))}
      </div>

      <div className="flex-1 flex flex-col gap-2" style={{ padding: "8px 14px 6px", overflowY: "auto", scrollbarWidth: "none" }}>
        {items.map(item => {
          const done = doneSet.has(item.id);
          return (
            <div key={item.id} className="flex items-center gap-2.5"
              style={{ background: C.card, borderRadius: 16, padding: "10px 12px", opacity: done ? 0.65 : 1 }}>
              <div className="flex items-center justify-center flex-shrink-0"
                style={{ width: 36, height: 36, borderRadius: 10, background: C.card2, fontSize: 17 }}>
                {item.icon}
              </div>
              <div className="flex-1 min-w-0">
                <p style={{ fontSize: 12, fontWeight: 600, color: "#fff",
                  textDecoration: done ? "line-through" : "none",
                  whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>
                  {item.name}
                </p>
                <p style={{ fontSize: 10, color: C.muted, marginTop: 1 }}>{item.detail}</p>
                <p style={{ fontSize: 9, color: C.dim, marginTop: 1 }}>{item.coach}</p>
              </div>
              <button onClick={() => toggle(item.id)} className="flex items-center justify-center flex-shrink-0"
                style={{ width: 24, height: 24, borderRadius: 12,
                  background: done ? C.green : "transparent",
                  border: done ? "none" : `1.5px solid ${C.card3}` }}>
                {done && <Check size={12} color={C.bg} strokeWidth={3} />}
              </button>
            </div>
          );
        })}

        {/* progress summary */}
        <div style={{ background: C.card, borderRadius: 14, padding: "10px 12px" }}>
          <div className="flex items-center justify-between mb-2">
            <span style={{ fontSize: 10, color: C.muted }}>{tab === "workout" ? "Workout" : "Nutrition"} Progress</span>
            <span style={{ fontSize: 10, fontWeight: 600, color: C.orange }}>{doneN}/{items.length} done</span>
          </div>
          <div style={{ height: 5, borderRadius: 3, background: C.card2 }}>
            <div style={{ height: "100%", borderRadius: 3, width: `${(doneN / items.length) * 100}%`,
              background: C.orange, boxShadow: `0 0 8px ${C.orange}80` }} />
          </div>
        </div>
      </div>

      <HomeBar />
    </div>
  );
}

// ─── app ─────────────────────────────────────────────────────────────────────
export default function App() {
  const screens = [
    { label: "Home",           node: <HomeScreen     onNav={() => {}} /> },
    { label: "QR Code",        node: <QRScreen       onNav={() => {}} /> },
    { label: "Ladies Timing",  node: <ScheduleScreen onNav={() => {}} /> },
    { label: "My Plan",        node: <PlanScreen     onNav={() => {}} /> },
  ];

  return (
    <div className="min-h-screen flex flex-col items-center" style={{
      background: "radial-gradient(ellipse at 50% 30%, #0e0e14 0%, #050507 100%)",
      paddingTop: 40, paddingBottom: 48,
    }}>
      {/* branding header */}
      <div className="text-center mb-10">
        <div className="flex items-center justify-center gap-2 mb-2">
          <Flame size={18} color={C.orange} />
          <span style={{ fontSize: 19, fontWeight: 700, color: "#fff", letterSpacing: "0.14em", fontFamily: "'Rajdhani', sans-serif" }}>
            PRO FITNESS STUDIO
          </span>
          <Flame size={18} color={C.orange} />
        </div>
        <p style={{ fontSize: 11, color: C.muted, letterSpacing: "0.06em" }}>Member App · 4-Screen Preview</p>
      </div>

      {/* 4 phones */}
      <div className="flex gap-6" style={{ overflowX: "auto", padding: "6px 48px 24px", scrollbarWidth: "none", maxWidth: "100%", width: "100%" }}>
        {screens.map(({ label, node }) => (
          <div key={label} className="flex flex-col items-center gap-3 flex-shrink-0">
            <span style={{ fontSize: 10, color: C.muted, textTransform: "uppercase", letterSpacing: "0.14em", fontWeight: 500 }}>
              {label}
            </span>
            <PhoneShell>{node}</PhoneShell>
          </div>
        ))}
      </div>

      <p style={{ fontSize: 10, color: "#2a2a2e", marginTop: 8 }}>← Scroll to view all screens</p>
    </div>
  );
}
