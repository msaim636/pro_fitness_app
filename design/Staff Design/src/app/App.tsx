import React, { useState } from "react";
import { AreaChart, Area, ResponsiveContainer, XAxis, Tooltip } from "recharts";
import {
  Bell, Home, Users, QrCode, User, ArrowLeft,
  Search, CheckCircle, AlertTriangle, XCircle,
  ChevronRight, Plus, SlidersHorizontal, Zap,
} from "lucide-react";

// ── Design tokens ────────────────────────────────────────────────
const T = {
  bg:     "#0A0A0A",
  card:   "#1C1C1E",
  card2:  "#252528",
  border: "#2C2C2E",
  orange: "#FF5722",
  green:  "#A8E063",
  yellow: "#FFD54F",
  red:    "#FF3B30",
  white:  "#FFFFFF",
  muted:  "#8E8E93",
  dim:    "#AEAEB2",
} as const;

// ── Shared components ────────────────────────────────────────────

function StatusBar() {
  return (
    <div style={{
      display: "flex", justifyContent: "space-between", alignItems: "center",
      paddingTop: 16, paddingLeft: 24, paddingRight: 22, height: 50,
      position: "relative", zIndex: 5,
    }}>
      <span style={{ color: T.white, fontSize: 14, fontWeight: 700 }}>9:41</span>
      <div style={{ width: 100 }} />
      <div style={{ display: "flex", gap: 5, alignItems: "center" }}>
        <div style={{ display: "flex", gap: 2, alignItems: "flex-end" }}>
          {[4, 6, 8, 10].map((h, i) => (
            <div key={i} style={{ width: 3, height: h, background: T.white, borderRadius: 1 }} />
          ))}
        </div>
        <div style={{ display: "flex", alignItems: "center" }}>
          <div style={{
            width: 22, height: 11, border: `1.5px solid ${T.white}`, borderRadius: 3,
            padding: "1.5px 2px", display: "flex", alignItems: "center",
          }}>
            <div style={{ width: "75%", height: "100%", background: T.white, borderRadius: 1 }} />
          </div>
          <div style={{ width: 2, height: 5, background: `${T.white}80`, borderRadius: "0 1px 1px 0", marginLeft: 1 }} />
        </div>
      </div>
    </div>
  );
}

function DynamicIsland() {
  return (
    <div style={{
      position: "absolute", top: 14, left: "50%", transform: "translateX(-50%)",
      width: 116, height: 34, background: "#000", borderRadius: 20, zIndex: 10,
      pointerEvents: "none",
    }} />
  );
}

function BottomNav({ active = "home", onNavigate }: { active?: string; onNavigate?: (id: string) => void }) {
  const tabs = [
    { id: "home",    icon: Home,  label: "Home"     },
    { id: "members", icon: Users, label: "Members"  },
    { id: "checkin", icon: QrCode, label: "Check-in" },
    { id: "profile", icon: User,  label: "Profile"  },
  ];
  return (
    <div style={{
      display: "flex", justifyContent: "space-around", alignItems: "center",
      padding: "10px 0 22px",
      background: T.card, borderTop: `1px solid ${T.border}`,
    }}>
      {tabs.map(tab => (
        <button
          key={tab.id}
          onClick={() => onNavigate?.(tab.id)}
          style={{
            display: "flex", flexDirection: "column", alignItems: "center", gap: 3,
            background: "none", border: "none", cursor: "pointer", padding: "4px 14px",
          }}
        >
          <tab.icon
            size={22}
            color={active === tab.id ? T.orange : T.muted}
            strokeWidth={active === tab.id ? 2.5 : 1.8}
          />
          <span style={{
            fontSize: 10,
            color: active === tab.id ? T.orange : T.muted,
            fontWeight: active === tab.id ? 600 : 400,
          }}>{tab.label}</span>
        </button>
      ))}
    </div>
  );
}

