import type { Metadata } from "next";
import ProductClient from "./ProductClient";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000/api";
const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, ""); // set your real domain
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`; // put a fallback image in /public
const DEFAULT_CITY = "Pakistan"; // used when the product has no city

type Params = { store: string; brand: string; slug: string };

async function getProduct(slug: string) {
  try {
    const res = await fetch(`${API_URL}/products/${encodeURIComponent(slug)}`, {
      headers: { Accept: "application/json" },
      next: { revalidate: 300 },
    });
    if (!res.ok) return null;
    return await res.json();
  } catch {
    return null;
  }
}

function currentPrice(p: any) {
  const regular = Number(p.regular_price) || 0;
  const sale = p.sale_price != null ? Number(p.sale_price) : 0;
  return sale > 0 && sale < regular ? sale : regular;
}

const trim = (s: string, max: number) => (s.length > max ? s.slice(0, max - 1).trimEnd() + "…" : s);

export async function generateMetadata({
  params,
}: {
  params: Promise<Params>; // Promise works on Next 14 and 15
}): Promise<Metadata> {
  const { store, brand, slug } = await params;
  const product = await getProduct(slug);

  if (!product) {
    return { title: { absolute: "Product Not Found | Solamo Energy" }, robots: { index: false } };
  }

  const city = (product.brand_city || product.tenant_city || "").trim() || DEFAULT_CITY;
  const price = currentPrice(product);

  const title = `${product.name} Price in ${city}`;
  const description = trim(
    price > 0
      ? `Buy ${product.name} in ${city} for Rs. ${price.toLocaleString("en-US")} at Solamo Energy. View specifications and contact us to confirm availability. Get a free quote today!`
      : `Buy ${product.name} in ${city} at Solamo Energy. View specifications and contact us for the latest price and availability. Get a free quote today!`,
    160,
  );

  const url = `${SITE_URL}/${store}/${brand}/${slug}`;
  const image = product.images?.[0] || DEFAULT_OG_IMAGE;

  return {
    title: { absolute: title }, // "absolute" skips any "| Site" template in layout.tsx
    description,
    alternates: { canonical: url },
    openGraph: {
      type: "website",
      title,
      description,
      url,
      siteName: "Solamo Energy",
      images: [{ url: image, alt: product.name }],
    },
    twitter: {
      card: "summary_large_image",
      title,
      description,
      images: [image],
    },
  };
}

export default function Page() {
  return <ProductClient />;
}