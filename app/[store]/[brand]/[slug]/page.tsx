import type { Metadata } from "next";
import ProductClient from "./ProductClient";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000/api";
const API_ORIGIN = API_URL.replace(/\/api\/?$/, "");
const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`; // put a fallback image in /public
const COUNTRY = "Pakistan";
const SITE_NAME = "Solamo.pk";
const TITLE_MAX = 60;
const DESC_MAX = 160;

type Params = { store: string; brand: string; slug: string };

// =============================================================
// helpers
// =============================================================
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

const trim = (s: string, max: number) =>
  s.length > max ? s.slice(0, max - 1).trimEnd() + "…" : s;

// Social apps (WhatsApp, Facebook, X) need a FULL public https:// image link
function toAbsoluteImage(v?: string | null) {
  if (!v) return DEFAULT_OG_IMAGE;
  if (/^https?:\/\//i.test(v)) return v;
  if (v.startsWith("//")) return `https:${v}`;
  return `${API_ORIGIN}/${v.replace(/^\/+/, "")}`;
}

// Same slug always gives the same number (so the wording never changes between loads)
const hash = (s: string) => {
  let h = 0;
  for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) >>> 0;
  return h;
};

// Strip the editor's HTML so the schema description is plain text
const stripHtml = (html?: string | null) =>
  (html || "")
    .replace(/<[^>]*>/g, " ")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/\s+/g, " ")
    .trim();

// Find a spec in product.attributes by name (e.g. "Wattage", "Warranty")
function findAttr(product: any, pattern: RegExp): string {
  const hit = (product.attributes || []).find((a: any) =>
    pattern.test(String(a.attribute_name || "")),
  );
  return hit ? String(hit.attribute_value || "").trim() : "";
}

// =============================================================
// DYNAMIC META (pattern decoded from the SEO sheet)
// =============================================================

// Makes sure the full brand name is in the product name:
//   "Canadian 585W"  + brand "Canadian Solar" -> "Canadian Solar 585W"
//   "585W"           + brand "Canadian Solar" -> "Canadian Solar 585W"
//   "Fixon Energy X" + brand "Fixon Energy"   -> unchanged
function displayName(product: any): string {
  const name = String(product.name || "").trim();
  const brand = String(product.brand_name || "").trim();
  if (!brand) return name;

  const squash = (s: string) => s.toLowerCase().replace(/[^a-z0-9]/g, "");
  if (squash(name).includes(squash(brand))) return name; // full brand already there

  const first = brand.split(/\s+/)[0];
  if (first.length >= 3 && name.toLowerCase().startsWith(first.toLowerCase())) {
    // name starts with the brand's first word only -> swap in the full brand
    return `${brand}${name.slice(first.length)}`.replace(/\s+/g, " ").trim();
  }
  if (first.length >= 3 && squash(name).includes(squash(first))) return name;

  return `${brand} ${name}`;
}

// Title: "{name} Price in Pakistan | Solamo.pk"
// Too long? drop "in Pakistan". Still too long? shorten the name.
function buildTitle(product: any): string {
  const name = displayName(product);
  const suffix = ` | ${SITE_NAME}`;

  const full = `${name} Price in ${COUNTRY}${suffix}`;
  if (full.length <= TITLE_MAX) return full;

  const short = `${name} Price${suffix}`;
  if (short.length <= TITLE_MAX) return short;

  const room = TITLE_MAX - ` Price${suffix}`.length;
  return `${trim(name, room)} Price${suffix}`;
}

type Kind = "panel" | "battery" | "inverter" | "powerbank" | "generic";

function detectKind(product: any): Kind {
  const hay = `${product.category_name || ""} ${product.category_slug || ""}`.toLowerCase();
  const name = String(product.name || "").toLowerCase();

  if (/power[\s-]?bank|all[\s-]?in[\s-]?one/.test(hay)) return "powerbank";
  if (/panel/.test(hay)) return "panel";
  if (/batter/.test(hay)) return "battery";
  if (/inverter/.test(hay)) return "inverter";

  if (/all[\s-]?in[\s-]?one/.test(name)) return "powerbank";
  if (/panel|\d+\s?w\b/.test(name)) return "panel";
  if (/batter/.test(name)) return "battery";
  if (/inverter/.test(name)) return "inverter";
  return "generic";
}

const KIND_WORDS: Record<Kind, { noun: string; spec: string; useCase: string }> = {
  panel: { noun: "panel", spec: "panel specifications", useCase: "solar installation" },
  battery: { noun: "battery", spec: "battery specifications", useCase: "energy storage" },
  inverter: { noun: "inverter", spec: "inverter specifications", useCase: "solar system" },
  powerbank: { noun: "power bank", spec: "product specifications", useCase: "backup power" },
  generic: { noun: "product", spec: "product specifications", useCase: "solar setup" },
};

// The sentence styles used in your sheet. One is picked per product (by slug).
function buildDescription(product: any, slug: string): string {
  const n = displayName(product);
  const c = COUNTRY;
  const s = SITE_NAME;
  const { noun, spec, useCase } = KIND_WORDS[detectKind(product)];

  const variants = [
    `Check the ${n} price in ${c} at ${s}. Compare product specifications and explore options for your ${useCase}.`,
    `Explore the ${n} price in ${c} at ${s}. Check ${spec} and compare available options for your solar system.`,
    `Looking for the ${n} price in ${c}? Explore ${spec} and available product options at ${s}.`,
    `Find the ${n} price in ${c}. Explore product details, compare specifications, and check availability at ${s}.`,
    `Explore the ${n} price in ${c} at ${s}. Review ${spec} and compare available solar products.`,
    `Check the ${n} ${noun} price in ${c}. Explore product specifications and compare solar ${noun} options at ${s}.`,
  ];

  return variants[hash(slug) % variants.length];
}

// =============================================================
// PRODUCT SCHEMA (JSON-LD) - built from the real product data
// =============================================================
function buildProductJsonLd(product: any, store: string, brand: string, slug: string) {
  const url = `${SITE_URL}/${store}/${brand}/${slug}`;
  const price = currentPrice(product);

  const images = (product.images || []).map((i: string) => toAbsoluteImage(i));
  const description =
    trim(stripHtml(product.description), 500) ||
    product.subtitle ||
    buildDescription(product, slug);

  // Specs: only include the ones that actually exist for this product
  const specs = [
    { name: "Wattage", value: findAttr(product, /watt|power/i) },
    { name: "Technology", value: findAttr(product, /technolog|cell type|type/i) },
    { name: "Warranty", value: findAttr(product, /warrant/i) },
  ].filter((s) => s.value);

  return {
    "@context": "https://schema.org",
    "@type": "Product",
    "@id": `${url}#product`,
    name: displayName(product),
    description,
    ...(images.length && { image: images }),
    sku: String(product.sku || product.id),
    brand: { "@type": "Brand", name: product.brand_name },
    ...(product.category_name && { category: product.category_name }),
    ...(specs.length && {
      additionalProperty: specs.map((s) => ({
        "@type": "PropertyValue",
        name: s.name,
        value: s.value,
      })),
    }),
    // No price = no offers block (Google rejects empty/zero prices)
    ...(price > 0 && {
      offers: {
        "@type": "Offer",
        url,
        priceCurrency: "PKR",
        price: String(price),
        availability:
          product.stock_status === "in_stock"
            ? "https://schema.org/InStock"
            : "https://schema.org/OutOfStock",
        itemCondition: "https://schema.org/NewCondition",
        seller: {
          "@type": "Organization",
          name: product.tenant_name || "Solamo",
          url: `${SITE_URL}/`,
        },
      },
    }),
  };
}

