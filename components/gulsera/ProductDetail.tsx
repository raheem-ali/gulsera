"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, useEffect } from "react";
import { Banknote, ChevronRight, ShieldCheck, Minus, Plus, RotateCcw, Ruler, Star, Truck, X } from "lucide-react";
import { categoryBySlug, money, products, sellerBySlug, subName, type Product } from "@/lib/gulsera/data";
import { useShop } from "@/lib/gulsera/shop";
import { Page } from "./Shell";
import { Button, Field, ProductCard, SaveButton } from "./ui";
import { api, DASHBOARD_URL } from "@/lib/gulsera/api";

const SIZE_GUIDE = [
  ["XS", "32", "26", "38"],
  ["S", "34", "28", "39"],
  ["M", "36", "30", "40"],
  ["L", "38", "32", "41"],
  ["XL", "40", "34", "42"],
];

/** Sample "sold" count until the server sends real numbers. */

/** Five stars with part of the last one filled. */
function StarRow({ value, size = 16 }: { value: number; size?: number }) {
  return (
    <span className="relative inline-flex" aria-label={`${value.toFixed(1)} out of 5`}>
      {[0, 1].map((k) => (
        <span key={k} className={k ? "absolute inset-y-0 left-0 flex overflow-hidden text-gs-ink" : "flex text-gs-border"} style={k ? { width: `${(value / 5) * 100}%` } : undefined}>
          {[1, 2, 3, 4, 5].map((i) => <Star key={i} className="shrink-0" style={{ width: size, height: size }} fill="currentColor" strokeWidth={0} />)}
        </span>
      ))}
    </span>
  );
}

/** Phones: swipe the photos. Larger screens: small photos on the left, and the main one enlarges under the mouse. */
function Gallery({ p, img, setImg }: { p: Product; img: number; setImg: (i: number) => void }) {
  const [zoom, setZoom] = useState<string | null>(null);
  return (
    <>
      <div className="relative md:hidden">
        <div className="no-scrollbar flex snap-x snap-mandatory overflow-x-auto bg-gs-ivory" onScroll={(e) => setImg(Math.round(e.currentTarget.scrollLeft / e.currentTarget.clientWidth))}>
          {p.images.map((src, i) => <img key={src} src={src} alt={i ? "" : p.name} className="aspect-[4/5] max-h-[65vh] w-full shrink-0 snap-center object-cover object-top" />)}
        </div>
        {p.images.length > 1 && <span className="absolute bottom-3 left-1/2 -translate-x-1/2 rounded-full bg-black/60 px-2.5 py-1 text-[12px] font-medium text-white">{img + 1} / {p.images.length}</span>}
        <SaveButton id={p.id} className="absolute right-3 top-3 rounded-full bg-white/90" />
      </div>
      <div className="hidden gap-3 md:flex">
        {p.images.length > 1 && (
          <div className="flex flex-col gap-2">
            {p.images.map((src, i) => (
              <button key={src} type="button" onClick={() => setImg(i)} onMouseEnter={() => setImg(i)} aria-label={`Photo ${i + 1}`} aria-pressed={i === img} className={`h-[75px] w-[60px] overflow-hidden rounded-md border-2 ${i === img ? "border-gs-pink" : "border-gs-border"}`}>
                <img src={src} alt="" className="h-full w-full object-cover object-top" />
              </button>
            ))}
          </div>
        )}
        <div
          className="relative mx-auto w-full max-w-[calc((100vh-230px)*0.8)] flex-1 cursor-zoom-in self-start overflow-hidden rounded-xl bg-gs-ivory"
          onMouseMove={(e) => {
            const r = e.currentTarget.getBoundingClientRect();
            setZoom(`${((e.clientX - r.left) / r.width) * 100}% ${((e.clientY - r.top) / r.height) * 100}%`);
          }}
          onMouseLeave={() => setZoom(null)}
        >
          <img src={p.images[img]} alt={p.name} className="aspect-[4/5] w-full object-cover object-top transition-transform duration-200" style={zoom ? { transform: "scale(2)", transformOrigin: zoom } : undefined} />
          <SaveButton id={p.id} className="absolute right-3 top-3 rounded-full bg-white/90" />
        </div>
      </div>
    </>
  );
}

