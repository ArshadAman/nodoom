import React from "react";
import Link from "next/link";
import { ShieldCheck, Mail, Code2 } from "lucide-react";
import { SITE_CONFIG } from "@/lib/site-config";

export function Footer() {
  return (
    <footer className="mt-auto border-t border-[var(--hairline)] bg-[var(--surface-elevated)]/60">
      <div className="mx-auto max-w-6xl px-4 py-12 sm:px-6">
        <div className="grid gap-8 md:grid-cols-3">
          <div>
            <div className="flex items-center gap-2.5">
              <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-[var(--primary)] text-white">
                <ShieldCheck className="h-4 w-4" />
              </span>
              <span className="text-base font-extrabold tracking-tight text-[var(--text-primary)]">
                No Doom
              </span>
            </div>
            <p className="mt-3 max-w-xs text-sm leading-relaxed text-[var(--text-secondary)]">
              {SITE_CONFIG.tagline} Built local-first for Android with zero accounts and zero tracking.
            </p>
          </div>

          <div className="grid grid-cols-2 gap-4 text-sm">
            <div className="space-y-2.5">
              <p className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
                Product
              </p>
              <ul className="space-y-2 font-medium text-[var(--text-secondary)]">
                <li>
                  <Link href="/#simulator" className="hover:text-[var(--primary)]">
                    Meet Pookie
                  </Link>
                </li>
                <li>
                  <Link href="/#how-it-works" className="hover:text-[var(--primary)]">
                    How It Works
                  </Link>
                </li>
                <li>
                  <a
                    href={SITE_CONFIG.apkDownloadPath}
                    download="no-doom.apk"
                    className="hover:text-[var(--primary)]"
                  >
                    Download APK ({SITE_CONFIG.apkVersion})
                  </a>
                </li>
              </ul>
            </div>

            <div className="space-y-2.5">
              <p className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
                Legal & Support
              </p>
              <ul className="space-y-2 font-medium text-[var(--text-secondary)]">
                <li>
                  <Link href="/privacy" className="hover:text-[var(--primary)]">
                    Privacy Policy
                  </Link>
                </li>
                <li>
                  <Link href="/terms" className="hover:text-[var(--primary)]">
                    Terms & Conditions
                  </Link>
                </li>
                <li>
                  <a
                    href={`mailto:${SITE_CONFIG.supportEmail}`}
                    className="inline-flex items-center gap-1.5 hover:text-[var(--primary)]"
                  >
                    <Mail className="h-3.5 w-3.5" />
                    <span>Contact</span>
                  </a>
                </li>
              </ul>
            </div>
          </div>

          <div className="flex flex-col justify-between gap-4 md:items-end">
            <a
              href={SITE_CONFIG.githubRepoUrl}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-2 rounded-xl border border-[var(--hairline)] bg-[var(--surface)] px-3.5 py-2 text-xs font-bold text-[var(--text-primary)] hover:border-[var(--primary)] transition-colors w-fit"
            >
              <Code2 className="h-4 w-4" />
              <span>View on GitHub</span>
            </a>
            <p className="text-xs text-[var(--text-muted)]">
              © {new Date().getFullYear()} No Doom · {SITE_CONFIG.supportEmail}
            </p>
          </div>
        </div>
      </div>
    </footer>
  );
}
