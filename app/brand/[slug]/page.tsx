import type { Metadata } from "next";
import BrandShopClient from "./brandclient";
import { slugify, priceInfo } from "@/lib/api-products";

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

const titleCase = (s: string) =>
  s.replace(/-/g, " ").replace(/\b\w/g, (c) => c.toUpperCase());

type BrandStats = {
  name: string;
  logo: string | null;
  total: number;
  categories: string[]; // top categories by product count
  minPrice: number | null;
};

// Reads every product, keeps this brand's, and summarises them
// (same data and same slug matching your page uses)
async function getBrandStats(brandSlug: string): Promise<BrandStats> {
  const empty: BrandStats = {
    name: titleCase(brandSlug),
    logo: null,
    total: 0,
    categories: [],
    minPrice: null,
  };

  try {
    const res = await fetch(`${API_URL}/products?per_page=200`, {
      headers: { Accept: "application/json" },
      next: { revalidate: 300 },
    });
    if (!res.ok) return empty;
    const json = await res.json();
    const all: any[] = Array.isArray(json?.data) ? json.data : [];

    const mine = all.filter((p) => slugify(p.brand_name) === brandSlug);
    if (mine.length === 0) return empty;

    const catCounts = new Map<string, number>();
    let minPrice: number | null = null;

    for (const p of mine) {
      const c = String(p.category_name || "").trim();
      if (c) catCounts.set(c, (catCounts.get(c) || 0) + 1);

      const price = priceInfo(p).current;
      if (price > 0 && (minPrice === null || price < minPrice)) minPrice = price;
    }

    const categories = Array.from(catCounts.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 3)
      .map(([name]) => name);

    return {
      name: mine[0].brand_name || empty.name,
      logo: mine[0].brand_logo || null,
      total: mine.length,
      categories,
      minPrice,
    };
  } catch {
    return empty;
  }
}

type Props = {
  params: Promise<{ brand?: string; slug?: string }>;
};

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const p = await params;
  const brandSlug = String(p.brand ?? p.slug ?? "").toLowerCase();
  const { name, logo, total, categories, minPrice } = await getBrandStats(brandSlug);

  const title = `${name} Products in ${COUNTRY} | ${SITE_NAME}`;

  const description = trim(
    total > 0
      ? `Shop ${total} ${name} product${total === 1 ? "" : "s"} in ${COUNTRY} at ${SITE_NAME}${
          categories.length ? `, including ${joinList(categories)}` : ""
        }${minPrice ? `. Prices start from PKR ${minPrice.toLocaleString("en-PK")}` : ""}. Compare specifications and prices.`
      : `Shop ${name} products in ${COUNTRY} at ${SITE_NAME}. Compare specifications and prices.`,
    DESC_MAX,
  );

  const url = `${SITE_URL}/brand/${brandSlug}`;
  const image = logo && /^https?:\/\//i.test(logo) ? logo : DEFAULT_OG_IMAGE;

  return {
    title: { absolute: title },
    description,
    alternates: { canonical: url },
    // Don't index brand pages that have no products
    robots: total === 0 ? { index: false, follow: true } : undefined,
    openGraph: {
      type: "website",
      title,
      description,
      url,
      siteName: SITE_NAME,
      locale: "en_PK",
      images: [{ url: image, alt: title }],
    },
    twitter: {
      card: "summary_large_image",
      title,
      description,
      images: [image],
    },
  };
}

export default function BrandShopPage() {
  return <BrandShopClient />;
}