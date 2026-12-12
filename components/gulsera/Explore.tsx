"use client";

import { useMemo, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { SlidersHorizontal, X } from "lucide-react";
import { categories, collections, occasions, products, sellers } from "@/lib/gulsera/data";
import { Page } from "./Shell";
import { EmptyState, ProductCard } from "./ui";

const SORTS = [
  { v: "relevance", l: "Recommended" },
  { v: "new", l: "Newest" },
  { v: "price-asc", l: "Price: low to high" },
  { v: "price-desc", l: "Price: high to low" },
];
const SIZES = ["XS", "S", "M", "L", "XL"];
const PRICES = [
  { v: "0-5000", l: "Under PKR 5,000" },
  { v: "5000-7500", l: "PKR 5,000 – 7,500" },
  { v: "7500-999999", l: "PKR 7,500 and up" },
];

export default function Explore() {
  const sp = useSearchParams();
  const router = useRouter();
  const path = usePathname();
  const [open, setOpen] = useState(false);

  const get = (k: string) => sp.get(k) ?? "";
  const set = (k: string, v: string) => {
    const n = new URLSearchParams(sp.toString());
    if (v) n.set(k, v);
    else n.delete(k);
    router.replace(`${path}?${n.toString()}`, { scroll: false });
  };

  const q = get("q").toLowerCase();
  const f = { category: get("category"), occasion: get("occasion"), collection: get("collection"), brand: get("brand"), size: get("size"), color: get("color"), price: get("price"), stock: get("stock"), sort: get("sort") || "relevance" };

  const colors = useMemo(() => [...new Map(products.flatMap((p) => p.colors).map((c) => [c.name, c])).values()], []);

  const list = useMemo(() => {
    let l = products.filter((p) => {
      if (q && !`${p.name} ${p.category} ${p.fabric} ${p.description}`.toLowerCase().includes(q)) return false;
      if (f.category && p.category !== f.category) return false;
      if (f.occasion && !p.occasions.includes(f.occasion)) return false;
      if (f.collection && p.collection !== f.collection) return false;
      if (f.brand && p.seller !== f.brand) return false;
      if (f.size && !p.sizes.includes(f.size)) return false;
      if (f.color && !p.colors.some((c) => c.name === f.color)) return false;
      if (f.stock === "in" && p.stock === 0) return false;
      if (f.price) {
        const [a, b] = f.price.split("-").map(Number);
        if (p.price < a || p.price >= b) return false;
      }
      return true;
    });
    if (f.sort === "deals") l = l.filter((p) => p.compareAt).sort((a, b) => (b.compareAt! - b.price) / b.compareAt! - (a.compareAt! - a.price) / a.compareAt!);
    if (f.sort === "new") l = [...l].sort((a, b) => b.createdAt - a.createdAt);
    if (f.sort === "price-asc") l = [...l].sort((a, b) => a.price - b.price);
    if (f.sort === "price-desc") l = [...l].sort((a, b) => b.price - a.price);
    return l;
  }, [q, f.category, f.occasion, f.collection, f.brand, f.size, f.color, f.price, f.stock, f.sort]);

  const active = (["category", "occasion", "collection", "brand", "size", "color", "price", "stock"] as const).filter((k) => f[k]);
  const label = (k: string, v: string) =>
    k === "category" ? categories.find((c) => c.slug === v)?.name
    : k === "occasion" ? occasions.find((o) => o.slug === v)?.name
    : k === "collection" ? collections.find((c) => c.slug === v)?.name
    : k === "brand" ? sellers.find((s) => s.slug === v)?.name
    : k === "price" ? PRICES.find((p) => p.v === v)?.l
    : k === "stock" ? "In stock"
    : k === "size" ? `Size ${v}` : v;

  const title = f.category ? label("category", f.category) : f.collection ? label("collection", f.collection) : f.occasion ? label("occasion", f.occasion) : q ? `Results for “${get("q")}”` : "Explore";

  const Chip = ({ on, children, onClick }: { on: boolean; children: React.ReactNode; onClick: () => void }) => (
    <button type="button" onClick={onClick} aria-pressed={on} className={`min-h-10 rounded-full border px-4 text-[13px] ${on ? "border-gs-burgundy bg-gs-burgundy text-white" : "border-gs-border text-gs-ink hover:border-gs-rose"}`}>
      {children}
    </button>
  );

  const filters = (
    <div className="space-y-6">
      <Group title="Category">{categories.map((c) => <Chip key={c.slug} on={f.category === c.slug} onClick={() => set("category", f.category === c.slug ? "" : c.slug)}>{c.name}</Chip>)}</Group>
      <Group title="Size">{SIZES.map((s) => <Chip key={s} on={f.size === s} onClick={() => set("size", f.size === s ? "" : s)}>{s}</Chip>)}</Group>
      <Group title="Colour">
        {colors.map((c) => (
          <Chip key={c.name} on={f.color === c.name} onClick={() => set("color", f.color === c.name ? "" : c.name)}>
            <span className="mr-1.5 inline-block h-3 w-3 rounded-full border border-black/10 align-[-1px]" style={{ background: c.hex }} />{c.name}
          </Chip>
        ))}
      </Group>
      <Group title="Price">{PRICES.map((p) => <Chip key={p.v} on={f.price === p.v} onClick={() => set("price", f.price === p.v ? "" : p.v)}>{p.l}</Chip>)}</Group>
      <Group title="Brand">{sellers.map((s) => <Chip key={s.slug} on={f.brand === s.slug} onClick={() => set("brand", f.brand === s.slug ? "" : s.slug)}>{s.name}</Chip>)}</Group>
      <Group title="Availability"><Chip on={f.stock === "in"} onClick={() => set("stock", f.stock ? "" : "in")}>In stock only</Chip></Group>
    </div>
  );

  return (
    <Page>
      <div className="px-4">
        <h1 className="text-[22px] font-semibold text-gs-burgundy">{title}</h1>
        {/* categories quick row */}
        <div className="no-scrollbar -mx-4 mt-3 flex gap-2 overflow-x-auto px-4">
          <Chip on={!f.category} onClick={() => set("category", "")}>All</Chip>
          {categories.map((c) => <Chip key={c.slug} on={f.category === c.slug} onClick={() => set("category", c.slug)}>{c.name}</Chip>)}
        </div>
        <div className="mt-4 flex items-center gap-2">
          <button type="button" onClick={() => setOpen(true)} className="flex min-h-10 items-center gap-2 rounded-full border border-gs-border px-4 text-[13px] font-medium md:hidden">
            <SlidersHorizontal className="h-4 w-4" /> Filters{active.length ? ` (${active.length})` : ""}
          </button>
          <p className="text-[13px] text-gs-muted">{list.length} {list.length === 1 ? "item" : "items"}</p>
          <label className="ml-auto flex items-center gap-2 text-[13px] text-gs-muted">
            <span className="hidden sm:inline">Sort</span>
            <select value={f.sort} onChange={(e) => set("sort", e.target.value === "relevance" ? "" : e.target.value)} className="min-h-10 rounded-full border border-gs-border bg-white px-3 text-[13px] text-gs-ink outline-none">
              {SORTS.map((s) => <option key={s.v} value={s.v}>{s.l}</option>)}
            </select>
          </label>
        </div>
        {active.length > 0 && (
          <div className="mt-3 flex flex-wrap gap-2">
            {active.map((k) => (
              <button key={k} type="button" onClick={() => set(k, "")} className="flex min-h-9 items-center gap-1 rounded-full bg-gs-blush px-3 text-[12px] text-gs-burgundy">
                {label(k, f[k])} <X className="h-3.5 w-3.5" />
              </button>
            ))}
            <button type="button" onClick={() => router.replace(q ? `${path}?q=${encodeURIComponent(get("q"))}` : path, { scroll: false })} className="min-h-9 px-2 text-[12px] font-semibold text-gs-burgundy underline">
              Clear filters
            </button>
          </div>
        )}
      </div>

      <div className="mt-5 flex gap-8 px-4">
        <aside className="hidden w-64 shrink-0 md:block">{filters}</aside>
        <div className="flex-1">
          {list.length === 0 ? (
            <EmptyState title="Nothing found" text="Try another search or clear a few filters." action="Clear filters" href="/explore" />
          ) : (
            <div className="grid grid-cols-2 gap-x-3 gap-y-6 sm:grid-cols-3 lg:grid-cols-4">
              {list.map((p) => <ProductCard key={p.id} p={p} />)}
            </div>
          )}
        </div>
      </div>

      {open && (
        <div className="fixed inset-0 z-50 flex flex-col bg-white md:hidden" role="dialog" aria-modal="true" aria-label="Filters">
          <div className="flex items-center justify-between border-b border-gs-border px-4 py-3">
            <p className="text-[17px] font-semibold">Filters</p>
            <button type="button" onClick={() => setOpen(false)} aria-label="Close filters" className="grid h-11 w-11 place-items-center"><X className="h-6 w-6" /></button>
          </div>
          <div className="flex-1 overflow-y-auto p-4">{filters}</div>
          <div className="pb-safe border-t border-gs-border p-4">
            <button type="button" onClick={() => setOpen(false)} className="min-h-12 w-full rounded-xl bg-gs-burgundy font-semibold text-white">Show {list.length} items</button>
          </div>
        </div>
      )}
    </Page>
  );
}

function Group({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div>
      <p className="mb-2 text-[13px] font-semibold text-gs-ink">{title}</p>
      <div className="flex flex-wrap gap-2">{children}</div>
    </div>
  );
}
