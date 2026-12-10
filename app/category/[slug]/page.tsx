import type { Metadata } from "next";
import CategoryShopClient from "./CategoryShopClient";

const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://solamo.pk").replace(/\/+$/, "");
const DEFAULT_OG_IMAGE = `${SITE_URL}/og-default.png`; // put a fallback image in /public
const COUNTRY = "Pakistan";
const SITE_NAME = "Solamo.pk";
const TITLE_MAX = 60;
const DESC_MAX = 160;

type Props = {
  // In Next 15 params is a Promise; in Next 14 it is a plain object.
  // `await` works for both.
  params: Promise<Record<string, string>> | Record<string, string>;
};

const trim = (s: string, max: number) =>
  s.length > max ? s.slice(0, max - 1).trimEnd() + "…" : s;

// "solar-panels" -> "Solar Panels"
const slugToName = (s: string) =>
  decodeURIComponent(s)
    .replace(/[-_]+/g, " ")
    .replace(/\b\w/g, (c) => c.toUpperCase());

// =============================================================
// DYNAMIC META (pattern decoded from the SEO sheet)
// =============================================================
type Kind = "panel" | "battery" | "inverter" | "powerbank" | "generic";

// Works out the category type from its URL slug
function detectKind(slug: string): Kind {
  const s = slug.toLowerCase();
  if (/power[\s-]?bank|all[\s-]?in[\s-]?one/.test(s)) return "powerbank";
  if (/panel/.test(s)) return "panel";
  if (/batter/.test(s)) return "battery";
  if (/inverter/.test(s)) return "inverter";
  return "generic";
}

// Title keyword + description sentence for each category type.
// (Same wording style as your sheet; panels + batteries come straight from it.)
function buildMeta(slug: string): { title: string; description: string } {
  const name = slugToName(slug);
  const c = COUNTRY;
  const s = SITE_NAME;

  let titleCore: string;
  let description: string;

  switch (detectKind(slug)) {
    case "panel":
      titleCore = `Best Solar Panels in ${c}`;
      description = `Explore the best solar panels in ${c} at ${s}. Compare leading brands, panel wattages, specifications, and prices before buying.`;
      break;
    case "battery":
      titleCore = `Lithium Battery Price in ${c}`;
      description = `Compare lithium battery prices in ${c} at ${s}. Explore available brands, battery capacities, and specifications for solar energy storage.`;
      break;
    case "inverter":
      titleCore = `Solar Inverter Price in ${c}`;
      description = `Compare solar inverter prices in ${c} at ${s}. Explore hybrid and off-grid inverters, available brands, and specifications for your solar system.`;
      break;
    case "powerbank":
      titleCore = `Solar Power Bank Price in ${c}`;
      description = `Compare solar power bank prices in ${c} at ${s}. Explore power banks and all-in-one energy storage systems, capacities, and specifications.`;
      break;
    default:
      titleCore = `${name} Price in ${c}`;
      description = `Explore ${name.toLowerCase()} in ${c} at ${s}. Compare available brands, specifications, and prices to find the right product for your needs.`;
  }

  let title = `${titleCore} | ${s}`;
  if (title.length > TITLE_MAX) title = `${name} | ${s}`; // safety net for very long names

  return { title, description: trim(description, DESC_MAX) };
}

// =============================================================
// META TAGS (Google title/description + WhatsApp/Facebook/X preview)
// =============================================================
export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const p = await params;
  const slug = String(p.slug ?? p.category ?? "").toLowerCase();
  const url = `${SITE_URL}/category/${slug}`;

  const { title, description } = buildMeta(slug);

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

export default function CategoryPage() {
  return <CategoryShopClient />;
}