// =============================================================
// META TAGS (Google title/description + WhatsApp/Facebook/X preview)
// =============================================================
export async function generateMetadata({
  params,
}: {
  params: Promise<Params>;
}): Promise<Metadata> {
  const { store, brand, slug } = await params;
  const product = await getProduct(slug);

  if (!product) {
    return {
      title: { absolute: `Product Not Found | ${SITE_NAME}` },
      robots: { index: false },
    };
  }

  const title = buildTitle(product);
  const description = trim(buildDescription(product, slug), DESC_MAX);
  const price = currentPrice(product);

  const url = `${SITE_URL}/${store}/${brand}/${slug}`;
  const image = toAbsoluteImage(product.images?.[0]);

  return {
    title: { absolute: title }, // "absolute" skips any "| Site" template in layout.tsx
    description,
    alternates: { canonical: url },
    openGraph: {
      type: "website",
      title,
      description,
      url,
      siteName: SITE_NAME,
      locale: "en_PK",
      images: [{ url: image, alt: product.name }],
    },
    twitter: {
      card: "summary_large_image",
      title,
      description,
      images: [image],
    },
    ...(price > 0 && {
      other: {
        "product:price:amount": String(price),
        "product:price:currency": "PKR",
      },
    }),
  };
}

// =============================================================
// PAGE
// =============================================================
export default async function Page({ params }: { params: Promise<Params> }) {
  const { store, brand, slug } = await params;
  const product = await getProduct(slug);

  // Only output the schema when the product really exists (never an empty template)
  const jsonLd = product ? buildProductJsonLd(product, store, brand, slug) : null;

  return (
    <>
      {jsonLd && (
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(jsonLd).replace(/</g, "\\u003c"),
          }}
        />
      )}
      <ProductClient />
    </>
  );
}