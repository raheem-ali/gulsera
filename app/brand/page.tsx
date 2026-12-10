import type { Metadata } from "next";
import BrandsClient from "./BrandsClient";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000/api";
const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`; // put a fallback image in /public
const COUNTRY = "Pakistan";
const SITE_NAME = "Solamo.pk";
const DESC_MAX = 160;

const trim = (s: string, max: number) =>
  s.length > max ? s.slice(0, max - 1).trimEnd() + "…" : s;

// "A", "A and B", "A, B and C"
const joinList = (items: string[]) =>
  items.length <= 1
    ? items.join("")
    : `${items.slice(0, -1).join(", ")} and ${items[items.length - 1]}`;

// Reads every product and counts products per brand (same data your page shows)
async function getBrandStats(): Promise<{ total: number; top: string[] }> {
  try {
    const res = await fetch(`${API_URL}/products?per_page=200`, {
      headers: { Accept: "application/json" },
      next: { revalidate: 300 },
    });
    if (!res.ok) return { total: 0, top: [] };
    const json = await res.json();
    const all: any[] = Array.isArray(json?.data) ? json.data : [];

    const counts = new Map<string, number>();
    for (const p of all) {
      const name = String(p.brand_name || "").trim();
      if (name) counts.set(name, (counts.get(name) || 0) + 1);
    }

    const sorted = Array.from(counts.entries()).sort((a, b) => b[1] - a[1]);
    return { total: counts.size, top: sorted.slice(0, 3).map(([name]) => name) };
  } catch {
    return { total: 0, top: [] };
  }
}

export async function generateMetadata(): Promise<Metadata> {
  const { total, top } = await getBrandStats();

  const title = `Solar Brands in ${COUNTRY} | ${SITE_NAME}`;

  const description = trim(
    total > 0
      ? `Browse ${total} solar and electrical brand${total === 1 ? "" : "s"} in ${COUNTRY} at ${SITE_NAME}${
          top.length ? `, including ${joinList(top)}` : ""
        }. Compare products, specifications, and prices from each brand.`
      : `Browse solar and electrical brands in ${COUNTRY} at ${SITE_NAME}. Compare products, specifications, and prices from each brand.`,
    DESC_MAX,
  );

  const url = `${SITE_URL}/brand`;

  return {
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
}

export default function BrandsPage() {
  return <BrandsClient />;
}