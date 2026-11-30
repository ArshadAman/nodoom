"use client";

import React, { useState } from "react";
import Link from "next/link";
import { motion } from "framer-motion";
import {
  Download,
  MessageCircle,
  Lock,
  Smartphone,
  Sparkles,
  Check,
  ArrowRight,
  WifiOff,
  EyeOff,
  ShieldCheck,
} from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { PookieMascot, PookieMood } from "@/components/PookieMascot";
import { InteractivePhoneShowcase } from "@/components/InteractivePhoneShowcase";
import { PookieSimulator } from "@/components/PookieSimulator";
import { SITE_CONFIG } from "@/lib/site-config";
import { motionTokens } from "@/lib/motion";

const WALKTHROUGH_STEPS: {
  step: string;
  title: string;
  body: string;
  mood: PookieMood;
  badge: string;
  icon: React.ReactNode;
}[] = [
  {
    step: "01",
    title: "Pick only the apps that drain you",
    body: "Select Instagram, YouTube, X, or games. Essential apps like Phone, WhatsApp, Maps, UPI, Camera, and Gmail stay completely untouched.",
    mood: "thinking",
    badge: "On-device App Catalog",
    icon: <Smartphone className="h-5 w-5" />,
  },
  {
    step: "02",
    title: "Reply to messages with 5-Min Reply Grace",
    body: "Tap a notification from a limited app and No Doom grants a 5-minute Reply Grace window so you never miss an important DM—then re-locks automatically.",
    mood: "happy",
    badge: "Zero missed messages",
    icon: <MessageCircle className="h-5 w-5" />,
  },
  {
    step: "03",
    title: "Tamper-proof Focus Lock & Urge Points",
    body: "Once an app hits its limit, you can't raise the limit or remove it today. Resist the urge to earn up to 5 Urge Points/day—collect 30 Urge Points to unlock 1 Free 10-min Break Pass.",
    mood: "shielded",
    badge: "30 Urge Points = Free Pass",
    icon: <Lock className="h-5 w-5" />,
  },
  {
    step: "04",
    title: "Immediate Pomodoro Break Windows",
    body: "Finish a 15m, 25m, or 50m Pomodoro to heal +10% Pookie HP and immediately unlock a shared 3m, 5m, or 10m break across all limited apps. Use it right away or let it expire.",
    mood: "dancing",
    badge: "15m→3m · 25m→5m · 50m→10m",
    icon: <Sparkles className="h-5 w-5" />,
  },
];