function Ring({ size = 88, progress = 0.75, color = T.orange, label = "", value = "", sub = "" }:
  { size?: number; progress?: number; color?: string; label?: string; value?: string; sub?: string }) {
  const sw = 9;
  const r = (size - sw) / 2;
  const circ = 2 * Math.PI * r;
  const dash = circ * Math.min(progress, 1);
  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 6 }}>
      <div style={{ position: "relative", width: size, height: size }}>
        <svg width={size} height={size} style={{ transform: "rotate(-90deg)", display: "block" }}>
          <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke={T.border} strokeWidth={sw} />
          <circle
            cx={size / 2} cy={size / 2} r={r} fill="none"
            stroke={color} strokeWidth={sw}
            strokeDasharray={`${dash} ${circ}`}
            strokeLinecap="round"
            style={{ filter: `drop-shadow(0 0 6px ${color}99)` }}
          />
        </svg>
        <div style={{
          position: "absolute", inset: 0, display: "flex", flexDirection: "column",
          alignItems: "center", justifyContent: "center",
        }}>
          <span style={{
            color: T.white, fontWeight: 800, fontSize: 16,
            fontFamily: "'Barlow Condensed', sans-serif", lineHeight: 1,
          }}>{value}</span>
          {sub && <span style={{ color: T.muted, fontSize: 9, marginTop: 2 }}>{sub}</span>}
        </div>
      </div>
      <span style={{ color: T.muted, fontSize: 11 }}>{label}</span>
    </div>
  );
}

function Tag({ label, color }: { label: string; color: string }) {
  return (
    <span style={{
      background: color + "22", color,
      borderRadius: 6, padding: "2px 7px", fontSize: 10, fontWeight: 600,
    }}>{label}</span>
  );
}

// ── Screen 1: Dashboard ──────────────────────────────────────────

const weeklyData = [
  { day: "Mon", v: 45 }, { day: "Tue", v: 72 }, { day: "Wed", v: 58 },
  { day: "Thu", v: 89 }, { day: "Fri", v: 76 }, { day: "Sat", v: 95 }, { day: "Sun", v: 62 },
];

