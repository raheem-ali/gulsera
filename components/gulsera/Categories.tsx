"use client";

import Link from "next/link";
import { ChevronRight } from "lucide-react";
import { categories, categoryCover, inCategory, products } from "@/lib/gulsera/data";
import { Page } from "./Shell";

const count = (cat: string, sub?: string) => products.filter((p) => inCategory(p, cat, sub)).length;
const items = (n: number) => `${n} ${n === 1 ? "item" : "items"}`;

/** All categories with their picture, item count and sub-categories. */
export default function Categories() {
  return (
    <Page>
    <div className="px-4 pb-10 pt-4">
      <nav aria-label="Breadcrumb" className="text-[12px] text-gs-muted">
        <Link href="/" className="hover:text-gs-pink">Home</Link> / <span className="text-gs-ink">Categories</span>
      </nav>
      <div className="mt-2 flex items-end justify-between gap-3">
        <h1 className="text-[22px] font-semibold text-gs-ink">All categories</h1>
        <p className="text-[12.5px] text-gs-muted">{categories.length} categories · {items(products.length)}</p>
      </div>

      {categories.length === 0 ? (
        <p className="mt-10 text-center text-[13px] text-gs-muted">No categories yet.</p>
      ) : (
        <ul className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5">
          {categories.map((c) => {
            const n = count(c.slug);
            return (
              <li key={c.slug} className="gs-card overflow-hidden rounded-xl border border-gs-border bg-white transition hover:border-gs-pink hover:shadow-md">
                <Link href={`/explore?category=${c.slug}`} className="group block">
                  <div className="gs-skel relative aspect-[4/5] overflow-hidden">
                    {categoryCover(c) ? (
                      <img src={categoryCover(c)} alt="" loading="lazy" className="h-full w-full object-cover object-top transition duration-500 group-hover:scale-105" />
                    ) : (
                      <div className="grid h-full w-full place-items-center bg-gradient-to-br from-gs-blush to-white">
                        <span className="font-promo text-[64px] leading-none text-gs-pink/70">{c.name[0]}</span>
                      </div>
                    )}
                    <span className="absolute left-2 top-2 rounded-full bg-white/95 px-2 py-0.5 text-[11px] font-semibold text-gs-pink">{items(n)}</span>
                  </div>
                  <div className="flex items-center justify-between gap-2 px-3 pt-2.5">
                    <h2 className="text-[14px] font-semibold text-gs-ink group-hover:text-gs-pink">{c.name}</h2>
                    <ChevronRight className="h-4 w-4 shrink-0 text-gs-muted" />
                  </div>
                </Link>
                {c.subs.length > 0 && (
                  <ul className="grid grid-cols-2 gap-1.5 px-3 pb-3 pt-2">
                    {c.subs.map((s) => (
                      <li key={s.slug}>
                        <Link href={`/explore?category=${c.slug}&sub=${s.slug}`} className="flex items-center gap-1.5 rounded-lg border border-gs-border p-1 pr-2 text-[11.5px] leading-tight text-gs-muted hover:border-gs-pink hover:text-gs-pink">
                          {s.image ? <img src={s.image} alt="" loading="lazy" className="h-8 w-8 shrink-0 rounded-md bg-gs-blush object-cover object-top" /> : <span className="grid h-8 w-8 shrink-0 place-items-center rounded-md bg-gs-blush font-promo text-gs-pink">{s.name[0]}</span>}
                          <span className="min-w-0"><span className="block truncate">{s.name}</span><span className="text-[10.5px] text-gs-ink">{items(count(c.slug, s.slug))}</span></span>
                        </Link>
                      </li>
                    ))}
                  </ul>
                )}
                {c.subs.length === 0 && <div className="pb-3" />}
              </li>
            );
          })}
        </ul>
      )}
    </div>
    </Page>
  );
}