export default function HomePage() {
  const [activeStep, setActiveStep] = useState(0);

  return (
    <div className="flex min-h-screen flex-col">
      <Navbar />

      <main className="flex-1">
        {/* HERO SECTION */}
        <section className="px-4 pt-12 pb-20 sm:px-6 sm:pt-20 sm:pb-28">
          <div className="mx-auto grid max-w-6xl items-center gap-14 lg:grid-cols-12">
            <motion.div
              initial={{ opacity: 0, y: 16 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: motionTokens.duration.moderate, ease: motionTokens.ease.enter }}
              className="lg:col-span-7 space-y-7"
            >
              <p className="inline-flex items-center gap-2 text-xs font-bold uppercase tracking-widest text-[var(--primary)]">
                <WifiOff className="h-3.5 w-3.5" />
                <span>100% Offline-First · Zero Accounts · Android</span>
              </p>

              <h1 className="text-4xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-5xl lg:text-[3.5rem] leading-[1.08]">
                Never miss important messages.{" "}
                <span className="text-[var(--primary)]">
                  Stop the endless scroll.
                </span>
              </h1>

              <p className="max-w-xl text-base leading-relaxed text-[var(--text-secondary)] sm:text-lg">
                No Doom helps you break compulsive doomscrolling on Android without cutting you off from real conversations. Meet{" "}
                <strong className="text-[var(--text-primary)]">Pookie</strong>, your calm focus companion that lives 100% on your phone.
              </p>

              {/* Primary CTA Row */}
              <div className="flex flex-wrap items-center gap-4 pt-1">
                <a
                  href={SITE_CONFIG.apkDownloadPath}
                  download={`no-doom-${SITE_CONFIG.apkVersion}.apk`}
                  className="tactile-btn tactile-btn-primary inline-flex min-h-[52px] items-center gap-3 rounded-2xl px-6 py-3.5 text-base font-extrabold"
                >
                  <Download className="h-5 w-5" />
                  <span>Download for Android</span>
                  <span className="font-metric rounded-lg bg-black/15 px-2 py-0.5 text-xs">
                    {SITE_CONFIG.apkVersion}
                  </span>
                </a>

                <span className="inline-flex items-center gap-2 text-xs font-bold text-[var(--text-muted)]">
                  <Sparkles className="h-4 w-4 text-[var(--amber)]" />
                  <span>Google Play Store coming soon</span>
                </span>
              </div>

              {/* Clean Trust & Pookie Row (no nested boxes) */}
              <div className="flex flex-wrap items-center gap-6 border-t border-[var(--hairline)] pt-6">
                <div className="flex items-center gap-3">
                  <PookieMascot mood="cheering" size={56} speech="Tap me!" />
                  <div className="text-xs">
                    <p className="font-bold text-[var(--text-primary)]">
                      Tap Pookie anytime
                    </p>
                    <p className="text-[var(--text-muted)]">
                      58 MB signed APK · No sign-up
                    </p>
                  </div>
                </div>

                <div className="flex items-center gap-5 text-xs font-semibold text-[var(--text-secondary)]">
                  <span className="inline-flex items-center gap-1.5">
                    <Check className="h-4 w-4 text-[var(--primary)]" />
                    Zero trackers
                  </span>
                  <span className="inline-flex items-center gap-1.5">
                    <Check className="h-4 w-4 text-[var(--primary)]" />
                    100% local SQLite
                  </span>
                </div>
              </div>
            </motion.div>

            {/* Right: Playable Phone Showcase */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{
                duration: motionTokens.duration.slow,
                delay: 0.08,
                ease: motionTokens.ease.enter,
              }}
              className="lg:col-span-5"
            >
              <InteractivePhoneShowcase />
            </motion.div>
          </div>
        </section>

        {/* SIMULATOR BAND */}
        <section
          id="simulator"
          className="border-y border-[var(--hairline)] bg-[var(--surface-elevated)]/65 px-4 py-16 sm:px-6 sm:py-24"
        >
          <div className="mx-auto max-w-6xl">
            <PookieSimulator />
          </div>
        </section>

        {/* STICKY SCROLL WALKTHROUGH */}
        <section id="how-it-works" className="px-4 py-20 sm:px-6 sm:py-28">
          <div className="mx-auto max-w-6xl">
            <div className="mb-14 max-w-2xl">
              <p className="text-xs font-bold uppercase tracking-widest text-[var(--primary)]">
                How No Doom Works
              </p>
              <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
                Designed for calm restraint, not digital guilt.
              </h2>
            </div>

            <div className="grid gap-12 lg:grid-cols-12 lg:items-start">
              {/* Left: Sticky Pookie Stage */}
              <div className="lg:sticky lg:top-24 lg:col-span-5">
                <div className="surface-card flex flex-col items-center p-8 sm:p-10 text-center">
                  <span className="rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
                    {WALKTHROUGH_STEPS[activeStep].badge}
                  </span>
                  <div className="my-7">
                    <PookieMascot
                      mood={WALKTHROUGH_STEPS[activeStep].mood}
                      size={160}
                      elder={activeStep === 3}
                    />
                  </div>
                  <p className="font-metric text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
                    Step {WALKTHROUGH_STEPS[activeStep].step} of 04
                  </p>
                  <h3 className="mt-1.5 text-xl font-extrabold text-[var(--text-primary)]">
                    {WALKTHROUGH_STEPS[activeStep].title}
                  </h3>
                </div>
              </div>

              {/* Right: Clean Editorial Step List (no card-on-card) */}
              <div className="divide-y divide-[var(--hairline)] lg:col-span-7">
                {WALKTHROUGH_STEPS.map((item, idx) => {
                  const isActive = activeStep === idx;
                  return (
                    <motion.button
                      key={item.step}
                      type="button"
                      onViewportEnter={() => setActiveStep(idx)}
                      viewport={{ amount: 0.6 }}
                      onClick={() => setActiveStep(idx)}
                      className={`flex w-full items-start gap-5 py-7 text-left transition-opacity cursor-pointer ${
                        isActive ? "opacity-100" : "opacity-60 hover:opacity-90"
                      }`}
                    >
                      <div
                        className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl transition-colors ${
                          isActive
                            ? "bg-[var(--primary)] text-white"
                            : "bg-[var(--surface-elevated)] text-[var(--text-secondary)]"
                        }`}
                      >
                        {item.icon}
                      </div>
                      <div>
                        <div className="flex items-center gap-2.5">
                          <span className="font-metric text-xs font-bold text-[var(--primary)]">
                            {item.step}
                          </span>
                          <h4 className="text-lg font-extrabold text-[var(--text-primary)]">
                            {item.title}
                          </h4>
                        </div>
                        <p className="mt-2 text-sm leading-relaxed text-[var(--text-secondary)]">
                          {item.body}
                        </p>
                      </div>
                    </motion.button>
                  );
                })}
              </div>
            </div>
          </div>
        </section>

        {/* PRIVACY PROMISE BAND */}
        <section className="border-y border-[var(--hairline)] bg-[var(--surface-elevated)]/65 px-4 py-16 sm:px-6 sm:py-24">
          <div className="mx-auto max-w-6xl">
            <div className="mb-12 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
              <div>
                <p className="text-xs font-bold uppercase tracking-widest text-[var(--primary)]">
                  Privacy Architecture
                </p>
                <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)]">
                  Built to never see your messages.
                </h2>
              </div>
              <Link
                href="/privacy"
                className="inline-flex items-center gap-1.5 text-sm font-bold text-[var(--primary)] hover:underline"
              >
                <span>Read full Privacy Policy</span>
                <ArrowRight className="h-4 w-4" />
              </Link>
            </div>

            <div className="grid gap-10 md:grid-cols-3">
              <div className="space-y-3">
                <WifiOff className="h-6 w-6 text-[var(--primary)]" />
                <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                  Private on your phone
                </h3>
                <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                  Your app limits, daily usage, and Focus Score live in an on-device SQLite database. Nothing is uploaded to any server.
                </p>
              </div>

              <div className="space-y-3">
                <EyeOff className="h-6 w-6 text-[var(--primary)]" />
                <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                  Messages stay private
                </h3>
                <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                  Accessibility and Notification services only check package names—we never read your DMs, notification text, or passwords.
                </p>
              </div>

              <div className="space-y-3">
                <ShieldCheck className="h-6 w-6 text-[var(--terracotta)]" />
                <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                  Always in your control
                </h3>
                <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                  Pause Focus Lock, adjust limits anytime, or uninstall to wipe all local data cleanly.
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* HONEST MONETIZATION (2-column editorial comparison) */}
        <section className="px-4 py-20 sm:px-6 sm:py-24">
          <div className="mx-auto max-w-6xl">
            <div className="mb-10 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
              <div>
                <p className="text-xs font-bold uppercase tracking-widest text-[var(--terracotta)]">
                  Honest Pricing
                </p>
                <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)]">
                  No subscriptions. Just optional Break Passes.
                </h2>
              </div>
              <Link
                href="/terms"
                className="inline-flex items-center gap-1.5 text-sm font-bold text-[var(--primary)] hover:underline"
              >
                <span>Terms &amp; Conditions</span>
                <ArrowRight className="h-4 w-4" />
              </Link>
            </div>

            <div className="grid gap-6 lg:grid-cols-2">
              <div className="surface-card p-7 sm:p-8 space-y-5">
                <div>
                  <span className="rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
                    Free Forever
                  </span>
                  <h3 className="mt-3 text-2xl font-extrabold text-[var(--text-primary)]">
                    Core Focus Companion
                  </h3>
                </div>
                <ul className="space-y-3 text-sm text-[var(--text-secondary)]">
                  {[
                    "Unlimited app limits & tamper-proof Focus Lock",
                    "5-Min Notification Reply Grace",
                    "Pomodoro immediate breaks (3m / 5m / 10m) & +10% Pookie HP",
                    "Earn Free 10m Break Passes every 30 Urge Points (max 5/day)",
                  ].map((feat) => (
                    <li key={feat} className="flex items-center gap-2.5">
                      <Check className="h-4 w-4 shrink-0 text-[var(--primary)]" />
                      <span>{feat}</span>
                    </li>
                  ))}
                </ul>
              </div>

              <div className="surface-card p-7 sm:p-8 space-y-5">
                <div>
                  <span className="rounded-full bg-[var(--terracotta-soft)] px-3 py-1 text-xs font-bold text-[var(--terracotta)]">
                    Optional Google Play Packs
                  </span>
                  <h3 className="mt-3 text-2xl font-extrabold text-[var(--text-primary)]">
                    Break Passes &amp; Revive
                  </h3>
                </div>
                <div className="divide-y divide-[var(--hairline)] text-sm">
                  {[
                    { name: "3 Break Passes (10m mindful unlock each)", price: "₹49" },
                    { name: "10 Break Passes · Most popular", price: "₹129" },
                    { name: "30 Break Passes · Best value", price: "₹299" },
                    { name: "Pookie Revive Pack (8h+ fainted)", price: "₹29" },
                  ].map((row) => (
                    <div
                      key={row.name}
                      className="flex items-center justify-between py-3"
                    >
                      <span className="text-[var(--text-secondary)]">{row.name}</span>
                      <span className="font-metric font-bold text-[var(--terracotta)]">
                        {row.price}
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* FINAL DOWNLOAD CTA */}
        <section className="border-t border-[var(--hairline)] bg-[var(--surface-elevated)]/65 px-4 py-20 sm:px-6">
          <div className="mx-auto max-w-2xl text-center">
            <div className="mx-auto flex justify-center">
              <PookieMascot mood="happy" size={112} />
            </div>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
              Ready to reclaim your focus?
            </h2>
            <p className="mt-3 text-sm leading-relaxed text-[var(--text-secondary)]">
              Download the signed Android APK now. On Android 13+, if prompted when enabling Accessibility, open{" "}
              <strong className="text-[var(--text-primary)]">
                App Info → ⋮ → Allow restricted settings
              </strong>
              .
            </p>

            <div className="mt-7 flex justify-center">
              <a
                href={SITE_CONFIG.apkDownloadPath}
                download={`no-doom-${SITE_CONFIG.apkVersion}.apk`}
                className="tactile-btn tactile-btn-primary inline-flex min-h-[52px] items-center gap-3 rounded-2xl px-7 py-4 text-base font-extrabold"
              >
                <Download className="h-5 w-5" />
                <span>Download No Doom APK ({SITE_CONFIG.apkVersion})</span>
              </a>
            </div>
          </div>
        </section>
      </main>

      <Footer />
    </div>
  );
}