function DashboardScreen({ onNavigate }: { onNavigate?: (id: string) => void }) {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column", background: T.bg, overflowY: "auto" }}>
      <DynamicIsland />
      <StatusBar />

      {/* Header */}
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "4px 20px 16px" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
          <div style={{
            width: 44, height: 44, borderRadius: "50%", overflow: "hidden",
            border: `2.5px solid ${T.orange}`, flexShrink: 0,
            boxShadow: `0 0 16px ${T.orange}55`,
          }}>
            <img
              src="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=88&h=88&fit=crop&auto=format"
              alt="Hasham profile"
              style={{ width: "100%", height: "100%", objectFit: "cover" }}
            />
          </div>
          <div>
            <p style={{ color: T.muted, fontSize: 12, margin: 0, lineHeight: 1.4 }}>Good Morning,</p>
            <p style={{ color: T.white, fontSize: 17, fontWeight: 700, margin: 0 }}>Hasham 👋</p>
          </div>
        </div>
        <div style={{ position: "relative" }}>
          <button style={{
            background: T.card, border: "none", borderRadius: 12,
            width: 42, height: 42, cursor: "pointer",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}>
            <Bell size={20} color={T.white} />
          </button>
          <div style={{
            position: "absolute", top: 8, right: 8, width: 9, height: 9,
            background: T.orange, borderRadius: "50%", border: `2px solid ${T.bg}`,
          }} />
        </div>
      </div>

      {/* Progress Rings */}
      <div style={{ background: T.card, borderRadius: 20, margin: "0 16px 14px", padding: "14px 10px 18px" }}>
        <p style={{ color: T.muted, fontSize: 10, textTransform: "uppercase", letterSpacing: 1.2, margin: "0 4px 14px" }}>
          Today's Overview
        </p>
        <div style={{ display: "flex", justifyContent: "space-around" }}>
          <Ring size={84} progress={0.73} color={T.orange} label="Check-ins" value="87" sub="/ 120" />
          <Ring size={84} progress={0.85} color={T.green}  label="Revenue"   value="85%" />
          <Ring size={84} progress={0.63} color={T.yellow} label="Renewals"  value="63%" />
        </div>
      </div>

      {/* Chart */}
      <div style={{ background: T.card, borderRadius: 20, margin: "0 16px 14px", padding: "14px 12px 10px" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 10 }}>
          <p style={{ color: T.white, fontSize: 14, fontWeight: 600, margin: 0 }}>Weekly Check-ins</p>
          <span style={{ color: T.orange, fontSize: 12, fontWeight: 500 }}>This Week</span>
        </div>
        <div style={{ filter: `drop-shadow(0 0 12px ${T.orange}55)` }}>
          <ResponsiveContainer width="100%" height={96}>
            <AreaChart data={weeklyData} margin={{ top: 4, right: 4, bottom: 0, left: -24 }}>
              <defs>
                <linearGradient id="ogGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%"  stopColor={T.orange} stopOpacity={0.4} />
                  <stop offset="95%" stopColor={T.orange} stopOpacity={0}   />
                </linearGradient>
              </defs>
              <XAxis dataKey="day" tick={{ fill: T.muted, fontSize: 9 }} axisLine={false} tickLine={false} />
              <Tooltip
                contentStyle={{ background: T.card2, border: "none", borderRadius: 10, color: T.white, fontSize: 11 }}
                itemStyle={{ color: T.orange }}
                cursor={false}
              />
              <Area type="monotone" dataKey="v" stroke={T.orange} strokeWidth={2.5} fill="url(#ogGrad)" dot={false} />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Members card */}
      <div style={{ background: T.card, borderRadius: 20, margin: "0 16px 16px", padding: "16px" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <div>
            <p style={{ color: T.muted, fontSize: 11, margin: 0, textTransform: "uppercase", letterSpacing: 0.5 }}>Total Active</p>
            <div style={{ display: "flex", alignItems: "baseline", gap: 6, marginTop: 2 }}>
              <span style={{
                color: T.white, fontSize: 36, fontWeight: 800,
                fontFamily: "'Barlow Condensed', sans-serif", letterSpacing: -1, lineHeight: 1,
              }}>142</span>
              <span style={{ color: T.muted, fontSize: 13 }}>members</span>
            </div>
          </div>
          <button
            onClick={() => onNavigate?.("members")}
            style={{
              background: T.orange, border: "none", borderRadius: 14, padding: "11px 18px",
              color: T.white, fontWeight: 700, fontSize: 13, cursor: "pointer",
              boxShadow: `0 4px 20px ${T.orange}55`,
            }}
          >View Details</button>
        </div>
      </div>

      <div style={{ flex: 1 }} />
      <BottomNav active="home" onNavigate={onNavigate} />
    </div>
  );
}

// ── Screen 2: Members List ────────────────────────────────────────

const MEMBERS = [
  { id: 1, name: "Ali Hassan",    sub: "Monthly Plan",        initials: "AH", color: T.orange,
    tags: [{ label: "Monthly", color: T.orange }, { label: "Active", color: T.green }] },
  { id: 2, name: "Fatima Khan",   sub: "Expires in 3 days",   initials: "FK", color: T.yellow,
    tags: [{ label: "Ladies", color: T.green }, { label: "Monthly", color: T.orange }, { label: "Expiring", color: T.yellow }] },
  { id: 3, name: "Sara Ahmed",    sub: "Expired 2 days ago",  initials: "SA", color: T.red,
    tags: [{ label: "Ladies", color: T.green }, { label: "Expired", color: T.red }] },
  { id: 4, name: "Ahmed Raza",    sub: "Premium Plan",        initials: "AR", color: T.green,
    tags: [{ label: "Monthly", color: T.orange }, { label: "Active", color: T.green }] },
  { id: 5, name: "Zara Malik",    sub: "Expires today",       initials: "ZM", color: T.yellow,
    tags: [{ label: "Ladies", color: T.green }, { label: "Expiring", color: T.yellow }] },
  { id: 6, name: "Bilal Qureshi", sub: "Quarterly Plan",      initials: "BQ", color: T.orange,
    tags: [{ label: "Monthly", color: T.orange }, { label: "Active", color: T.green }] },
];

function MembersScreen({ onNavigate }: { onNavigate?: (id: string) => void }) {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column", background: T.bg }}>
      <DynamicIsland />
      <StatusBar />

      {/* Header */}
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "4px 20px 14px" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
          <button onClick={() => onNavigate?.("home")}
            style={{ background: "none", border: "none", cursor: "pointer", display: "flex", padding: 4 }}>
            <ArrowLeft size={22} color={T.white} />
          </button>
          <h1 style={{ color: T.white, fontSize: 20, fontWeight: 700, margin: 0 }}>Members</h1>
        </div>
        <button style={{ background: "none", border: "none", cursor: "pointer", color: T.orange, fontSize: 15, fontWeight: 600 }}>
          Edit
        </button>
      </div>

      {/* Search bar */}
      <div style={{ display: "flex", gap: 10, padding: "0 16px 14px" }}>
        <div style={{
          flex: 1, background: T.card, borderRadius: 14,
          display: "flex", alignItems: "center", gap: 10, padding: "0 14px",
        }}>
          <Search size={16} color={T.muted} />
          <input
            placeholder="Search members..."
            style={{
              background: "none", border: "none", outline: "none",
              color: T.white, fontSize: 14, flex: 1, padding: "12px 0",
            }}
          />
        </div>
        <button style={{
          background: T.orange, border: "none", borderRadius: 14, padding: "0 14px",
          cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center",
          boxShadow: `0 4px 16px ${T.orange}45`,
        }}>
          <SlidersHorizontal size={18} color={T.white} />
        </button>
      </div>

      {/* List */}
      <div style={{ flex: 1, overflowY: "auto", padding: "0 16px" }}>
        <p style={{ color: T.muted, fontSize: 10, textTransform: "uppercase", letterSpacing: 1, margin: "0 0 10px" }}>
          All Members · {MEMBERS.length}
        </p>
        {MEMBERS.map((m) => (
          <div key={m.id} style={{
            background: T.card, borderRadius: 16, padding: "12px 14px", marginBottom: 10,
            display: "flex", alignItems: "center", gap: 12,
          }}>
            <div style={{
              width: 42, height: 42, borderRadius: "50%", flexShrink: 0,
              background: m.color + "22", border: `1.5px solid ${m.color}60`,
              display: "flex", alignItems: "center", justifyContent: "center",
            }}>
              <span style={{ color: m.color, fontSize: 14, fontWeight: 700 }}>{m.initials}</span>
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p style={{ color: T.white, fontSize: 14, fontWeight: 600, margin: "0 0 2px" }}>{m.name}</p>
              <p style={{ color: T.muted, fontSize: 11, margin: "0 0 6px" }}>{m.sub}</p>
              <div style={{ display: "flex", gap: 5, flexWrap: "wrap" }}>
                {m.tags.map((tag, i) => <Tag key={i} {...tag} />)}
              </div>
            </div>
            <ChevronRight size={18} color={T.muted} strokeWidth={1.5} />
          </div>
        ))}
      </div>

      {/* Add button */}
      <div style={{ padding: "12px 16px 10px" }}>
        <button style={{
          width: "100%", background: T.orange, border: "none", borderRadius: 16, padding: "14px",
          color: T.white, fontSize: 15, fontWeight: 700, cursor: "pointer",
          display: "flex", alignItems: "center", justifyContent: "center", gap: 8,
          boxShadow: `0 6px 24px ${T.orange}50`,
        }}>
          <Plus size={20} />Add New Member
        </button>
      </div>
      <BottomNav active="members" onNavigate={onNavigate} />
    </div>
  );
}

