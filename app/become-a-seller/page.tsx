import type { Metadata } from "next";
import { Store } from "lucide-react";
import SolamoComingSoon from "@/components/SolamoComingSoon";

const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const TITLE = "Become a Seller in Pakistan | Solamo.pk";
const DESCRIPTION =
  "Want to sell online in Pakistan? Explore seller opportunities at Solamo.pk and connect your solar or electrical products with potential buyers.";

// Set to true when the page has real content and you want Google to index it.
const GO_LIVE = false;

export const metadata: Metadata = {
  title: { absolute: TITLE },
  description: DESCRIPTION,
  alternates: { canonical: `${SITE_URL}/become-a-seller` },
  openGraph: {
    type: "website",
    title: TITLE,
    description: DESCRIPTION,
    url: `${SITE_URL}/become-a-seller`,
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

export default function BecomeASellerPage() {
  return (
    <SolamoComingSoon
      Icon={Store}
      titleStart="Become a"
      titleAccent="Seller"
      description="Seller registration is opening soon. Soon you'll be able to list your solar products on Solamo and reach customers across Pakistan."
    />
  );
}