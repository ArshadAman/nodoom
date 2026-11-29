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
              <ShieldCheck className="h-3.5 w-3.5" />
              100% Local-First Privacy
            </span>
            <h1 className="mt-3 text-3xl font-extrabold tracking-tight text-[var(--text-primary)] sm:text-4xl">
              Privacy Policy
            </h1>
            <p className="mt-1 text-sm text-[var(--text-muted)]">
              Last updated: {SITE_CONFIG.lastUpdated}
            </p>
          </div>
          <PookieMascot mood="shielded" size={96} interactive={false} />
        </div>

        <div className="mt-8 space-y-6">
          <section className="bezel-outer">
            <div className="bezel-inner p-6 sm:p-8 space-y-3">
              <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
                1. The Short Version: Your Data Never Leaves Your Phone
              </h2>
              <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                <strong>No Doom</strong> is built to protect your attention without harvesting your data. The app requires{" "}
                <strong>no account, no sign-up, and no internet connection</strong> for its core functionality. All app limits, daily usage logs, Focus Scores, Pookie vitality states, and Break Pass ledgers are stored exclusively on your device in a local SQLite database.
              </p>
              <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
                We do <strong>not</strong> operate cloud servers for user data, and the app contains{" "}
                <strong>zero third-party analytics SDKs, zero crash-reporting trackers, and zero advertising SDKs</strong>.
              </p>
            </div>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-4">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              2. Android Permissions &amp; Why We Request Them
            </h2>
            <p className="text-sm text-[var(--text-secondary)]">
              Every permission declared in No Doom&apos;s Android manifest is used strictly on-device for the features you enable:
            </p>

            <div className="space-y-4 text-sm text-[var(--text-secondary)]">
              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/40 p-4">
                <h3 className="font-bold text-[var(--text-primary)]">
                  Installed Apps List (<code>QUERY_ALL_PACKAGES</code>)
                </h3>
                <p className="mt-1">
                  Used locally to display your launchable apps so you can choose which distracting apps to limit. This list is never transmitted off your device.
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/40 p-4">
                <h3 className="font-bold text-[var(--text-primary)]">
                  Usage Access (<code>PACKAGE_USAGE_STATS</code>)
                </h3>
                <p className="mt-1">
                  Used locally to measure daily time spent in the apps you chose to monitor and to compute your Focus Score and Weekly Report.
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/40 p-4">
                <h3 className="font-bold text-[var(--text-primary)]">
                  Accessibility Service (<code>BIND_ACCESSIBILITY_SERVICE</code>)
                </h3>
                <p className="mt-1">
                  Configured with <code>canRetrieveWindowContent=&quot;false&quot;</code>. No Doom only checks which app package name is currently in the foreground so it can display the Focus Lock screen when a daily limit is reached. It <strong>never</strong> reads screen text, keystrokes, passwords, or personal content.
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/40 p-4">
                <h3 className="font-bold text-[var(--text-primary)]">
                  Notification Access (<code>BIND_NOTIFICATION_LISTENER_SERVICE</code>)
                </h3>
                <p className="mt-1">
                  Optional permission used solely for the <strong>5-Min Reply Grace</strong> feature. When you tap a notification from a limited app, No Doom detects the source package name to grant a 5-minute reply window. No Doom <strong>never</strong> reads, logs, or stores your message contents.
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--surface-elevated)]/40 p-4">
                <h3 className="font-bold text-[var(--text-primary)]">
                  Notifications, Foreground Service &amp; Boot Completed
                </h3>
                <p className="mt-1">
                  <code>POST_NOTIFICATIONS</code>, <code>FOREGROUND_SERVICE_SPECIAL_USE</code>, and <code>RECEIVE_BOOT_COMPLETED</code> keep Focus Lock monitoring active reliably, power your optional Evening Recap, and update the Pookie status widget.
                </p>
              </div>
            </div>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              3. In-App Purchases (Google Play Billing)
            </h2>
            <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
              No Doom offers optional consumable purchases (Break Pass packs and Pookie Revive Pack) processed exclusively through <strong>Google Play Billing</strong>. We do not collect, process, or store credit card numbers, billing addresses, or payment credentials. Purchase tokens are verified via Google Play and stored locally on your device.
            </p>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              4. Data Retention &amp; Deletion
            </h2>
            <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
              Because all data is stored locally on your Android device, you have complete control at all times. Uninstalling No Doom or clearing the app&apos;s storage in Android Settings permanently deletes all local usage history, limits, and settings.
            </p>
          </section>

          <section className="rounded-[22px] border border-[var(--hairline)] bg-[var(--surface)] p-6 sm:p-8 space-y-3">
            <h2 className="text-xl font-extrabold text-[var(--text-primary)]">
              5. Contact Us
            </h2>
            <p className="text-sm leading-relaxed text-[var(--text-secondary)]">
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
        </div>
      </main>

      <Footer />
    </div>
  );
}
