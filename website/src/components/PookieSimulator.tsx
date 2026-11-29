"use client";

import React, { useState } from "react";
import { motion } from "framer-motion";
import { ShieldCheck, Smartphone, RotateCcw } from "lucide-react";
import { PookieMascot, PookieMood } from "./PookieMascot";

export function PookieSimulator() {
  const [scrollMinutes, setScrollMinutes] = useState(15);
  const [locked, setLocked] = useState(false);

  const hp = Math.max(0, Math.min(100, Math.round(100 - (scrollMinutes / 360) * 100)));

  const mood: PookieMood = (() => {
    if (locked) return "shielded";
    if (scrollMinutes <= 30) return "cheering";
    if (scrollMinutes <= 90) return "happy";
    if (scrollMinutes <= 180) return "thinking";
    if (scrollMinutes <= 270) return "crying";
    return "wilted";
  })();

  const statusLabel = (() => {
    if (locked) return "Focus Lock Active — Pookie is safe";
    if (scrollMinutes <= 30) return "Thriving — Morning focus is strong";
    if (scrollMinutes <= 90) return "Steady — Keep an eye on the clock";
    if (scrollMinutes <= 180) return "Getting tired — Consider a pause";
    if (scrollMinutes <= 270) return "Overwhelmed — Endless scroll hurts";
    return "Wilted — Activate Focus Lock to recover";
  })();

  const addScroll = () => {
    setLocked(false);
    setScrollMinutes((m) => Math.min(360, m + 45));
  };

  const activateLock = () => {
    setLocked(true);
    setScrollMinutes((m) => Math.max(0, m - 60));
  };

  const resetSim = () => {
    setLocked(false);
    setScrollMinutes(15);
  };

  return (
    <div className="grid items-center gap-10 lg:grid-cols-12">
      {/* Left: Open Pookie Stage (single clean surface) */}
      <div className="surface-card flex flex-col items-center justify-center p-8 sm:p-10 text-center lg:col-span-5">
        <PookieMascot mood={mood} size={156} />

        <div className="mt-6 w-full max-w-xs space-y-2.5">
          <div className="flex items-center justify-between text-xs font-bold">
            <span className="text-[var(--text-secondary)]">Pookie Vitality</span>
            <span
              className={`font-metric text-sm ${
                hp > 60
                  ? "text-[var(--primary)]"
                  : hp > 30
                    ? "text-[var(--amber)]"
                    : "text-[var(--terracotta)]"
              }`}
            >
              {hp}% HP
            </span>
          </div>
          <div className="h-3 w-full overflow-hidden rounded-full bg-[var(--surface-elevated)]">
            <motion.div
              animate={{ width: `${hp}%` }}
              transition={{ duration: 0.35, ease: [0.2, 0, 0, 1] }}
              className={`h-full rounded-full ${
                hp > 60
                  ? "bg-[var(--primary-bright)]"
                  : hp > 30
                    ? "bg-[var(--amber)]"
                    : "bg-[var(--terracotta)]"
              }`}
            />
          </div>
          <p className="pt-1 text-xs font-semibold text-[var(--text-secondary)]">
            {statusLabel}
          </p>
        </div>
      </div>

      {/* Right: Clean Editorial Controls (no outer box) */}
      <div className="space-y-6 lg:col-span-7">
        <div>
          <p className="text-xs font-bold uppercase tracking-widest text-[var(--primary)]">
            Live Companion Loop
          </p>
          <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
            Your focus keeps Pookie alive.
          </h2>
          <p className="mt-3 max-w-xl text-base leading-relaxed text-[var(--text-secondary)]">
            No Doom turns screen-time restraint into a calm, non-punitive feedback loop. Simulate a heavy scroll session below—then see how Focus Lock brings Pookie right back.
          </p>
        </div>

        <div className="flex items-baseline gap-4 border-y border-[var(--hairline)] py-4">
          <span className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
            Simulated Scroll Today
          </span>
          <span className="font-metric text-2xl font-bold text-[var(--text-primary)]">
            {Math.floor(scrollMinutes / 60)}h {scrollMinutes % 60}m
          </span>
        </div>

        <div className="flex flex-wrap gap-3">
          <button
            type="button"
            onClick={addScroll}
            className="tactile-btn tactile-btn-terracotta inline-flex min-h-[44px] items-center gap-2 rounded-xl px-5 py-3 text-sm font-bold cursor-pointer"
          >
            <Smartphone className="h-4 w-4" />
            <span>+45m Doomscroll</span>
          </button>

          <button
            type="button"
            onClick={activateLock}
            className="tactile-btn tactile-btn-primary inline-flex min-h-[44px] items-center gap-2 rounded-xl px-5 py-3 text-sm font-bold cursor-pointer"
          >
            <ShieldCheck className="h-4 w-4" />
            <span>Activate Focus Lock</span>
          </button>

          <button
            type="button"
            onClick={resetSim}
            aria-label="Reset simulator"
            className="tactile-btn tactile-btn-secondary inline-flex min-h-[44px] items-center gap-1.5 rounded-xl px-4 py-3 text-sm font-bold cursor-pointer"
          >
            <RotateCcw className="h-4 w-4" />
            <span>Reset</span>
          </button>
        </div>
      </div>
    </div>
  );
}
