import type { Metadata } from "next";
import StartClient from "./StartClient";

const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`;
const SITE_NAME = "Solamo.pk";

const title = "Start Selling Online in Pakistan | Solamo.pk";
const description =
  "Start selling online in Pakistan with Solamo.pk. Explore marketplace opportunities to list your products and reach customers looking for solar equipment.";
const url = `${SITE_URL}/start`;

export const metadata: Metadata = {
  title: { absolute: title },
  description,
  alternates: { canonical: url },
  openGraph: {
    type: "website",
    title,
    description,
    url,
    siteName: SITE_NAME,
    locale: "en_PK",
    images: [{ url: DEFAULT_OG_IMAGE, alt: title }],
  },
  twitter: {
    card: "summary_large_image",
    title,
    description,
    images: [DEFAULT_OG_IMAGE],
  },
};

export default function StartPage() {
  return <StartClient />;
}