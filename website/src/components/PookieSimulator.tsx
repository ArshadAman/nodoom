"use client";

import React, { useState } from "react";
import { motion } from "framer-motion";
import { Flame, ShieldCheck, Smartphone, RotateCcw } from "lucide-react";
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
    if (locked) return "Focus Lock Active — Pookie is safe!";
    if (scrollMinutes <= 30) return "Thriving — Morning focus is strong";
    if (scrollMinutes <= 90) return "Steady — Keep an eye on the clock";
    if (scrollMinutes <= 180) return "Getting tired — Consider a pause";
    if (scrollMinutes <= 270) return "Overwhelmed — Endless scroll hurts!";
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
    <div className="bezel-outer">
      <div className="bezel-inner p-6 sm:p-8">
        <div className="grid items-center gap-8 lg:grid-cols-2">
          {/* Left: Interactive Pookie Stage */}
          <div className="flex flex-col items-center justify-center rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/60 p-8 text-center">
            <PookieMascot mood={mood} size={148} />

            <div className="mt-4 w-full max-w-xs space-y-2">
              <div className="flex items-center justify-between text-xs font-bold">
                <span className="text-[var(--text-secondary)]">Pookie Vitality</span>
                <span
                  className={`font-metric ${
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
              <div className="h-3 w-full overflow-hidden rounded-full bg-[var(--outer-bezel)]">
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

          {/* Right: Simulator Controls */}
          <div className="space-y-5">
            <div>
              <span className="inline-flex items-center gap-1.5 rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
                <Flame className="h-3.5 w-3.5" />
                Live Gamification Demo
              </span>
              <h3 className="mt-3 text-2xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-3xl">
                Your focus keeps Pookie alive.
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-[var(--text-secondary)]">
                No Doom turns screen-time restraint into a calm, non-punitive loop. Tap below to see how Pookie reacts to your daily scrolling—and how Focus Lock brings calm back.
              </p>
            </div>

            <div className="flex items-center justify-between rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/50 px-4 py-3">
              <span className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
                Simulated Scroll Today
              </span>
              <span className="font-metric text-lg font-bold text-[var(--text-primary)]">
                {Math.floor(scrollMinutes / 60)}h {scrollMinutes % 60}m
              </span>
            </div>

            <div className="flex flex-wrap gap-3">
              <button
                type="button"
                onClick={addScroll}
                className="tactile-btn tactile-btn-terracotta inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold cursor-pointer"
              >
                <Smartphone className="h-4 w-4" />
                <span>+45m Doomscroll</span>
              </button>

              <button
                type="button"
                onClick={activateLock}
                className="tactile-btn tactile-btn-primary inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold cursor-pointer"
              >
                <ShieldCheck className="h-4 w-4" />
                <span>Activate Focus Lock</span>
              </button>

              <button
                type="button"
                onClick={resetSim}
                aria-label="Reset simulator"
                className="tactile-btn tactile-btn-secondary inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2.5 text-sm font-bold cursor-pointer"
              >
                <RotateCcw className="h-4 w-4" />
                <span>Reset</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