/** Published reviews from the server. Buyers write them in their dashboard after delivery. */
function Reviews({ p }: { p: Product }) {
  const [list, setList] = useState<any[]>([]);
  useEffect(() => { api(`/products/${p.slug}`).then((r) => setList(r.reviews)).catch(() => {}); }, [p.slug]);
  return (
    <section id="reviews" className="mx-4 mt-10 scroll-mt-32 border-t border-gs-border pt-7">
      <h2 className="text-[20px] font-semibold text-gs-ink md:text-[24px]">Ratings and reviews</h2>
      {list.length ? (
        <ul className="mt-3 divide-y divide-gs-border">{list.map((r) => <li key={r.id} className="py-4"><StarRow value={r.rating} size={15} /><p className="mt-1.5 break-words text-[15px]">{r.body ?? r.comment ?? r.text}</p><p className="mt-1 text-[12px] text-gs-muted">{r.user?.name}</p>{r.reply && <p className="mt-2 rounded-lg bg-gs-ivory p-3 text-[13px]">{r.reply}</p>}</li>)}</ul>
      ) : <p className="mt-3 text-[15px] text-gs-muted">No reviews yet.</p>}
      <a href={`${DASHBOARD_URL}/buyer/reviews`} className="mt-3 inline-block text-[14px] font-semibold text-gs-pink underline">Review a delivered order</a>
    </section>
  );
}