// ── Screen 3: QR Check-in ─────────────────────────────────────────

type CheckinStatus = "active" | "expiring" | "expired";

const checkinStates: Record<CheckinStatus, {
  icon: typeof CheckCircle; color: string;
  title: string; sub: string; actionLabel: string;
  memberInfo: { name: string; plan: string; checkins: string } | null;
}> = {
  active: {
    icon: CheckCircle, color: T.green,
    title: "Active Member", sub: "Valid until Sep 30, 2024",
    actionLabel: "Scan Next Member",
    memberInfo: { name: "Fatima Khan", plan: "Ladies Monthly", checkins: "23 / 30" },
  },
  expiring: {
    icon: AlertTriangle, color: T.yellow,
    title: "Expiring Soon", sub: "Membership expires in 3 days",
    actionLabel: "Renew Membership",
    memberInfo: null,
  },
  expired: {
    icon: XCircle, color: T.red,
    title: "Membership Expired", sub: "Expired on Aug 10, 2024",
    actionLabel: "Scan Again",
    memberInfo: null,
  },
};

function CheckinScreen({ onNavigate }: { onNavigate?: (id: string) => void }) {
  const [status, setStatus] = useState<CheckinStatus>("active");
  const cfg = checkinStates[status];
  const StatusIcon = cfg.icon;
  const cycleStatus = () =>
    setStatus(s => s === "active" ? "expiring" : s === "expiring" ? "expired" : "active");

  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column", background: T.bg }}>
      <DynamicIsland />
      <StatusBar />

      {/* Header */}
      <div style={{ display: "flex", alignItems: "center", gap: 10, padding: "4px 20px 8px" }}>
        <button onClick={() => onNavigate?.("home")}
          style={{ background: "none", border: "none", cursor: "pointer", display: "flex", padding: 4 }}>
          <ArrowLeft size={22} color={T.white} />
        </button>
        <h1 style={{ color: T.white, fontSize: 20, fontWeight: 700, margin: 0 }}>Check-in</h1>
      </div>

      <p style={{ color: T.muted, fontSize: 12, textAlign: "center", margin: "4px 20px 16px", lineHeight: 1.5 }}>
        Position member QR code within the frame
      </p>

      {/* QR scanner frame */}
      <div style={{ display: "flex", justifyContent: "center", padding: "0 40px 22px" }}>
        <div style={{ position: "relative", width: "100%", maxWidth: 196 }}>
          {/* Camera view */}
          <div style={{ width: "100%", paddingTop: "100%", position: "relative", background: "#0A0E14", borderRadius: 16, overflow: "hidden" }}>
            {/* Grid lines */}
            <div style={{
              position: "absolute", inset: 0,
              backgroundImage: `linear-gradient(${T.border} 1px, transparent 1px), linear-gradient(90deg, ${T.border} 1px, transparent 1px)`,
              backgroundSize: "24px 24px", opacity: 0.5,
            }} />
            {/* QR placeholder */}
            <div style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center" }}>
              <QrCode size={76} color={`${T.white}15`} />
            </div>
            {/* Scan line */}
            <div style={{
              position: "absolute", left: "8%", right: "8%", height: 2,
              background: `linear-gradient(90deg, transparent, ${T.orange}ee, transparent)`,
              top: "45%",
              boxShadow: `0 0 14px ${T.orange}cc`,
            }} />
          </div>

          {/* Orange corner brackets */}
          {(["tl","tr","bl","br"] as const).map((corner) => (
            <div key={corner} style={{
              position: "absolute",
              top:    corner.startsWith("t") ? -3 : undefined,
              bottom: corner.startsWith("b") ? -3 : undefined,
              left:   corner.endsWith("l")   ? -3 : undefined,
              right:  corner.endsWith("r")   ? -3 : undefined,
              width: 26, height: 26,
              borderTop:    corner.startsWith("t") ? `3px solid ${T.orange}` : undefined,
              borderBottom: corner.startsWith("b") ? `3px solid ${T.orange}` : undefined,
              borderLeft:   corner.endsWith("l")   ? `3px solid ${T.orange}` : undefined,
              borderRight:  corner.endsWith("r")   ? `3px solid ${T.orange}` : undefined,
              borderRadius: corner === "tl" ? "5px 0 0 0" : corner === "tr" ? "0 5px 0 0" : corner === "bl" ? "0 0 0 5px" : "0 0 5px 0",
              filter: `drop-shadow(0 0 5px ${T.orange})`,
            }} />
          ))}
        </div>
      </div>

      {/* Status card */}
      <div style={{
        background: T.card, borderRadius: 20, margin: "0 16px 12px", padding: "16px",
        border: `1.5px solid ${cfg.color}40`,
        boxShadow: `0 0 28px ${cfg.color}20`,
        transition: "border-color 0.3s, box-shadow 0.3s",
      }}>
        <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
          <div style={{
            width: 46, height: 46, borderRadius: "50%", flexShrink: 0,
            background: cfg.color + "22",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}>
            <StatusIcon size={24} color={cfg.color} />
          </div>
          <div style={{ flex: 1 }}>
            <p style={{ color: T.white, fontWeight: 700, fontSize: 15, margin: "0 0 2px" }}>{cfg.title}</p>
            <p style={{ color: T.muted, fontSize: 12, margin: 0 }}>{cfg.sub}</p>
          </div>
          {status === "expiring" && (
            <button style={{
              background: T.yellow, border: "none", borderRadius: 10, padding: "7px 12px",
              color: "#000", fontSize: 12, fontWeight: 700, cursor: "pointer", whiteSpace: "nowrap",
            }}>Renew Now</button>
          )}
        </div>
        {cfg.memberInfo && (
          <div style={{
            display: "flex", gap: 16, marginTop: 14, paddingTop: 12,
            borderTop: `1px solid ${T.border}`,
          }}>
            {[
              { label: "Name",      value: cfg.memberInfo.name     },
              { label: "Plan",      value: cfg.memberInfo.plan     },
              { label: "Check-ins", value: cfg.memberInfo.checkins },
            ].map(item => (
              <div key={item.label}>
                <p style={{ color: T.muted, fontSize: 9, margin: "0 0 2px", textTransform: "uppercase", letterSpacing: 0.5 }}>{item.label}</p>
                <p style={{ color: T.white, fontSize: 12, fontWeight: 600, margin: 0 }}>{item.value}</p>
              </div>
            ))}
          </div>
        )}
      </div>

      <p style={{ color: T.border, fontSize: 10, textAlign: "center", margin: "0 0 8px" }}>
        Tap button to cycle through states
      </p>

      <div style={{ flex: 1 }} />

      {/* Action button */}
      <div style={{ padding: "0 16px 34px" }}>
        <button onClick={cycleStatus} style={{
          width: "100%", background: T.orange, border: "none", borderRadius: 16, padding: "15px",
          color: T.white, fontSize: 15, fontWeight: 700, cursor: "pointer",
          boxShadow: `0 6px 24px ${T.orange}55`,
        }}>{cfg.actionLabel}</button>
      </div>
    </div>
  );
}

