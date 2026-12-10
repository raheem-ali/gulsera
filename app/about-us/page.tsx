import type { Metadata } from "next";
import { Info } from "lucide-react";
import SolamoComingSoon from "@/components/SolamoComingSoon";

const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const TITLE = "Solar Products Company in Pakistan | Solamo.pk";
const DESCRIPTION =
  "Discover solar products at Solamo.pk, a marketplace for solar panels, inverters, batteries, and accessories in Pakistan. Explore products and compare options.";

// Set to true when the page has real content and you want Google to index it.
const GO_LIVE = false;

export const metadata: Metadata = {
  title: { absolute: TITLE },
  description: DESCRIPTION,
  alternates: { canonical: `${SITE_URL}/about-us` },
  openGraph: {
    type: "website",
    title: TITLE,
    description: DESCRIPTION,
    url: `${SITE_URL}/about-us`,
    siteName: "Solamo.pk",
    locale: "en_PK",
    images: [{ url: `${SITE_URL}/og-default.png`, alt: TITLE }],
  },
  twitter: {
    card: "summary_large_image",
    title: TITLE,
    description: DESCRIPTION,
    images: [`${SITE_URL}/og-default.png`],
  },
  robots: GO_LIVE ? { index: true, follow: true } : { index: false, follow: true },
};

export default function AboutUsPage() {
  return (
    <SolamoComingSoon
      Icon={Info}
      titleStart="About"
      titleAccent="Us"
      description="We're preparing our story and team details. This page will be live very soon."
    />
  );
}