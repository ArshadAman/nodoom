import React from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { FileText, ArrowLeft } from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { PookieMascot } from "@/components/PookieMascot";
import { SITE_CONFIG } from "@/lib/site-config";

export const metadata: Metadata = {
  title: `Terms & Conditions — ${SITE_CONFIG.appName}`,
  description:
    "Terms and Conditions for using the No Doom Android application, direct APK releases, and optional Google Play in-app purchases.",
};

export default function TermsPage() {
  return (
    <div className="flex min-h-screen flex-col">
      <Navbar />

      <main className="mx-auto w-full max-w-4xl flex-1 px-4 py-12 sm:px-6">
        <Link
          href="/"
          className="inline-flex items-center gap-1.5 text-xs font-bold text-[var(--primary)] hover:underline"
        >
          <ArrowLeft className="h-3.5 w-3.5" />
          <span>Back to No Doom</span>
        </Link>

        <div className="mt-6 flex flex-col items-start justify-between gap-6 sm:flex-row sm:items-center">
          <div>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-[var(--primary-soft)] px-3 py-1 text-xs font-bold text-[var(--primary)]">
              <FileText className="h-3.5 w-3.5" />
              Terms of Use
            </span>
            <h1 className="mt-3 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
              Terms &amp; Conditions
            </h1>
            <p className="mt-1 text-sm text-[var(--text-muted)]">
              Last updated: {SITE_CONFIG.lastUpdated}
            </p>
          </div>
          <PookieMascot mood="calm" size={96} interactive={false} />
        </div>

        <div className="mt-8 space-y-6 text-sm leading-relaxed text-[var(--text-secondary)]">
          <section className="bezel-outer">
            <div className="bezel-inner p-6 sm:p-8 space-y-3">
              <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
                1. Acceptance of Terms
              </h2>
              <p>
                By downloading, installing, or using the <strong>No Doom</strong> Android application (whether via Google Play Store or an official APK release from this website or GitHub), you agree to these Terms &amp; Conditions and our{" "}
                <Link href="/privacy" className="font-bold text-[var(--primary)] underline">
                  Privacy Policy
                </Link>
                .
              </p>
            </div>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              2. License &amp; Intended Use
            </h2>
            <p>
              No Doom grants you a personal, non-exclusive, non-transferable, revocable license to use the application on Android devices you own or control. You agree not to reverse-engineer, redistribute modified binaries as official releases, or use the app for any unlawful purpose.
            </p>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              3. Optional Paid Features &amp; Google Play Billing
            </h2>
            <p>
              Core focus limits, Pomodoro timers, and Pookie companion features are available without payment. Optional consumable items—including <strong>Break Pass Packs</strong> (3, 10, or 30 passes) and the <strong>Pookie Revive Pack</strong>—are sold exclusively through <strong>Google Play Billing</strong>.
            </p>
            <ul className="list-disc pl-5 space-y-1.5">
              <li>
                All prices shown in the app (such as ₹49, ₹129, ₹299, or ₹29) are subject to regional Google Play currency conversion and taxes.
              </li>
              <li>
                Because Break Passes are consumable digital items stored locally on-device, purchases are final and subject to Google Play&apos;s refund policies.
              </li>
              <li>
                Uninstalling the app or clearing app storage may remove locally stored Break Pass balances.
              </li>
            </ul>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              4. Digital Wellbeing Disclaimer
            </h2>
            <p>
              No Doom is a personal productivity and digital wellbeing tool. It is <strong>not</strong> a medical, psychological, or therapeutic device and does not provide clinical advice. You remain solely responsible for your device settings, emergency access, and app usage decisions.
            </p>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              5. Limitation of Liability
            </h2>
            <p>
              To the maximum extent permitted by applicable law, No Doom is provided &ldquo;as is&rdquo; without warranties of any kind. We are not liable for any indirect, incidental, or consequential damages arising from app blocking behavior, missed notifications, or device-specific OEM background restrictions.
            </p>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              6. Contact
            </h2>
            <p>
              Questions about these Terms? Reach out to{" "}
              <a
                href={`mailto:${SITE_CONFIG.supportEmail}`}
                className="font-bold text-[var(--primary)] underline"
              >
                {SITE_CONFIG.supportEmail}
              </a>
              .
            </p>
          </section>
        </div>
      </main>

      <Footer />
    </div>
  );
}
