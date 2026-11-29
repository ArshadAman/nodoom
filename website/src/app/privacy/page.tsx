import React from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { ShieldCheck, ArrowLeft } from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { PookieMascot } from "@/components/PookieMascot";
import { SITE_CONFIG } from "@/lib/site-config";

export const metadata: Metadata = {
  title: `Privacy Policy — ${SITE_CONFIG.appName}`,
  description:
    "No Doom is 100% offline-first and local-only. Learn exactly what Android permissions are used and why your messages and screen time never leave your device.",
};

export default function PrivacyPage() {
  return (
    <div className="flex min-h-screen flex-col">
      <Navbar />

      <main className="mx-auto w-full max-w-3xl flex-1 px-4 py-14 sm:px-6">
        <Link
          href="/"
          className="inline-flex items-center gap-1.5 text-xs font-bold text-[var(--primary)] hover:underline"
        >
          <ArrowLeft className="h-3.5 w-3.5" />
          <span>Back to No Doom</span>
        </Link>

        <div className="mt-8 flex flex-col items-start justify-between gap-6 border-b border-[var(--hairline)] pb-8 sm:flex-row sm:items-center">
          <div>
            <span className="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-[var(--primary)]">
              <ShieldCheck className="h-4 w-4" />
              100% Local-First Privacy
            </span>
            <h1 className="mt-2 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
              Privacy Policy
            </h1>
            <p className="mt-1.5 text-sm text-[var(--text-muted)]">
              Last updated: {SITE_CONFIG.lastUpdated}
            </p>
          </div>
          <PookieMascot mood="shielded" size={88} interactive={false} />
        </div>

        <article className="mt-10 space-y-10 text-sm leading-relaxed text-[var(--text-secondary)]">
          <section className="space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              1. Your Data Never Leaves Your Phone
            </h2>
            <p>
              <strong>No Doom</strong> is built to protect your attention without harvesting your data. The app requires{" "}
              <strong>no account, no sign-up, and no internet connection</strong> for its core functionality. All app limits, daily usage logs, Focus Scores, Pookie vitality states, and Break Pass ledgers are stored exclusively on your device in a local SQLite database.
            </p>
            <p>
              We do <strong>not</strong> operate cloud servers for user data, and the app contains{" "}
              <strong>zero third-party analytics SDKs, zero crash-reporting trackers, and zero advertising SDKs</strong>.
            </p>
          </section>

          <section className="space-y-4">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              2. Android Permissions &amp; Why We Request Them
            </h2>
            <p>
              Every permission declared in No Doom&apos;s Android manifest is used strictly on-device for the features you enable:
            </p>

            <div className="divide-y divide-[var(--hairline)] surface-card px-6">
              {[
                {
                  title: "Installed Apps List (QUERY_ALL_PACKAGES)",
                  body: "Used locally to display your launchable apps so you can choose which distracting apps to limit. This list is never transmitted off your device.",
                },
                {
                  title: "Usage Access (PACKAGE_USAGE_STATS)",
                  body: "Used locally to measure daily time spent in the apps you chose to monitor and to compute your Focus Score and Weekly Report.",
                },
                {
                  title: "Accessibility Service (BIND_ACCESSIBILITY_SERVICE)",
                  body: 'Configured with canRetrieveWindowContent="false". No Doom only checks which app package name is currently in the foreground so it can display the Focus Lock screen when a daily limit is reached. It never reads screen text, keystrokes, passwords, or personal content.',
                },
                {
                  title: "Notification Access (BIND_NOTIFICATION_LISTENER_SERVICE)",
                  body: "Optional permission used solely for the 5-Min Reply Grace feature. When you tap a notification from a limited app, No Doom detects the source package name to grant a 5-minute reply window. No Doom never reads, logs, or stores your message contents.",
                },
                {
                  title: "Notifications, Foreground Service & Boot Completed",
                  body: "POST_NOTIFICATIONS, FOREGROUND_SERVICE_SPECIAL_USE, and RECEIVE_BOOT_COMPLETED keep Focus Lock monitoring active reliably, power your optional Evening Recap, and update the Pookie status widget.",
                },
              ].map((perm) => (
                <div key={perm.title} className="py-4">
                  <h3 className="font-bold text-[var(--text-primary)]">
                    {perm.title}
                  </h3>
                  <p className="mt-1">{perm.body}</p>
                </div>
              ))}
            </div>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              3. In-App Purchases (Google Play Billing)
            </h2>
            <p>
              No Doom offers optional consumable purchases (Break Pass packs and Pookie Revive Pack) processed exclusively through <strong>Google Play Billing</strong>. We do not collect, process, or store credit card numbers, billing addresses, or payment credentials. Purchase tokens are verified via Google Play and stored locally on your device.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              4. Data Retention &amp; Deletion
            </h2>
            <p>
              Because all data is stored locally on your Android device, you have complete control at all times. Uninstalling No Doom or clearing the app&apos;s storage in Android Settings permanently deletes all local usage history, limits, and settings.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              5. Contact Us
            </h2>
            <p>
              If you have any questions about this Privacy Policy or how No Doom handles permissions, please email{" "}
              <a
                href={`mailto:${SITE_CONFIG.supportEmail}`}
                className="font-bold text-[var(--primary)] underline"
              >
                {SITE_CONFIG.supportEmail}
              </a>
              .
            </p>
          </section>
        </article>
      </main>

      <Footer />
    </div>
  );
}
