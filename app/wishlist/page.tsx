import type { Metadata } from "next";
import WishlistClient from "./WishlistClient";

const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`;
const SITE_NAME = "Solamo.pk";

const title = "Online Shopping Wishlist in Pakistan | Solamo.pk";
const description =
  "Save products you want to buy with your Solamo.pk wishlist. Organize your favorite solar panels, batteries, inverters, and accessories for later.";
const url = `${SITE_URL}/wishlist`;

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

export default function WishlistPage() {
  return <WishlistClient />;
}