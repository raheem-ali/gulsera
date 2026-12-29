import type { MetadataRoute } from "next";
import { API_URL } from "@/lib/gulsera/api";

export const dynamic = "force-dynamic";
const SITE = process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const pages = ["", "/explore"].map((r) => ({ url: SITE + r }));
  try {
    for (let page = 1, last = 1; page <= last; page++) {
      const r = await (await fetch(`${API_URL}/products?per_page=100&page=${page}`, { cache: "no-store" })).json();
      pages.push(...r.data.map((p: { slug: string }) => ({ url: `${SITE}/product/${p.slug}` })));
      last = r.last_page;
    }
  } catch { /* API offline: list the fixed pages only */ }
  return pages;
}