// ── Screen 4: Ladies Slot Booking ─────────────────────────────────

const DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

const SLOTS = [
  { time: "6:00 – 7:30 AM",  name: "Early Bird",     booked: 12, total: 15 },
  { time: "9:00 – 10:30 AM", name: "Morning Flow",   booked: 15, total: 15 },
  { time: "12:00 – 1:30 PM", name: "Lunch Session",  booked: 5,  total: 15 },
  { time: "5:00 – 6:30 PM",  name: "Evening Class",  booked: 9,  total: 15 },
  { time: "7:00 – 8:30 PM",  name: "Night Training", booked: 3,  total: 15 },
];

function LadiesScreen({ onNavigate }: { onNavigate?: (id: string) => void }) {
  const [selectedDay, setSelectedDay] = useState(2);

  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column", background: T.bg }}>
      <DynamicIsland />
      <StatusBar />

      {/* Header */}
      <div style={{ display: "flex", alignItems: "center", gap: 10, padding: "4px 20px 12px" }}>
        <button onClick={() => onNavigate?.("home")}
          style={{ background: "none", border: "none", cursor: "pointer", display: "flex", padding: 4 }}>
          <ArrowLeft size={22} color={T.white} />
        </button>
        <div>
          <h1 style={{ color: T.white, fontSize: 20, fontWeight: 700, margin: 0 }}>Ladies Timing</h1>
          <p style={{ color: T.muted, fontSize: 11, margin: 0 }}>Book your preferred slot</p>
        </div>
      </div>

      {/* Day tabs */}
      <div style={{ display: "flex", gap: 8, padding: "0 16px 16px", overflowX: "auto" }}>
        {DAYS.map((day, i) => (
          <button
            key={day}
            onClick={() => setSelectedDay(i)}
            style={{
              background: selectedDay === i ? T.orange : T.card,
              border: "none", borderRadius: 12, padding: "8px 13px", flexShrink: 0,
              color: selectedDay === i ? T.white : T.muted,
              fontSize: 13, fontWeight: selectedDay === i ? 700 : 500,
              cursor: "pointer",
              boxShadow: selectedDay === i ? `0 4px 16px ${T.orange}50` : "none",
              transition: "background 0.2s, box-shadow 0.2s",
            }}
          >{day}</button>
        ))}
      </div>

      {/* Slot list */}
      <div style={{ flex: 1, overflowY: "auto", padding: "0 16px 20px" }}>
        {SLOTS.map((slot, i) => {
          const full = slot.booked >= slot.total;
          const pct  = slot.booked / slot.total;
          const barColor = full ? T.red : pct >= 0.8 ? T.yellow : T.green;
          return (
            <div key={i} style={{
              background: T.card, borderRadius: 18, padding: "14px 16px", marginBottom: 10,
              border: `1px solid ${T.border}`,
            }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: 12 }}>
                <div>
                  <p style={{ color: T.white, fontSize: 15, fontWeight: 700, margin: "0 0 2px" }}>{slot.time}</p>
                  <p style={{ color: T.muted, fontSize: 11, margin: 0 }}>{slot.name}</p>
                </div>
                {full ? (
                  <span style={{
                    background: T.red + "22", color: T.red,
                    borderRadius: 8, padding: "6px 12px", fontSize: 12, fontWeight: 700,
                  }}>Full</span>
                ) : (
                  <button style={{
                    background: T.orange, border: "none", borderRadius: 12, padding: "7px 14px",
                    color: T.white, fontSize: 13, fontWeight: 700, cursor: "pointer",
                  }}>Book Slot</button>
                )}
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
                <div style={{ flex: 1, height: 6, background: T.border, borderRadius: 3, overflow: "hidden" }}>
                  <div style={{
                    width: `${pct * 100}%`, height: "100%",
                    background: barColor, borderRadius: 3,
                    boxShadow: full ? "none" : `0 0 8px ${barColor}80`,
                  }} />
                </div>
                <span style={{ color: T.muted, fontSize: 11, whiteSpace: "nowrap" }}>
                  {slot.booked}/{slot.total}
                </span>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}

// ── iPhone mockup frame ───────────────────────────────────────────

function IPhoneFrame({ children, label, screenNum }: { children: React.ReactNode; label: string; screenNum: string }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 20 }}>
      <div style={{
        width: 292, height: 622,
        borderRadius: 52,
        background: "linear-gradient(158deg, #3d3d3f 0%, #1e1e20 55%, #111113 100%)",
        padding: 3,
        boxShadow: [
          "0 0 0 1px #444",
          "inset 0 0 0 1px #555",
          "0 50px 100px rgba(0,0,0,0.9)",
          "0 10px 40px rgba(0,0,0,0.7)",
        ].join(", "),
        position: "relative",
      }}>
        {/* Left buttons */}
        <div style={{ position: "absolute", left: -3, top: 102, width: 3, height: 26, background: "#4a4a4c", borderRadius: "2px 0 0 2px" }} />
        <div style={{ position: "absolute", left: -3, top: 146, width: 3, height: 52, background: "#4a4a4c", borderRadius: "2px 0 0 2px" }} />
        <div style={{ position: "absolute", left: -3, top: 210, width: 3, height: 52, background: "#4a4a4c", borderRadius: "2px 0 0 2px" }} />
        {/* Right power button */}
        <div style={{ position: "absolute", right: -3, top: 152, width: 3, height: 72, background: "#4a4a4c", borderRadius: "0 2px 2px 0" }} />

        {/* Screen area */}
        <div style={{ width: "100%", height: "100%", borderRadius: 49, overflow: "hidden", background: T.bg, position: "relative" }}>
          {children}
        </div>
      </div>

      {/* Label */}
      <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
        <span style={{
          background: T.orange + "22", color: T.orange,
          borderRadius: 6, padding: "2px 8px", fontSize: 11, fontWeight: 700,
        }}>{screenNum}</span>
        <span style={{ color: T.white, fontSize: 13, fontWeight: 600, letterSpacing: 0.3 }}>{label}</span>
      </div>
    </div>
  );
}

