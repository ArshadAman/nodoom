"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { Download, Moon, Sun } from "lucide-react";
import { SITE_CONFIG } from "@/lib/site-config";
import { NoDoomLogo } from "./NoDoomLogo";

export function Navbar() {
  const [theme, setTheme] = useState<"light" | "dark">(() => {
    if (typeof window === "undefined") return "light";
    const saved = window.localStorage.getItem("nodoom-theme");
    if (saved === "dark" || saved === "light") return saved;
    return window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  });

  useEffect(() => {
    document.documentElement.setAttribute("data-theme", theme);
  }, [theme]);

  const toggleTheme = () => {
    const next = theme === "light" ? "dark" : "light";
    setTheme(next);
    document.documentElement.setAttribute("data-theme", next);
    window.localStorage.setItem("nodoom-theme", next);
  };

  return (
    <header className="sticky top-0 z-40 border-b border-[var(--hairline)] bg-[var(--bg)]/85 backdrop-blur-md">
      <div className="mx-auto flex max-w-6xl items-center justify-between px-4 py-3 sm:px-6">
        <Link href="/" className="flex items-center py-1" aria-label="No Doom Home">
          <NoDoomLogo size={25} />
        </Link>

        <nav className="hidden items-center gap-6 text-sm font-semibold text-[var(--text-secondary)] md:flex">
          <Link href="/#simulator" className="hover:text-[var(--primary)] transition-colors">
            Meet Pookie
          </Link>
          <Link href="/#how-it-works" className="hover:text-[var(--primary)] transition-colors">
            How it works
          </Link>
          <Link href="/privacy" className="hover:text-[var(--primary)] transition-colors">
            Privacy Policy
          </Link>
          <Link href="/terms" className="hover:text-[var(--primary)] transition-colors">
            Terms
          </Link>
        </nav>

        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label="Toggle light and dark theme"
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-[var(--hairline)] bg-[var(--surface)] text-[var(--text-secondary)] hover:text-[var(--text-primary)] transition-colors cursor-pointer"
          >
            {theme === "light" ? (
              <Moon className="h-4 w-4" />
            ) : (
              <Sun className="h-4 w-4" />
            )}
          </button>

          <a
            href={SITE_CONFIG.apkDownloadPath}
            download="no-doom.apk"
            className="tactile-btn tactile-btn-primary inline-flex items-center gap-2 rounded-xl px-3.5 py-2 text-xs font-bold sm:text-sm"
          >
            <Download className="h-4 w-4" />
            <span>Download APK</span>
          </a>
        </div>
      </div>
    </header>
  );
}
