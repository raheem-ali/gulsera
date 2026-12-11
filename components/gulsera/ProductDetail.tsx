"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowLeft, Check, Mail, Ruler, RotateCcw, Truck, X } from "lucide-react";
import { categoryBySlug, money, products, sellerBySlug, type Product } from "@/lib/gulsera/data";
import { useShop } from "@/lib/gulsera/shop";
import { CITIES, OTHER_CITY, quote } from "@/lib/gulsera/delivery";
import { BagButton, Page } from "./Shell";
import { Button, ProductCard, SaveButton } from "./ui";

const SIZE_GUIDE = [
  ["XS", "32", "26", "41"],
  ["S", "34", "28", "42"],
  ["M", "36", "30", "43"],
  ["L", "38", "32", "44"],
  ["XL", "40", "34", "45"],
];

export default function ProductDetail({ p }: { p: Product }) {
  const { addToBag, city, setCity, deliveryOf } = useShop();
  const seller = sellerBySlug(p.seller)!;
  const [img, setImg] = useState(0);
  const [size, setSize] = useState("");
  const [color, setColor] = useState(p.colors.length === 1 ? p.colors[0].name : "");
  const [error, setError] = useState("");
  const [added, setAdded] = useState(false);
  const [guide, setGuide] = useState(false);
  const soldOut = p.stock === 0;
  const dq = (() => { const d = deliveryOf(p.seller); return d ? quote(d, city, p.price) : { available: false as const }; })();
  const more = products.filter((x) => x.id !== p.id && (x.category === p.category || x.seller === p.seller)).slice(0, 6);

  const add = () => {
    if (!size || !color) {
      setError(!size && !color ? "Please choose a size and colour." : !size ? "Please choose a size." : "Please choose a colour.");
      return;
    }
    addToBag({ productId: p.id, size, color, qty: 1 });
    setError("");
    setAdded(true);
  };

  return (
    <Page search={false}>
      <div className="md:grid md:grid-cols-2 md:gap-10 md:px-4">
        {/* gallery */}
        <div className="relative">
          <Link href="/explore" aria-label="Back to explore" className="absolute left-3 top-3 z-10 grid h-11 w-11 place-items-center rounded-full bg-white/90 md:hidden">
            <ArrowLeft className="h-5 w-5" />
          </Link>
          <div className="aspect-[3/4] overflow-hidden bg-gs-ivory md:rounded-2xl">
            <img src={p.images[img]} alt={p.name} className="h-full w-full object-cover object-top" />
          </div>
          {p.images.length > 1 && (
            <div className="mt-3 flex gap-2 px-4 md:px-0">
              {p.images.map((src, i) => (
                <button key={src} type="button" onClick={() => setImg(i)} aria-label={`Photo ${i + 1}`} className={`h-20 w-16 overflow-hidden rounded-lg border-2 ${i === img ? "border-gs-burgundy" : "border-transparent"}`}>
                  <img src={src} alt="" className="h-full w-full object-cover object-top" />
                </button>
              ))}
            </div>
          )}
        </div>

        {/* info */}
        <div className="px-4 pt-5 md:px-0 md:pt-0">
          <div className="flex items-start gap-2">
            <div className="flex-1">
              <Link href={`/brand/${seller.slug}`} className="text-[12px] font-semibold tracking-[.12em] text-gs-muted">{seller.logoText}</Link>
              <h1 className="mt-1 text-[22px] font-semibold leading-tight text-gs-ink md:text-[26px]">{p.name}</h1>
            </div>
            <SaveButton id={p.id} />
          </div>
          <p className="mt-2 flex items-baseline gap-2">
            <span className="text-[22px] font-bold text-gs-burgundy">{money(p.price)}</span>
            {p.compareAt && <span className="text-[14px] text-gs-muted line-through">{money(p.compareAt)}</span>}
          </p>
          <p className={`mt-1 text-[13px] font-medium ${soldOut ? "text-gs-muted" : p.stock <= 5 ? "text-amber-700" : "text-green-700"}`}>
            {soldOut ? "Sold out" : p.stock <= 5 ? `Only ${p.stock} left` : "In stock"}
          </p>

          <div className="mt-5">
            <p className="mb-2 text-[13px] font-semibold">Colour{color && <span className="font-normal text-gs-muted">: {color}</span>}</p>
            <div className="flex flex-wrap gap-2">
              {p.colors.map((c) => (
                <button key={c.name} type="button" onClick={() => setColor(c.name)} aria-label={c.name} aria-pressed={color === c.name} className={`grid h-11 w-11 place-items-center rounded-full border-2 ${color === c.name ? "border-gs-burgundy" : "border-transparent"}`}>
                  <span className="h-8 w-8 rounded-full border border-black/10" style={{ background: c.hex }} />
                </button>
              ))}
            </div>
          </div>

          <div className="mt-4">
            <div className="mb-2 flex items-center justify-between">
              <p className="text-[13px] font-semibold">Size</p>
              <button type="button" onClick={() => setGuide(true)} className="flex min-h-10 items-center gap-1 text-[13px] font-medium text-gs-burgundy underline">
                <Ruler className="h-4 w-4" /> Size guide
              </button>
            </div>
            <div className="flex flex-wrap gap-2">
              {["XS", "S", "M", "L", "XL"].map((s) => {
                const has = p.sizes.includes(s);
                return (
                  <button key={s} type="button" disabled={!has || soldOut} onClick={() => setSize(s)} aria-pressed={size === s} className={`h-11 min-w-12 rounded-lg border px-3 text-[14px] ${size === s ? "border-gs-burgundy bg-gs-burgundy text-white" : "border-gs-border"} disabled:text-gs-rose disabled:line-through`}>
                    {s}
                  </button>
                );
              })}
            </div>
          </div>

          {error && <p className="mt-3 text-[13px] text-red-600" role="alert">{error}</p>}

          <div className="mt-5 flex gap-3">
            <Button onClick={add} disabled={soldOut} className="flex-1">{soldOut ? "Sold out" : "Add to Bag"}</Button>
            <div className="md:hidden"><BagButton /></div>
          </div>
          {added && (
            <div className="mt-3 flex items-center gap-2 rounded-xl bg-gs-blush px-4 py-3 text-[13px] text-gs-burgundy" role="status">
              <Check className="h-4 w-4" /> Added to your bag.
              <Link href="/cart" className="ml-auto font-semibold underline">View bag</Link>
            </div>
          )}

          <div className="mt-6 space-y-3 rounded-xl border border-gs-border p-4 text-[13px] text-gs-muted">
            <div className="flex gap-3">
              <Truck className="h-5 w-5 shrink-0 text-gs-burgundy" strokeWidth={1.6} />
              <div className="flex-1">
                <label className="flex flex-wrap items-center gap-x-2">
                  Delivery to
                  <select value={city} onChange={(e) => setCity(e.target.value)} aria-label="Delivery city" className="min-h-9 rounded-md border border-gs-border bg-white px-1.5 font-semibold text-gs-ink outline-none">
                    {[...CITIES, OTHER_CITY].map((c) => <option key={c}>{c}</option>)}
                  </select>
                </label>
                <p className="mt-1">
                  {dq.available ? <><b className="text-gs-ink">{dq.fee === 0 ? "Free delivery" : money(dq.fee)}</b> · {dq.days} · charge set by {seller.name}</> : <span className="text-red-700">{seller.name} does not deliver to this city.</span>}
                </p>
              </div>
            </div>
            <p className="flex gap-3"><RotateCcw className="h-5 w-5 shrink-0 text-gs-burgundy" strokeWidth={1.6} /> Returns within 7 days if unworn with tags.</p>
            <p className="flex gap-3"><Mail className="h-5 w-5 shrink-0 text-gs-burgundy" strokeWidth={1.6} /> Sold by {seller.name}. Your order goes to the shop by email.</p>
          </div>

          <div className="mt-6">
            <h2 className="text-[15px] font-semibold">Details</h2>
            <p className="mt-1 text-[14px] leading-relaxed text-gs-muted">{p.description}</p>
            <dl className="mt-3 grid grid-cols-2 gap-y-1 text-[13px]">
              <dt className="text-gs-muted">Fabric</dt><dd>{p.fabric}</dd>
              <dt className="text-gs-muted">Category</dt><dd>{categoryBySlug(p.category)?.name}</dd>
              <dt className="text-gs-muted">Shop</dt><dd><Link className="text-gs-burgundy underline" href={`/brand/${seller.slug}`}>{seller.name}</Link></dd>
            </dl>
          </div>
        </div>
      </div>

      {more.length > 0 && (
        <section className="mt-10">
          <h2 className="mb-3 px-4 text-[20px] font-semibold text-gs-burgundy">You may also like</h2>
          <div className="no-scrollbar flex gap-3 overflow-x-auto px-4">{more.map((x) => <ProductCard key={x.id} p={x} rail />)}</div>
        </section>
      )}

      {guide && (
        <div className="fixed inset-0 z-50 grid place-items-end bg-black/40 md:place-items-center" role="dialog" aria-modal="true" aria-label="Size guide" onClick={() => setGuide(false)}>
          <div className="pb-safe w-full rounded-t-2xl bg-white p-5 md:max-w-md md:rounded-2xl" onClick={(e) => e.stopPropagation()}>
            <div className="flex items-center justify-between">
              <p className="text-[17px] font-semibold">Size guide (inches)</p>
              <button type="button" onClick={() => setGuide(false)} aria-label="Close" className="grid h-11 w-11 place-items-center"><X className="h-5 w-5" /></button>
            </div>
            <table className="mt-3 w-full text-center text-[14px]">
              <thead className="text-gs-muted"><tr><th className="py-2">Size</th><th>Bust</th><th>Waist</th><th>Length</th></tr></thead>
              <tbody>{SIZE_GUIDE.map((r) => <tr key={r[0]} className="border-t border-gs-border">{r.map((c, i) => <td key={i} className="py-2">{c}</td>)}</tr>)}</tbody>
            </table>
          </div>
        </div>
      )}
    </Page>
  );
}