// ── Root App ──────────────────────────────────────────────────────

export default function App() {
  return (
    <>
      <style>{`
        ::-webkit-scrollbar { display: none; }
        * { scrollbar-width: none; -ms-overflow-style: none; }
        input::placeholder { color: #8E8E93; }
      `}</style>
      <div style={{
        minHeight: "100vh",
        background: "#050505",
        backgroundImage: [
          "radial-gradient(ellipse 60% 50% at 10% 10%, rgba(255,87,34,0.08) 0%, transparent 100%)",
          "radial-gradient(ellipse 50% 40% at 90% 90%, rgba(168,224,99,0.05) 0%, transparent 100%)",
          "radial-gradient(ellipse 40% 30% at 50% 50%, rgba(255,87,34,0.03) 0%, transparent 100%)",
        ].join(", "),
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        padding: "52px 24px 72px",
        fontFamily: "'Inter', -apple-system, sans-serif",
      }}>

        {/* Branding header */}
        <div style={{ textAlign: "center", marginBottom: 56 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "center", gap: 14, marginBottom: 12 }}>
            <div style={{
              width: 44, height: 44, background: T.orange, borderRadius: 14,
              display: "flex", alignItems: "center", justifyContent: "center",
              boxShadow: `0 0 32px ${T.orange}70`,
            }}>
              <Zap size={24} color="#fff" fill="#fff" />
            </div>
            <h1 style={{
              color: T.white, fontSize: 30, fontWeight: 800, margin: 0,
              fontFamily: "'Barlow Condensed', sans-serif", letterSpacing: 2.5, textTransform: "uppercase",
            }}>Pro Fitness Studio</h1>
          </div>
          <p style={{ color: T.muted, fontSize: 14, margin: 0, letterSpacing: 0.5 }}>
            Gym Management System &nbsp;·&nbsp; UI Preview &nbsp;·&nbsp; 4 Screens
          </p>
        </div>

        {/* 4 iPhone frames */}
        <div style={{
          display: "flex", gap: 36, flexWrap: "wrap", justifyContent: "center", alignItems: "flex-start",
          maxWidth: 1400, width: "100%",
        }}>
          <IPhoneFrame label="Dashboard"     screenNum="01">
            <DashboardScreen />
          </IPhoneFrame>
          <IPhoneFrame label="Members List"  screenNum="02">
            <MembersScreen />
          </IPhoneFrame>
          <IPhoneFrame label="QR Check-in"   screenNum="03">
            <CheckinScreen />
          </IPhoneFrame>
          <IPhoneFrame label="Ladies Timing" screenNum="04">
            <LadiesScreen />
          </IPhoneFrame>
        </div>

        {/* Footer */}
        <p style={{ color: "#2a2a2a", fontSize: 12, marginTop: 56, letterSpacing: 0.5, textAlign: "center" }}>
          Pro Fitness Studio · Interactive Prototype · Tap buttons to explore each screen
        </p>
      </div>
    </>
  );
}
