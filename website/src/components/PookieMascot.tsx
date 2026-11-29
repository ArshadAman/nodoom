"use client";

import React, { useEffect, useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { motionTokens } from "@/lib/motion";

export type PookieMood =
  | "happy"
  | "cheering"
  | "dancing"
  | "thinking"
  | "shielded"
  | "crying"
  | "wilted"
  | "calm";

interface PookieMascotProps {
  mood?: PookieMood;
  size?: number;
  interactive?: boolean;
  elder?: boolean;
  speech?: string;
  onPoke?: () => void;
  className?: string;
}

const POKE_LINES: Record<PookieMood, string[]> = {
  happy: ["Feeling fresh!", "Zero doomscroll today!", "Let's stay calm."],
  cheering: ["You've got this!", "Focus streak alive!", "Proud of you!"],
  dancing: ["Vibing off-screen!", "Look at that Focus Score!", "Sprout dance!"],
  thinking: ["Hmm, 15 mins already?", "Maybe take a breath?", "Watch that timer!"],
  shielded: ["Distractions blocked!", "Messages stay safe.", "Focus Lock active!"],
  crying: ["Too much scrolling...", "My leaves are drooping!", "Lock it down?"],
  wilted: ["Need a rest...", "Use Focus Lock to recover!", "Ouch, 6h+ scroll..."],
  calm: ["Breathing easy.", "Here whenever you need.", "Local & private."],
};

export function PookieMascot({
  mood = "happy",
  size = 132,
  interactive = true,
  elder = false,
  speech,
  onPoke,
  className = "",
}: PookieMascotProps) {
  const [isBlinking, setIsBlinking] = useState(false);
  const [pokeCount, setPokeCount] = useState(0);
  const [bubbleText, setBubbleText] = useState<string | null>(null);

  useEffect(() => {
    const interval = setInterval(() => {
      setIsBlinking(true);
      const t = setTimeout(() => setIsBlinking(false), 130);
      return () => clearTimeout(t);
    }, 3600);
    return () => clearInterval(interval);
  }, []);

  useEffect(() => {
    if (!bubbleText) return;
    const t = setTimeout(() => setBubbleText(null), 2200);
    return () => clearTimeout(t);
  }, [bubbleText]);

  const handleClick = () => {
    if (!interactive) return;
    const next = pokeCount + 1;
    setPokeCount(next);
    const lines = POKE_LINES[mood];
    setBubbleText(lines[next % lines.length]);
    onPoke?.();
  };

  const hasAura =
    mood === "shielded" || mood === "cheering" || mood === "dancing";
  const drooped = mood === "wilted" || mood === "crying";
  const activeSpeech = bubbleText ?? speech ?? null;

  const idleAnim = (() => {
    switch (mood) {
      case "dancing":
        return {
          y: [0, -8, 0, -6, 0],
          rotate: [-6, 6, -6],
          transition: { repeat: Infinity, duration: 1.1, ease: "easeInOut" as const },
        };
      case "crying":
        return {
          x: [-2, 2, -2, 2, 0],
          rotate: -4,
          transition: { repeat: Infinity, duration: 1.4, ease: "easeInOut" as const },
        };
      case "thinking":
        return {
          y: [0, -3, 0],
          rotate: 6,
          transition: { repeat: Infinity, duration: 2.2, ease: "easeInOut" as const },
        };
      case "wilted":
        return {
          y: [0, 2, 0],
          rotate: -5,
          transition: { repeat: Infinity, duration: 2.8, ease: "easeInOut" as const },
        };
      default:
        return {
          y: [0, -4, 0],
          transition: { repeat: Infinity, duration: 2.6, ease: "easeInOut" as const },
        };
    }
  })();

  const leafColor = elder
    ? "var(--amber)"
    : drooped
      ? "var(--text-muted)"
      : "var(--primary-bright)";

  const bodyFill =
    mood === "wilted"
      ? "var(--surface-elevated)"
      : "var(--primary-soft)";

  const bodyStroke =
    mood === "crying" || mood === "wilted"
      ? "var(--terracotta)"
      : "var(--primary)";

  return (
    <div
      className={`relative inline-flex flex-col items-center select-none ${
        interactive ? "cursor-pointer" : ""
      } ${className}`}
      onClick={handleClick}
      role={interactive ? "button" : undefined}
      tabIndex={interactive ? 0 : undefined}
      aria-label={interactive ? `Pookie mascot (${mood}). Click to interact.` : undefined}
      onKeyDown={(e) => {
        if (interactive && (e.key === "Enter" || e.key === " ")) {
          e.preventDefault();
          handleClick();
        }
      }}
    >
      <AnimatePresence>
        {activeSpeech && (
          <motion.div
            initial={{ opacity: 0, y: 6, scale: 0.92 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: -4, scale: 0.95 }}
            transition={{ duration: motionTokens.duration.fast, ease: motionTokens.ease.enter }}
            className="absolute -top-10 z-20 whitespace-nowrap rounded-full border border-[var(--hairline)] bg-[var(--surface)] px-3 py-1 text-xs font-semibold text-[var(--text-primary)] shadow-sm"
          >
            {activeSpeech}
          </motion.div>
        )}
      </AnimatePresence>

      <motion.div
        animate={idleAnim}
        whileTap={interactive ? { scaleX: 1.12, scaleY: 0.88 } : undefined}
        transition={motionTokens.spring.responsive}
        style={{ width: size, height: size }}
      >
        <svg
          viewBox="0 0 120 120"
          width={size}
          height={size}
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          {/* Aura */}
          {hasAura && (
            <circle
              cx="60"
              cy="68"
              r="46"
              fill="var(--primary-bright)"
              opacity="0.12"
            />
          )}

          {/* Soft ground shadow */}
          <ellipse
            cx="60"
            cy="108"
            rx="32"
            ry="6"
            fill="var(--primary-shadow)"
            opacity="0.14"
          />

          {/* Sprout stem & leaves */}
          <g
            transform={`translate(60, 32) rotate(${drooped ? -22 : 0})`}
          >
            <path
              d="M 0 6 Q -2 -10 0 -18"
              stroke="var(--primary-shadow)"
              strokeWidth="4.2"
              strokeLinecap="round"
            />
            <path
              d="M 0 -13 C -19 -26 -26 -7 -4 -8 Z"
              fill={leafColor}
            />
            <path
              d="M 0 -14 C 21 -30 26 -8 2 -9 Z"
              fill={leafColor}
            />
            {elder && (
              <path
                d="M 0 -15 C -7 -31 7 -31 0 -15 Z"
                fill={leafColor}
              />
            )}
          </g>

          {/* Pebble body */}
          <path
            d="M 24 72 C 24 44 40 34 60 34 C 80 34 96 44 96 72 C 96 94 82 103 60 103 C 38 103 24 94 24 72 Z"
            fill={bodyFill}
            stroke={bodyStroke}
            strokeWidth="3.5"
          />

          {/* Subtle highlight */}
          <ellipse
            cx="45"
            cy="49"
            rx="9"
            ry="4"
            transform="rotate(-18 45 49)"
            fill="#FFFFFF"
            opacity="0.45"
          />

          {/* Blush cheeks */}
          {mood !== "wilted" && (
            <>
              <ellipse
                cx="39"
                cy="74"
                rx="5.5"
                ry="3.2"
                fill="var(--terracotta)"
                opacity="0.32"
              />
              <ellipse
                cx="81"
                cy="74"
                rx="5.5"
                ry="3.2"
                fill="var(--terracotta)"
                opacity="0.32"
              />
            </>
          )}

          {/* Eyes */}
          {isBlinking || mood === "calm" ? (
            <>
              <path
                d="M 41 64 Q 46 68 51 64"
                stroke="var(--text-primary)"
                strokeWidth="3"
                strokeLinecap="round"
              />
              <path
                d="M 69 64 Q 74 68 79 64"
                stroke="var(--text-primary)"
                strokeWidth="3"
                strokeLinecap="round"
              />
            </>
          ) : mood === "cheering" || mood === "dancing" ? (
            <>
              <path
                d="M 41 66 Q 46 59 51 66"
                stroke="var(--text-primary)"
                strokeWidth="3.2"
                strokeLinecap="round"
              />
              <path
                d="M 69 66 Q 74 59 79 66"
                stroke="var(--text-primary)"
                strokeWidth="3.2"
                strokeLinecap="round"
              />
            </>
          ) : mood === "crying" || mood === "wilted" ? (
            <>
              <circle cx="46" cy="64" r="3.6" fill="var(--text-primary)" />
              <circle cx="74" cy="64" r="3.6" fill="var(--text-primary)" />
              <path
                d="M 40 57 L 50 60"
                stroke="var(--text-primary)"
                strokeWidth="2.5"
                strokeLinecap="round"
              />
              <path
                d="M 80 57 L 70 60"
                stroke="var(--text-primary)"
                strokeWidth="2.5"
                strokeLinecap="round"
              />
              {mood === "crying" && (
                <>
                  <circle cx="43" cy="72" r="2.3" fill="#5BB5F0" />
                  <circle cx="77" cy="72" r="2.3" fill="#5BB5F0" />
                </>
              )}
            </>
          ) : (
            <>
              <circle cx="46" cy="64" r="4" fill="var(--text-primary)" />
              <circle cx="47.3" cy="62.5" r="1.4" fill="#FFFFFF" />
              <circle cx="74" cy="64" r="4" fill="var(--text-primary)" />
              <circle cx="75.3" cy="62.5" r="1.4" fill="#FFFFFF" />
            </>
          )}

          {/* Mouth */}
          {mood === "happy" || mood === "cheering" || mood === "dancing" ? (
            <path
              d="M 52 74 Q 60 82 68 74"
              stroke="var(--text-primary)"
              strokeWidth="3"
              strokeLinecap="round"
            />
          ) : mood === "crying" || mood === "wilted" ? (
            <path
              d="M 53 78 Q 60 72 67 78"
              stroke="var(--text-primary)"
              strokeWidth="2.8"
              strokeLinecap="round"
            />
          ) : mood === "thinking" ? (
            <circle cx="62" cy="76" r="2.8" fill="var(--text-primary)" />
          ) : (
            <path
              d="M 54 75 Q 60 78 66 75"
              stroke="var(--text-primary)"
              strokeWidth="2.8"
              strokeLinecap="round"
            />
          )}

          {/* Shield badge for shielded mood */}
          {mood === "shielded" && (
            <g transform="translate(82, 74)">
              <path
                d="M 12 0 L 24 4 V 13 C 24 20 18 25 12 27 C 6 25 0 20 0 13 V 4 Z"
                fill="var(--primary)"
                stroke="var(--surface)"
                strokeWidth="2"
              />
              <path
                d="M 7 13 L 10.5 16.5 L 17 9.5"
                stroke="#FFFFFF"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </g>
          )}
        </svg>
      </motion.div>
    </div>
  );
}