export default function ProductDetail({ p }: { p: Product }) {
  const router = useRouter();
  const { addToBag, deliveryOf } = useShop();
  const seller = sellerBySlug(p.seller)!;
  const cat = categoryBySlug(p.category);
  const [img, setImg] = useState(0);
  const [size, setSize] = useState(p.sizes.length === 1 ? p.sizes[0] : "");
  const [color, setColor] = useState(p.colors.length === 1 ? p.colors[0].name : "");
  const [qty, setQty] = useState(1);
  const [error, setError] = useState("");
  const [guide, setGuide] = useState(false);
  const soldOut = p.stock === 0;
  const maxQty = Math.min(10, p.stock);
  const days = deliveryOf(p.seller)?.days ?? "3–5 days";

  const similar = products.filter((x) => x.id !== p.id && x.category === p.category).sort((a, b) => Number(b.sub === p.sub) - Number(a.sub === p.sub)).slice(0, 12);
  const fromShop = products.filter((x) => x.id !== p.id && x.seller === p.seller && !similar.includes(x)).slice(0, 12);
  const extras = products.filter((x) => x.id !== p.id && x.seller === p.seller && x.stock > 0).slice(0, 3);
  const off = p.compareAt ? Math.round((1 - p.price / p.compareAt) * 100) : 0;

  const add = (buyNow = false) => {
    const needColor = p.colors.length > 0 && !color;
    if (!size || needColor) {
      setError(!size && needColor ? "Choose a size and colour." : !size ? "Choose a size." : "Choose a colour.");
      document.getElementById("options")?.scrollIntoView({ block: "center", behavior: "smooth" });
      return;
    }
    addToBag({ productId: p.id, size, color, qty });
    setError("");
    if (buyNow) router.push("/cart");
  };

  const crumb = <ChevronRight className="h-3.5 w-3.5" aria-hidden />;
  const specs: [string, string][] = [
    ["Fabric", p.fabric],
    ["Category", `${cat?.name ?? ""} · ${subName(p.sub) ?? ""}`],
    ["Stitched / Unstitched", p.stitched],
    ["Pieces", String(p.pieces)],
    ["Season", p.season],
    ["Colour", p.colors.map((c) => c.name).join(", ")],
    ["Sizes", p.sizes.join(", ")],
    ["Shipped from", seller.city],
  ];

  return (
    <Page>
      <nav aria-label="Breadcrumb" className="flex flex-wrap items-center gap-1.5 px-4 py-4 text-[13px] text-gs-muted">
        <Link href="/" className="hover:text-gs-ink">Home</Link>{crumb}
        <Link href={`/explore?category=${p.category}`} className="hover:text-gs-ink">{cat?.name}</Link>{crumb}
        <Link href={`/explore?category=${p.category}&sub=${p.sub}`} className="hover:text-gs-ink">{subName(p.sub)}</Link>{crumb}
        <span className="truncate text-gs-ink">{p.name}</span>
      </nav>

      <div className="grid gap-x-8 gap-y-6 md:grid-cols-2 md:px-4 lg:grid-cols-[1.05fr_1.1fr_290px]">
        {/* photos */}
        <div className="min-w-0">
          <Gallery p={p} img={img} setImg={setImg} />
          <ul className="mx-4 mt-4 grid grid-cols-2 gap-3 rounded-xl bg-gs-ivory p-4 text-[13px] text-gs-ink md:mx-0 lg:grid-cols-4">
            <li className="flex items-center gap-2"><Truck className="h-5 w-5 shrink-0" strokeWidth={1.6} />Delivery in {days}</li>
            <li className="flex items-center gap-2"><Banknote className="h-5 w-5 shrink-0" strokeWidth={1.6} />Cash on delivery</li>
            <li className="flex items-center gap-2"><RotateCcw className="h-5 w-5 shrink-0" strokeWidth={1.6} />7-day easy returns</li>
            <li className="flex items-center gap-2"><ShieldCheck className="h-5 w-5 shrink-0" strokeWidth={1.6} />Verified stores</li>
          </ul>
          {extras.length > 0 && (
            <div className="mt-5 hidden rounded-xl bg-gs-ivory p-4 md:block">
              <p className="text-[15px] font-semibold">More from {seller.name}</p>
              <div className="mt-3 grid grid-cols-3 gap-3">
                {extras.map((x) => (
                  <Link key={x.id} href={`/product/${x.slug}`} className="overflow-hidden rounded-lg bg-white hover:shadow-md">
                    <img src={x.images[0]} alt="" loading="lazy" className="aspect-square w-full object-cover object-top" />
                    <span className="block truncate px-2 pt-2 text-[13px]">{x.name}</span><b className="block px-2 pb-2 text-[14px] text-gs-pink">{money(x.price)}</b>
                  </Link>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* details */}
        <div className="px-4 md:px-0">
          <Link href={`/brand/${seller.slug}`} className="inline-flex items-center gap-1 text-[13px] font-semibold tracking-[.12em] text-gs-muted hover:underline">{seller.logoText} <ChevronRight className="h-4 w-4" /></Link>
          <h1 className="mt-1.5 text-[22px] font-semibold leading-tight text-gs-ink md:text-[27px]">{p.name}</h1>
          <p className="mt-4 flex flex-wrap items-baseline gap-2">
            <span className="text-[26px] font-bold text-gs-pink">{money(p.price)}</span>
            {p.compareAt && <span className="text-[15px] text-gs-muted line-through">{money(p.compareAt)}</span>}
            {off > 0 && <span className="rounded-md bg-gs-blush px-2 py-0.5 text-[15px] font-semibold text-gs-pink">{off}% OFF</span>}
          </p>
          {p.compareAt && p.compareAt > p.price && <p className="mt-1 text-[14px] font-medium text-gs-pink">You save {money(p.compareAt - p.price)}</p>}
          <div className="mt-3 flex flex-wrap gap-2 text-[13px]">
            
            {soldOut ? <span className="rounded-md bg-red-600/90 px-2.5 py-1.5 font-medium text-white">Sold out</span> : p.stock <= 5 ? <span className="rounded-md bg-gs-blush px-2.5 py-1.5 font-medium text-gs-pink">Only {p.stock} left</span> : <span className="rounded-md bg-gs-ivory px-2.5 py-1.5 font-medium text-gs-green">In stock</span>}
            {p.newArrival && <span className="rounded-md bg-gs-blush px-2.5 py-1.5 font-medium text-gs-pink">New arrival</span>}
          </div>

          <div id="options" className="mt-6 space-y-5 border-t border-gs-border pt-5">
            {p.colors.length > 0 && <div>
              <p className="mb-2 text-[14px] font-semibold">Colour{color && <span className="font-normal text-gs-muted"> {color}</span>}</p>
              <div className="flex flex-wrap gap-2">
                {p.colors.map((c) => (
                  <button key={c.name} type="button" onClick={() => { setColor(c.name); setError(""); }} aria-label={c.name} aria-pressed={color === c.name} className={`grid h-11 w-11 place-items-center rounded-full border-2 ${color === c.name ? "border-gs-burgundy" : "border-transparent"}`}>
                    <span className="h-8 w-8 rounded-full border border-black/15" style={{ background: c.hex }} />
                  </button>
                ))}
              </div>
            </div>}
            <div>
              <div className="mb-2 flex items-center justify-between">
                <p className="text-[14px] font-semibold">Size{size && <span className="font-normal text-gs-muted"> {size}</span>}</p>
                <button type="button" onClick={() => setGuide(true)} className="flex min-h-9 items-center gap-1 text-[13px] font-medium text-gs-pink underline"><Ruler className="h-4 w-4" /> Size guide</button>
              </div>
              <div className="flex flex-wrap gap-2">
                {["XS", "S", "M", "L", "XL"].map((s) => {
                  const has = p.sizes.includes(s);
                  return <button key={s} type="button" disabled={!has || soldOut} onClick={() => { setSize(s); setError(""); }} aria-pressed={size === s} className={`h-11 min-w-[52px] rounded-lg border px-3 text-[14px] font-medium disabled:text-gs-muted disabled:line-through ${size === s ? "border-gs-ink bg-gs-ink text-white" : "border-gs-border hover:border-gs-ink"}`}>{s}</button>;
                })}
              </div>
            </div>
          </div>

          {error && <p className="mt-4 rounded-lg bg-red-50 px-3 py-2 text-[14px] text-red-700" role="alert">{error}</p>}

          {/* buy row: fixed above the tab bar on phones */}
          <div className="fixed inset-x-0 bottom-[calc(64px+env(safe-area-inset-bottom))] z-30 flex items-center gap-2 border-t border-gs-border bg-white p-3 md:static md:mt-6 md:border-0 md:p-0">
            <b className="mr-1 whitespace-nowrap text-[16px] text-gs-pink md:hidden">{money(p.price)}</b>
            <div className="hidden items-center rounded-xl border border-gs-border md:flex">
              <button type="button" aria-label="Less" onClick={() => setQty(qty - 1)} disabled={qty <= 1} className="grid h-12 w-10 place-items-center disabled:opacity-30"><Minus className="h-4 w-4" /></button>
              <span className="w-6 text-center text-[15px] font-semibold" aria-label="Quantity">{qty}</span>
              <button type="button" aria-label="More" onClick={() => setQty(qty + 1)} disabled={qty >= maxQty} className="grid h-12 w-10 place-items-center disabled:opacity-30"><Plus className="h-4 w-4" /></button>
            </div>
            <Button onClick={() => add()} disabled={soldOut} className={`flex-1 whitespace-nowrap !px-2 ${soldOut ? "!bg-red-600" : ""}`}>{soldOut ? "Sold out" : "Add to Bag"}</Button>
            {!soldOut && <Button onClick={() => add(true)} variant="outline" className="flex-1 whitespace-nowrap !px-2">Buy now</Button>}
          </div>

          <section className="mt-8 border-t border-gs-border pt-5">
            <h2 className="text-[18px] font-semibold">Overview</h2>
            <p className="mt-2 text-[15px] leading-relaxed text-gs-ink">{p.description}</p>
            <dl className="mt-4 overflow-hidden rounded-xl border border-gs-border text-[14px]">
              {specs.map(([k, v], i) => <div key={k} className={`grid grid-cols-[130px_1fr] gap-3 px-4 py-2.5 ${i % 2 ? "" : "bg-gs-ivory"}`}><dt className="text-gs-muted">{k}</dt><dd>{v}</dd></div>)}
            </dl>
          </section>
        </div>

        {/* shop and buying info. Delivery city and charge are chosen at checkout, not here. */}
        <aside className="space-y-3 px-4 md:col-span-2 md:px-0 lg:col-span-1">
          <Link href={`/brand/${seller.slug}`} className="flex items-center gap-3 rounded-xl border border-gs-border p-4 hover:border-gs-pink">
            <span className="grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-gs-burgundy text-[20px] font-bold text-white">{seller.name[0]}</span>
            <span className="min-w-0 flex-1 text-[14px]">Sold by <b>{seller.name}</b><span className="mt-0.5 block text-[12px] text-gs-muted">{seller.city}</span></span>
            <ChevronRight className="h-5 w-5 shrink-0" />
          </Link>
          <ul className="space-y-3 rounded-xl bg-gs-ivory p-4 text-[14px]">
            <li className="flex items-center gap-3"><Banknote className="h-5 w-5 shrink-0 text-gs-ink" strokeWidth={1.7} /> Cash on delivery available</li>
            <li className="flex items-center gap-3"><RotateCcw className="h-5 w-5 shrink-0 text-gs-ink" strokeWidth={1.7} /> Easy 7-day returns</li>
            <li className="flex items-center gap-3"><Truck className="h-5 w-5 shrink-0 text-gs-ink" strokeWidth={1.7} /> Delivery in {days}</li>
          </ul>
        </aside>
      </div>

      <Reviews p={p} />

      {[["Similar products", similar] as const, [`More from ${seller.name}`, fromShop] as const].map(([t, l]) => l.length > 0 && (
        <section key={t} className="mt-10">
          <h2 className="mb-3.5 px-4 text-[20px] font-semibold text-gs-ink md:text-[24px]">{t}</h2>
          <div className="no-scrollbar flex items-stretch gap-3 overflow-x-auto px-4 pb-1">{l.map((x) => <ProductCard key={x.id} p={x} rail />)}</div>
        </section>
      ))}
      <div className="h-20 md:hidden" />

      {guide && (
        <div className="fixed inset-0 z-50 grid place-items-end bg-black/50 md:place-items-center" role="dialog" aria-modal="true" aria-label="Size guide" onClick={() => setGuide(false)}>
          <div className="pb-safe w-full rounded-t-2xl bg-white p-5 md:max-w-md md:rounded-2xl" onClick={(e) => e.stopPropagation()}>
            <div className="flex items-center justify-between"><p className="text-[17px] font-semibold">Size guide (inches)</p><button type="button" autoFocus onClick={() => setGuide(false)} aria-label="Close" className="grid h-11 w-11 place-items-center"><X className="h-5 w-5" /></button></div>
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
