import type { Metadata } from "next";
import { Plus_Jakarta_Sans, JetBrains_Mono, Fredoka } from "next/font/google";
import "./globals.css";
import { SITE_CONFIG } from "@/lib/site-config";

const jakarta = Plus_Jakarta_Sans({
  variable: "--font-jakarta",
  subsets: ["latin"],
  weight: ["400", "500", "600", "700", "800"],
});

const jetbrains = JetBrains_Mono({
  variable: "--font-jetbrains",
  subsets: ["latin"],
  weight: ["500", "700"],
});

const fredoka = Fredoka({
  variable: "--font-fredoka",
  subsets: ["latin"],
  weight: ["700"],
});

export const metadata: Metadata = {
  title: `${SITE_CONFIG.appName} — ${SITE_CONFIG.tagline}`,
  description:
    "An Android-first, 100% local-first focus companion that stops endless doomscrolling while keeping important messages and notifications untouched. Meet Pookie.",
  openGraph: {
    title: `${SITE_CONFIG.appName} — Calm Focus Companion for Android`,
    description:
      "Stop endless scrolling without missing important messages. 100% offline-first, zero accounts, zero tracking.",
    type: "website",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      data-theme="light"
      className={`${jakarta.variable} ${jetbrains.variable} ${fredoka.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col">{children}</body>
    </html>
  );
}
