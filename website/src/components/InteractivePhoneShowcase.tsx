"use client";

import React, { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import {
  Shield,
  MessageCircle,
  Lock,
  Sparkles,
  CheckCircle2,
  Clock,
  Flame,
} from "lucide-react";
import { PookieMascot, PookieMood } from "./PookieMascot";
import { motionTokens } from "@/lib/motion";

type PhoneTab = "dashboard" | "lock" | "grace" | "quests";

const TABS: { id: PhoneTab; label: string; icon: React.ReactNode }[] = [
  { id: "dashboard", label: "Dashboard", icon: <Sparkles className="h-3.5 w-3.5" /> },
  { id: "lock", label: "Focus Lock", icon: <Lock className="h-3.5 w-3.5" /> },
  { id: "grace", label: "Reply Grace", icon: <MessageCircle className="h-3.5 w-3.5" /> },
  { id: "quests", label: "Quests", icon: <Flame className="h-3.5 w-3.5" /> },
];

export function InteractivePhoneShowcase() {
  const [tab, setTab] = useState<PhoneTab>("dashboard");
  const [graceSeconds, setGraceSeconds] = useState(284);
  const [questDone, setQuestDone] = useState(false);

  const tabMood: Record<PhoneTab, PookieMood> = {
    dashboard: "cheering",
    lock: "shielded",
    grace: "happy",
    quests: questDone ? "dancing" : "calm",
  };

  return (
    <div className="flex flex-col items-center">
      {/* Android Phone Frame */}
      <div className="relative w-full max-w-[330px] rounded-[42px] border-[7px] border-[#17261F] bg-[var(--bg)] p-3.5 shadow-[0_24px_60px_-15px_rgba(23,38,31,0.22)]">
        {/* Top Speaker / Camera Pill */}
        <div className="mx-auto mb-3.5 flex w-24 items-center justify-center gap-2 rounded-full bg-[#17261F] py-1">
          <span className="h-1.5 w-8 rounded-full bg-white/25" />
          <span className="h-2 w-2 rounded-full bg-[#34C789]/75" />
        </div>

        {/* Screen Content */}
        <div className="flex min-h-[430px] flex-col justify-between rounded-[26px] bg-[var(--bg)] px-2 py-2">
          <AnimatePresence mode="wait">
            {tab === "dashboard" && (
              <motion.div
                key="dashboard"
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -6 }}
                transition={{ duration: motionTokens.duration.normal, ease: motionTokens.ease.standard }}
                className="space-y-4"
              >
                <div className="flex items-center justify-between px-1">
                  <div>
                    <p className="text-[11px] font-bold uppercase tracking-wider text-[var(--text-muted)]">
                      Today&apos;s Focus
                    </p>
                    <p className="font-metric text-2xl font-bold text-[var(--primary)]">
                      92 pts
                    </p>
                  </div>
                  <span className="rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
                    5-day streak
                  </span>
                </div>

                {/* Single clean Pookie card */}
                <div className="surface-card flex flex-col items-center p-5 text-center">
                  <PookieMascot mood={tabMood.dashboard} size={96} />
                  <p className="mt-2 text-sm font-extrabold text-[var(--text-primary)]">
                    Pookie is thriving
                  </p>
                  <p className="mt-0.5 text-xs text-[var(--text-secondary)]">
                    18m used · 42m saved today
                  </p>
                  <div className="mt-3 h-2 w-full overflow-hidden rounded-full bg-[var(--surface-elevated)]">
                    <div className="h-full w-[88%] rounded-full bg-[var(--primary-bright)]" />
                  </div>
                </div>

                {/* Flat list rows (no nested cards) */}
                <div className="divide-y divide-[var(--hairline)] rounded-2xl border border-[var(--hairline)] bg-[var(--surface)] px-3.5">
                  {[
                    { name: "Instagram", used: "12m / 20m" },
                    { name: "YouTube", used: "6m / 30m" },
                  ].map((app) => (
                    <div
                      key={app.name}
                      className="flex items-center justify-between py-3"
                    >
                      <div>
                        <p className="text-xs font-bold text-[var(--text-primary)]">
                          {app.name}
                        </p>
                        <p className="font-metric text-[11px] text-[var(--text-muted)]">
                          {app.used}
                        </p>
                      </div>
                      <span className="text-[11px] font-bold text-[var(--success)]">
                        Protected
                      </span>
                    </div>
                  ))}
                </div>
              </motion.div>
            )}

            {tab === "lock" && (
              <motion.div
                key="lock"
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -6 }}
                transition={{ duration: motionTokens.duration.normal, ease: motionTokens.ease.standard }}
                className="flex flex-1 flex-col items-center justify-between py-4 text-center"
              >
                <span className="rounded-full bg-[var(--terracotta-soft)] px-3 py-1 text-xs font-bold text-[var(--terracotta)]">
                  Daily Limit Reached
                </span>

                <div className="flex flex-col items-center px-2">
                  <PookieMascot mood="shielded" size={114} />
                  <h4 className="mt-3 text-lg font-extrabold text-[var(--text-primary)]">
                    Instagram is resting
                  </h4>
                  <p className="mt-1.5 text-xs leading-relaxed text-[var(--text-secondary)]">
                    You hit your 20m limit. Important DMs still trigger 5-Min Reply Grace.
                  </p>
                </div>

                <div className="w-full space-y-2.5 pt-2">
                  <button
                    type="button"
                    onClick={() => setTab("dashboard")}
                    className="tactile-btn tactile-btn-primary w-full rounded-xl py-3 text-xs font-bold cursor-pointer"
                  >
                    Return to Home
                  </button>
                  <button
                    type="button"
                    onClick={() => setTab("grace")}
                    className="tactile-btn tactile-btn-secondary w-full rounded-xl py-2.5 text-xs font-bold cursor-pointer"
                  >
                    Use 1 Break Pass (10m)
                  </button>
                </div>
              </motion.div>
            )}

            {tab === "grace" && (
              <motion.div
                key="grace"
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -6 }}
                transition={{ duration: motionTokens.duration.normal, ease: motionTokens.ease.standard }}
                className="flex flex-1 flex-col justify-between py-2 space-y-4"
              >
                <div className="flex items-center gap-3 px-1">
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[var(--primary-soft)] text-[var(--primary)]">
                    <MessageCircle className="h-4 w-4" />
                  </span>
                  <div>
                    <p className="text-xs font-bold text-[var(--text-primary)]">
                      Notification Tapped
                    </p>
                    <p className="text-[11px] text-[var(--text-muted)]">
                      Reply without getting sucked in
                    </p>
                  </div>
                </div>

                <div className="surface-card flex flex-col items-center p-6 text-center">
                  <PookieMascot mood="happy" size={92} />
                  <span className="mt-3 inline-flex items-center gap-1.5 rounded-full bg-[var(--primary-soft)] px-3 py-1 text-[11px] font-bold text-[var(--primary)]">
                    <Clock className="h-3 w-3" />
                    5-Min Reply Grace Active
                  </span>
                  <p className="font-metric mt-3 text-3xl font-bold text-[var(--text-primary)]">
                    {Math.floor(graceSeconds / 60)}:
                    {String(graceSeconds % 60).padStart(2, "0")}
                  </p>
                  <p className="mt-1.5 text-xs text-[var(--text-secondary)]">
                    Auto-locks again when the timer ends.
                  </p>
                </div>

                <button
                  type="button"
                  onClick={() => setGraceSeconds((s) => (s > 30 ? s - 30 : 300))}
                  className="tactile-btn tactile-btn-secondary w-full rounded-xl py-2.5 text-xs font-bold cursor-pointer"
                >
                  Simulate -30s
                </button>
              </motion.div>
            )}

            {tab === "quests" && (
              <motion.div
                key="quests"
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -6 }}
                transition={{ duration: motionTokens.duration.normal, ease: motionTokens.ease.standard }}
                className="space-y-4 py-1"
              >
                <div className="flex items-center justify-between px-1">
                  <p className="text-sm font-extrabold text-[var(--text-primary)]">
                    Daily Quests
                  </p>
                  <span className="font-metric text-xs font-bold text-[var(--amber)]">
                    +40 XP
                  </span>
                </div>

                <div className="flex justify-center py-2">
                  <PookieMascot mood={tabMood.quests} size={96} />
                </div>

                <div className="divide-y divide-[var(--hairline)] rounded-2xl border border-[var(--hairline)] bg-[var(--surface)]">
                  <button
                    type="button"
                    onClick={() => setQuestDone((d) => !d)}
                    className="flex w-full items-center justify-between p-3.5 text-left transition-colors hover:bg-[var(--surface-elevated)]/50 cursor-pointer rounded-t-2xl"
                  >
                    <div>
                      <p className="text-xs font-bold text-[var(--text-primary)]">
                        Complete 15m Pomodoro
                      </p>
                      <p className="text-[11px] text-[var(--text-muted)]">
                        Tap to toggle completion
                      </p>
                    </div>
                    <CheckCircle2
                      className={`h-5 w-5 shrink-0 ${
                        questDone ? "text-[var(--primary)]" : "text-[var(--hairline)]"
                      }`}
                    />
                  </button>

                  <div className="flex items-center justify-between p-3.5">
                    <div>
                      <p className="text-xs font-bold text-[var(--text-primary)]">
                        Stay under 30m social
                      </p>
                      <p className="text-[11px] text-[var(--text-muted)]">
                        18m / 30m used
                      </p>
                    </div>
                    <Shield className="h-4 w-4 text-[var(--primary)]" />
                  </div>
                </div>
              </motion.div>
            )}
          </AnimatePresence>

          {/* Bottom Home Indicator */}
          <div className="mt-4 flex justify-center">
            <span className="h-1 w-20 rounded-full bg-[var(--hairline)]" />
          </div>
        </div>
      </div>

      {/* Screen Switcher Pills below phone */}
      <div className="mt-6 flex flex-wrap justify-center gap-2">
        {TABS.map((t) => {
          const active = tab === t.id;
          return (
            <button
              key={t.id}
              type="button"
              onClick={() => setTab(t.id)}
              className={`inline-flex min-h-[40px] items-center gap-1.5 rounded-full px-4 py-2 text-xs font-bold transition-all cursor-pointer ${
                active
                  ? "bg-[var(--primary)] text-white shadow-sm"
                  : "border border-[var(--hairline)] bg-[var(--surface)] text-[var(--text-secondary)] hover:border-[var(--primary)]"
              }`}
            >
              {t.icon}
              <span>{t.label}</span>
            </button>
          );
        })}
      </div>
    </div>
  );
}
