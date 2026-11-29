"use client";

import React, { useState } from "react";
import Link from "next/link";
import { motion } from "framer-motion";
import {
  Download,
  ShieldCheck,
  MessageCircle,
  Lock,
  Smartphone,
  Sparkles,
  CheckCircle2,
  ArrowRight,
  Clock,
  WifiOff,
  EyeOff,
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
    title: "Calm Focus Lock stops mindless launches",
    body: "When your daily budget runs out, opening a distracting app directly meets a calm, gentle Focus Lock screen instead of an infinite feed.",
    mood: "shielded",
    badge: "Package-only detection",
    icon: <Lock className="h-5 w-5" />,
  },
  {
    step: "04",
    title: "Grow Pookie with Pomodoro & Daily Quests",
    body: "Finish focus timers, protect your evening sleep schedule, and watch Pookie evolve from Baby to Elder right on your home screen widget.",
    mood: "dancing",
    badge: "Gamified Focus Loop",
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
        <section className="relative overflow-hidden px-4 pt-12 pb-16 sm:px-6 sm:pt-16 sm:pb-24">
          <div className="mx-auto grid max-w-6xl items-center gap-12 lg:grid-cols-12">
            <motion.div
              initial={{ opacity: 0, y: 18 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: motionTokens.duration.moderate, ease: motionTokens.ease.enter }}
              className="lg:col-span-7 space-y-6"
            >
              <div className="inline-flex items-center gap-2 rounded-full border border-[var(--hairline)] bg-[var(--primary-soft)] px-3.5 py-1.5 text-xs font-bold text-[var(--primary)]">
                <WifiOff className="h-3.5 w-3.5" />
                <span>100% Offline-First · Zero Accounts · Android</span>
              </div>

              <h1 className="text-4xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-5xl lg:text-6xl leading-[1.08]">
                Never miss important messages.{" "}
                <span className="text-[var(--primary)]">
                  Stop the endless scroll.
                </span>
              </h1>

              <p className="max-w-xl text-base leading-relaxed text-[var(--text-secondary)] sm:text-lg">
                No Doom helps you break compulsive doomscrolling on Android without cutting you off from real conversations. Meet{" "}
                <strong className="text-[var(--text-primary)]">Pookie</strong>, your calm focus companion that lives 100% on your phone.
              </p>

              {/* Download CTAs */}
              <div className="flex flex-wrap items-center gap-4 pt-2">
                <a
                  href={SITE_CONFIG.apkDownloadPath}
                  download="no-doom.apk"
                  className="tactile-btn tactile-btn-primary inline-flex items-center gap-3 rounded-2xl px-6 py-4 text-base font-extrabold"
                >
                  <Download className="h-5 w-5" />
                  <span>Download for Android (APK)</span>
                  <span className="font-metric rounded-lg bg-black/15 px-2 py-0.5 text-xs">
                    {SITE_CONFIG.apkVersion} · {SITE_CONFIG.apkSizeLabel}
                  </span>
                </a>

                <div className="inline-flex items-center gap-2 rounded-2xl border border-[var(--hairline)] bg-[var(--surface)] px-4 py-3.5 text-xs font-bold text-[var(--text-muted)]">
                  <Sparkles className="h-4 w-4 text-[var(--amber)]" />
                  <span>Google Play Store · Coming Soon</span>
                </div>
              </div>

              {/* Hero Pookie + Quick Trust Row */}
              <div className="flex flex-wrap items-center gap-6 pt-3">
                <div className="flex items-center gap-3 rounded-2xl border border-[var(--hairline)] bg-[var(--surface)] px-4 py-2.5">
                  <PookieMascot
                    mood="cheering"
                    size={56}
                    speech="Tap me!"
                  />
                  <div className="text-xs">
                    <p className="font-bold text-[var(--text-primary)]">
                      Interactive Pookie
                    </p>
                    <p className="text-[var(--text-muted)]">
                      Tap Pookie anytime to say hi
                    </p>
                  </div>
                </div>

                <div className="flex items-center gap-4 text-xs font-semibold text-[var(--text-secondary)]">
                  <span className="inline-flex items-center gap-1.5">
                    <CheckCircle2 className="h-4 w-4 text-[var(--primary)]" />
                    No sign-up
                  </span>
                  <span className="inline-flex items-center gap-1.5">
                    <CheckCircle2 className="h-4 w-4 text-[var(--primary)]" />
                    No ads or trackers
                  </span>
                </div>
              </div>
            </motion.div>

            {/* Right: Playable Phone Showcase */}
            <motion.div
              initial={{ opacity: 0, y: 24 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{
                duration: motionTokens.duration.slow,
                delay: 0.1,
                ease: motionTokens.ease.enter,
              }}
              className="lg:col-span-5"
            >
              <InteractivePhoneShowcase />
            </motion.div>
          </div>
        </section>

        {/* GAMIFIED SIMULATOR SECTION */}
        <section id="simulator" className="px-4 py-14 sm:px-6">
          <div className="mx-auto max-w-6xl">
            <PookieSimulator />
          </div>
        </section>

        {/* STICKY SCROLL WALKTHROUGH */}
        <section id="how-it-works" className="px-4 py-16 sm:px-6 sm:py-24">
          <div className="mx-auto max-w-6xl">
            <div className="mb-12 max-w-2xl">
              <span className="text-xs font-bold uppercase tracking-widest text-[var(--primary)]">
                How No Doom Works
              </span>
              <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
                Designed for calm restraint, not digital guilt.
              </h2>
            </div>

            <div className="grid gap-10 lg:grid-cols-12 lg:items-start">
              {/* Left: Sticky Pookie Mood Companion */}
              <div className="lg:sticky lg:top-24 lg:col-span-5">
                <div className="bezel-outer">
                  <div className="bezel-inner flex flex-col items-center p-8 text-center">
                    <span className="rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
                      {WALKTHROUGH_STEPS[activeStep].badge}
                    </span>
                    <div className="my-6">
                      <PookieMascot
                        mood={WALKTHROUGH_STEPS[activeStep].mood}
                        size={156}
                        elder={activeStep === 3}
                      />
                    </div>
                    <p className="font-metric text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
                      Step {WALKTHROUGH_STEPS[activeStep].step} of 04
                    </p>
                    <h3 className="mt-1 text-xl font-extrabold text-[var(--text-primary)]">
                      {WALKTHROUGH_STEPS[activeStep].title}
                    </h3>
                  </div>
                </div>
              </div>

              {/* Right: Scroll-triggered Step Cards */}
              <div className="space-y-5 lg:col-span-7">
                {WALKTHROUGH_STEPS.map((item, idx) => {
                  const isActive = activeStep === idx;
                  return (
                    <motion.div
                      key={item.step}
                      onViewportEnter={() => setActiveStep(idx)}
                      viewport={{ amount: 0.6 }}
                      onClick={() => setActiveStep(idx)}
                      className={`cursor-pointer rounded-[22px] border p-6 transition-all ${
                        isActive
                          ? "border-[var(--primary)] bg-[var(--surface)] shadow-md"
                          : "border-[var(--hairline)] bg-[var(--surface)]/70 hover:border-[var(--primary)]/50"
                      }`}
                    >
                      <div className="flex items-start gap-4">
                        <div
                          className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl ${
                            isActive
                              ? "bg-[var(--primary)] text-white"
                              : "bg-[var(--primary-soft)] text-[var(--primary)]"
                          }`}
                        >
                          {item.icon}
                        </div>
                        <div>
                          <div className="flex items-center gap-2">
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
                      </div>
                    </motion.div>
                  );
                })}
              </div>
            </div>
          </div>
        </section>

        {/* PRIVACY PROMISE */}
        <section className="px-4 py-14 sm:px-6">
          <div className="mx-auto max-w-6xl">
            <div className="bezel-outer">
              <div className="bezel-inner p-8 sm:p-10">
                <div className="grid gap-8 lg:grid-cols-3">
                  <div className="space-y-3">
                    <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[var(--primary-soft)] text-[var(--primary)]">
                      <WifiOff className="h-5 w-5" />
                    </div>
                    <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                      Private on your phone
                    </h3>
                    <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                      Your app limits, daily usage, and Focus Score live in an on-device SQLite database. Nothing is uploaded to any server.
                    </p>
                  </div>

                  <div className="space-y-3">
                    <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[var(--primary-soft)] text-[var(--primary)]">
                      <EyeOff className="h-5 w-5" />
                    </div>
                    <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                      Messages stay private
                    </h3>
                    <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                      Our Accessibility & Notification services only check package names—we never read your DMs, notification text, or passwords.
                    </p>
                  </div>

                  <div className="space-y-3">
                    <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[var(--terracotta-soft)] text-[var(--terracotta)]">
                      <ShieldCheck className="h-5 w-5" />
                    </div>
                    <h3 className="text-lg font-extrabold text-[var(--text-primary)]">
                      Always in your control
                    </h3>
                    <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                      Pause Focus Lock, edit limits, or read our transparent{" "}
                      <Link href="/privacy" className="font-bold text-[var(--primary)] underline">
                        Privacy Policy
                      </Link>{" "}
                      anytime.
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* BREAK PASSES & PRICING TRANSPARENCY */}
        <section className="px-4 py-14 sm:px-6">
          <div className="mx-auto max-w-6xl">
            <div className="mb-8 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
              <div>
                <span className="text-xs font-bold uppercase tracking-widest text-[var(--terracotta)]">
                  Honest Monetization
                </span>
                <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)]">
                  Core app is free. Optional Break Passes via Google Play.
                </h2>
              </div>
              <Link
                href="/terms"
                className="inline-flex items-center gap-1.5 text-sm font-bold text-[var(--primary)] hover:underline"
              >
                <span>Read Terms &amp; Conditions</span>
                <ArrowRight className="h-4 w-4" />
              </Link>
            </div>

            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {[
                {
                  title: "3 Break Passes",
                  price: "₹49",
                  desc: "Light backup for busy weeks. 10-min mindful unlock per pass.",
                },
                {
                  title: "10 Break Passes",
                  price: "₹129",
                  desc: "Most popular · Flexible buffer when life gets hectic.",
                  highlight: true,
                },
                {
                  title: "30 Break Passes",
                  price: "₹299",
                  desc: "Best value · Monthly reserve for heavy schedules.",
                },
                {
                  title: "Pookie Revive",
                  price: "₹29",
                  desc: "Optional instant revive if Pookie faints at 8h+ (or wait for free midnight reset).",
                },
              ].map((pack) => (
                <div
                  key={pack.title}
                  className={`rounded-[22px] border p-5 ${
                    pack.highlight
                      ? "border-[var(--primary)] bg-[var(--primary-soft)]/50"
                      : "border-[var(--hairline)] bg-[var(--surface)]"
                  }`}
                >
                  <div className="flex items-center justify-between">
                    <h3 className="text-base font-extrabold text-[var(--text-primary)]">
                      {pack.title}
                    </h3>
                    <span className="font-metric rounded-full bg-[var(--terracotta-soft)] px-2.5 py-0.5 text-sm font-bold text-[var(--terracotta)]">
                      {pack.price}
                    </span>
                  </div>
                  <p className="mt-2.5 text-xs leading-relaxed text-[var(--text-secondary)]">
                    {pack.desc}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* DOWNLOAD & INSTALL GUIDE */}
        <section className="px-4 pt-8 pb-20 sm:px-6">
          <div className="mx-auto max-w-4xl">
            <div className="bezel-outer">
              <div className="bezel-inner p-8 sm:p-10 text-center">
                <div className="mx-auto flex justify-center">
                  <PookieMascot mood="happy" size={108} />
                </div>
                <h2 className="mt-3 text-3xl font-extrabold tracking-tight text-[var(--text-primary)]">
                  Ready to reclaim your focus?
                </h2>
                <p className="mx-auto mt-2 max-w-lg text-sm text-[var(--text-secondary)]">
                  Download the pre-built Android APK now. On Android 13+, if prompted when enabling Accessibility, tap App Info → ⋮ →{" "}
                  <strong className="text-[var(--text-primary)]">
                    Allow restricted settings
                  </strong>
                  .
                </p>

                <div className="mt-6 flex flex-wrap items-center justify-center gap-4">
                  <a
                    href={SITE_CONFIG.apkDownloadPath}
                    download="no-doom.apk"
                    className="tactile-btn tactile-btn-primary inline-flex items-center gap-2.5 rounded-2xl px-7 py-4 text-base font-extrabold"
                  >
                    <Download className="h-5 w-5" />
                    <span>Download No Doom APK ({SITE_CONFIG.apkVersion})</span>
                  </a>
                </div>

                <div className="mt-6 flex flex-wrap items-center justify-center gap-6 text-xs text-[var(--text-muted)]">
                  <span className="inline-flex items-center gap-1.5">
                    <Clock className="h-3.5 w-3.5" />
                    2-minute setup
                  </span>
                  <Link href="/privacy" className="hover:text-[var(--primary)] underline">
                    Privacy Policy
                  </Link>
                  <Link href="/terms" className="hover:text-[var(--primary)] underline">
                    Terms &amp; Conditions
                  </Link>
                </div>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Footer />
    </div>
  );
}
