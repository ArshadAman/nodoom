"use client";

import React from "react";
import { PookieMascot } from "./PookieMascot";

/**
 * Official No Doom Wordmark ported 1:1 from `lib/shared/widgets/no_doom_wordmark.dart`.
 * Pookie forms the "oo" in "doom" ("no d[Pookie]m") in Fredoka Bold with subtle 3D ink depth.
 */
export function NoDoomLogo({ size = 24 }: { size?: number }) {
  const pookieSize = Math.round(size * 1.24);
  const shadowOffset = Math.max(1.5, size * 0.08);

  return (
    <span
      className="inline-flex items-center select-none leading-none"
      style={{
        fontFamily: "var(--font-fredoka), system-ui, sans-serif",
        fontSize: `${size}px`,
        fontWeight: 700,
        letterSpacing: "-0.03em",
        textShadow: `0 ${shadowOffset}px 0 rgba(19, 78, 54, 0.22)`,
      }}
    >
      <span className="text-[var(--text-primary)]">no</span>
      <span style={{ width: `${size * 0.14}px` }} />
      <span className="text-[var(--primary)]">d</span>
      <span
        className="inline-flex items-center"
        style={{
          marginLeft: `${-size * 0.04}px`,
          marginRight: `${-size * 0.05}px`,
          transform: `translateY(${-size * 0.08}px)`,
        }}
      >
        <PookieMascot mood="happy" size={pookieSize} interactive={false} />
      </span>
      <span className="text-[var(--primary)]">m</span>
    </span>
  );
}

/**
 * Official Android launcher emblem ported 1:1 from `res/drawable/ic_pip_emblem.xml`.
 */
export function NoDoomEmblem({ size = 36 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 108 108"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
    >
      <path
        d="M54 34 Q52 25 54 20"
        stroke="#134E36"
        strokeWidth="3.2"
        strokeLinecap="round"
      />
      <path d="M54 23 C43 15 38 26 51 26 Z" fill="#22A06B" />
      <path d="M54 22 C66 13 69 25 56 25 Z" fill="#22A06B" />
      <path
        d="M29 59 C29 42 40 35 54 35 C68 35 79 42 79 59 C79 76 68 84 54 84 C40 84 29 76 29 59 Z"
        fill="#134E36"
      />
      <path
        d="M29 56 C29 39 40 32 54 32 C68 32 79 39 79 56 C79 73 68 80 54 80 C40 80 29 73 29 56 Z"
        fill="#1B6B4A"
      />
      <ellipse cx="54" cy="65" rx="15" ry="9" fill="#FFFFFF" fillOpacity="0.14" />
      <ellipse cx="39.5" cy="59" rx="3.5" ry="2.2" fill="#D96B2B" fillOpacity="0.48" />
      <ellipse cx="68.5" cy="59" rx="3.5" ry="2.2" fill="#D96B2B" fillOpacity="0.48" />
      <circle cx="45" cy="52" r="4.8" fill="#FFFFFF" />
      <circle cx="45" cy="52" r="2.7" fill="#12211A" />
      <circle cx="43.8" cy="50.8" r="1.0" fill="#FFFFFF" />
      <circle cx="63" cy="52" r="4.8" fill="#FFFFFF" />
      <circle cx="63" cy="52" r="2.7" fill="#12211A" />
      <circle cx="61.8" cy="50.8" r="1.0" fill="#FFFFFF" />
      <path
        d="M49 59 Q54 64 59 59"
        stroke="#FFFFFF"
        strokeWidth="2.4"
        strokeLinecap="round"
      />
    </svg>
  );
}
