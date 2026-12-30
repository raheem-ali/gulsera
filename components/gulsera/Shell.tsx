"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { ChevronDown, ChevronRight, Globe, Headphones, Heart, Home, LayoutGrid, LogOut, MapPin, Package, Search, ShieldCheck, ShoppingBag, Store, Truck, User, Wallet } from "lucide-react";
import { api } from "@/lib/gulsera/api";
import { productById, useShop } from "@/lib/gulsera/shop";
import { CITIES } from "@/lib/gulsera/delivery";
import { categories, inCategory, menuItems, money, occasions, products, sellers } from "@/lib/gulsera/data";

export const NAV = [
  { href: "/", label: "Home", Icon: Home },
  { href: "/category", label: "Categories", Icon: LayoutGrid },
  { href: "/brand", label: "Stores", Icon: Store },
  { href: "/wishlist", label: "Saved", Icon: Heart },
  { href: "/account", label: "Account", Icon: User },
];

const isActive = (path: string, href: string) => (href === "/" ? path === "/" : path.startsWith(href));

export function Wordmark({ className = "h-9" }: { className?: string }) {
  // Stand-in wordmark. Replace /public/gulsera/gulsera-wordmark.png with the official file.
  return <img src="/gulsera/gulsera-wordmark.png" alt="Gulsera" className={`${className} w-auto`} />;
}

function Badge({ n }: { n: number }) {
  if (n <= 0) return null;
  return <span key={n} className="gs-pop absolute right-0 top-0 grid h-[18px] min-w-[18px] place-items-center rounded-full bg-gs-pink px-1 text-[10px] font-bold text-white">{n}</span>;
}

function IconLink({ href, label, children, count = 0 }: { href: string; label: string; children: React.ReactNode; count?: number }) {
  return (
    <Link href={href} aria-label={label} className="relative flex min-w-[56px] flex-col items-center gap-0.5 px-1 py-1 text-gs-ink hover:text-gs-pink">
      <span className="relative">{children}<Badge n={count} /></span>
      <span className="hidden max-w-[72px] truncate text-[11px] font-medium md:block">{label}</span>
    </Link>
  );
}

export function BagButton() {
  const { bagCount } = useShop();
  return <IconLink href="/cart" label="Bag" count={bagCount}><ShoppingBag className="h-[22px] w-[22px]" strokeWidth={1.6} /></IconLink>;
}

const DROP = "invisible absolute right-0 top-full z-50 pt-2 opacity-0 transition group-hover:visible group-hover:opacity-100 group-focus-within:visible group-focus-within:opacity-100";

function AccountMenu() {
  const { user, signOut, saved } = useShop();
  const row = "flex items-center gap-3 px-4 py-2 text-[13.5px] hover:bg-gs-blush";
  return (
    <div className="group relative hidden md:block">
      <IconLink href="/account" label={user ? user.name.split(" ")[0] : "Account"}><User className="h-[22px] w-[22px]" strokeWidth={1.6} /></IconLink>
      <div className={DROP}>
        <div className="w-64 overflow-hidden rounded-2xl border border-gs-border bg-white shadow-xl">
          {user ? (
            <div className="border-b border-gs-border px-4 py-3"><p className="text-[14px] font-semibold">{user.name}</p><p className="truncate text-[12px] text-gs-muted">{user.email}</p></div>
          ) : (
            <div className="border-b border-gs-border p-4">
              <p className="text-[14px] font-semibold">Welcome to Gulsera</p>
              <p className="text-[12px] text-gs-muted">Sign in to track orders and save favourites.</p>
              <div className="mt-3 grid grid-cols-2 gap-2">
                <Link href="/account" className="rounded-full bg-gs-pink py-2 text-center text-[13px] font-semibold text-white">Login</Link>
                <Link href="/account" className="rounded-full border border-gs-ink py-2 text-center text-[13px] font-semibold text-gs-ink">Sign up</Link>
              </div>
            </div>
          )}
          <Link href="/account#orders" className={row}><Package className="h-4 w-4 text-gs-ink" />My orders</Link>
          <Link href="/wishlist" className={row}><Heart className="h-4 w-4 text-gs-ink" />Saved items<span className="ml-auto text-[12px] text-gs-muted">{saved.length}</span></Link>
          <Link href="/account#support" className={row}><Headphones className="h-4 w-4 text-gs-ink" />Help &amp; support</Link>
          <Link href="/become-a-seller" className={row}><Store className="h-4 w-4 text-gs-ink" />Sell on Gulsera</Link>
          {user && <button onClick={signOut} className={`${row} w-full border-t border-gs-border text-left`}><LogOut className="h-4 w-4 text-gs-ink" />Sign out</button>}
        </div>
      </div>
    </div>
  );
}

function MiniCart() {
  const { bag, bagCount } = useShop();
  const lines = bag.map((l) => ({ l, p: productById(l.productId) })).filter((x) => x.p);
  const total = lines.reduce((n, x) => n + x.p!.price * x.l.qty, 0);
  return (
    <div className="group relative">
      <BagButton />
      <div className={`${DROP} hidden md:block`}>
        <div className="w-80 overflow-hidden rounded-2xl border border-gs-border bg-white shadow-xl">
          <p className="border-b border-gs-border px-4 py-3 text-[14px] font-semibold">Your bag ({bagCount})</p>
          {lines.length === 0 ? (
            <div className="px-4 py-8 text-center"><ShoppingBag className="mx-auto h-8 w-8 text-gs-muted" strokeWidth={1.4} /><p className="mt-2 text-[13px] text-gs-muted">Your bag is empty.</p><Link href="/explore" className="mt-3 inline-block rounded-full bg-gs-pink px-5 py-2 text-[13px] font-semibold text-white">Start shopping</Link></div>
          ) : (
            <>
              <ul className="max-h-64 divide-y divide-gs-border overflow-y-auto">
                {lines.slice(0, 4).map(({ l, p }, k) => (
                  <li key={k} className="flex gap-3 px-4 py-3"><img src={p!.images[0]} alt="" className="h-14 w-11 rounded-md object-cover object-top" /><div className="min-w-0 flex-1"><p className="truncate text-[13px]">{p!.name}</p><p className="text-[11.5px] text-gs-muted">{l.size} · {l.color} · Qty {l.qty}</p><p className="text-[13px] font-bold text-gs-pink">{money(p!.price * l.qty)}</p></div></li>
                ))}
              </ul>
              {lines.length > 4 && <p className="px-4 pb-2 text-[12px] text-gs-muted">+ {lines.length - 4} more items</p>}
              <div className="border-t border-gs-border p-4"><p className="flex justify-between text-[14px] font-semibold"><span>Subtotal</span><span>{money(total)}</span></p><div className="mt-3 grid grid-cols-2 gap-2"><Link href="/cart" className="rounded-full border border-gs-ink py-2 text-center text-[13px] font-semibold text-gs-ink">View bag</Link><Link href="/checkout" className="rounded-full bg-gs-pink py-2 text-center text-[13px] font-semibold text-white">Checkout</Link></div></div>
            </>
          )}
        </div>
      </div>
    </div>
  );
}

const TRENDING = ["Lawn kurti", "Co-ord set", "Black abaya", "Festive dress", "Winter kurta", "Chikankari"];

export function SearchBox({ initial = "", autoFocus = false }: { initial?: string; autoFocus?: boolean }) {
  const router = useRouter();
  const [q, setQ] = useState(initial);
  const [cat, setCat] = useState("");
  const [open, setOpen] = useState(false);
  const term = q.trim().toLowerCase();
  const hits = term ? products.filter((p) => (!cat || inCategory(p, cat)) && `${p.name} ${p.category} ${p.fabric}`.toLowerCase().includes(term)) : [];
  const storeHits = term ? sellers.filter((s) => s.name.toLowerCase().includes(term)) : [];
  const run = (t: string) => {
    setOpen(false);
    const sp = new URLSearchParams();
    if (t.trim()) sp.set("q", t.trim());
    if (cat) sp.set("category", cat);
    router.push(`/explore${sp.toString() ? `?${sp}` : ""}`);
  };
  return (
    <div className="relative w-full" onBlur={(e) => { if (!e.currentTarget.contains(e.relatedTarget as Node)) setOpen(false); }}>
      <form role="search" onSubmit={(e) => { e.preventDefault(); run(q); }} className="flex h-11 items-center overflow-hidden rounded-full border border-gs-border bg-gs-ivory transition focus-within:border-gs-ink focus-within:bg-white">
        <select value={cat} onChange={(e) => setCat(e.target.value)} aria-label="Category" className="hidden h-full w-36 cursor-pointer border-r border-gs-border bg-transparent pl-4 pr-2 text-[13px] text-gs-ink outline-none lg:block">
          <option value="">All categories</option>
          {categories.map((c) => <option key={c.slug} value={c.slug}>{c.name}</option>)}
        </select>
        <Search className="ml-4 h-5 w-5 shrink-0 text-gs-muted lg:hidden" strokeWidth={1.8} />
        <input value={q} autoFocus={autoFocus} onFocus={() => setOpen(true)} onChange={(e) => { setQ(e.target.value); setOpen(true); }} placeholder="Search for kurtis, co-ords, abayas, stores…" aria-label="Search products" className="h-full min-w-0 flex-1 bg-transparent px-3 text-[14px] outline-none placeholder:text-gs-muted" />
        <button type="submit" aria-label="Search" className="m-1 grid h-9 w-11 place-items-center rounded-full bg-gs-pink text-white hover:bg-gs-pinkHover"><Search className="h-[18px] w-[18px]" strokeWidth={2} /></button>
      </form>
      {open && (
        <div className="absolute inset-x-0 top-full z-50 mt-2 max-h-[70vh] overflow-y-auto rounded-2xl border border-gs-border bg-white p-4 shadow-xl">
          {term ? (
            <>
              {storeHits.length > 0 && <div className="mb-3"><p className="mb-1.5 text-[12px] font-semibold text-gs-muted">Stores</p><div className="flex flex-wrap gap-2">{storeHits.map((s) => <Link key={s.slug} href={`/brand/${s.slug}`} onClick={() => setOpen(false)} className="rounded-full bg-gs-blush px-3 py-1.5 text-[13px] text-gs-pink">{s.name} · {s.city}</Link>)}</div></div>}
              <p className="mb-1.5 text-[12px] font-semibold text-gs-muted">Products ({hits.length})</p>
              {hits.length === 0 && <p className="py-4 text-center text-[13px] text-gs-muted">No matches. Try another word.</p>}
              <ul className="grid gap-1 md:grid-cols-2">
                {hits.slice(0, 6).map((p) => (
                  <li key={p.id}><Link href={`/product/${p.slug}`} onClick={() => setOpen(false)} className="flex items-center gap-3 rounded-lg p-2 hover:bg-gs-blush"><img src={p.images[0]} alt="" className="h-14 w-11 rounded-md object-cover object-top" /><span className="min-w-0"><span className="block truncate text-[13.5px]">{p.name}</span><span className="text-[13px] font-bold text-gs-pink">{money(p.price)}</span></span></Link></li>
                ))}
              </ul>
              {hits.length > 0 && <button type="button" onClick={() => run(q)} className="mt-3 w-full rounded-full border border-gs-ink py-2 text-[13px] font-semibold text-gs-ink hover:bg-gs-ivory">See all {hits.length} results</button>}
            </>
          ) : (
            <div className="grid gap-5 md:grid-cols-3">
              <div><p className="mb-2 text-[12px] font-semibold text-gs-muted">Trending searches</p><div className="flex flex-wrap gap-2">{TRENDING.map((t) => <button key={t} type="button" onClick={() => { setQ(t); run(t); }} className="rounded-full border border-gs-border px-3 py-1.5 text-[13px] hover:border-gs-pink hover:text-gs-pink">{t}</button>)}</div></div>
              <div><p className="mb-2 text-[12px] font-semibold text-gs-muted">Popular categories</p><div className="grid grid-cols-3 gap-2">{categories.map((c) => <Link key={c.slug} href={`/explore?category=${c.slug}`} onClick={() => setOpen(false)} className="text-center text-[12px]"><img src={c.image} alt="" className="aspect-square w-full rounded-full object-cover object-top" /><span className="mt-1 block">{c.name}</span></Link>)}</div></div>
              <div><p className="mb-2 text-[12px] font-semibold text-gs-muted">Popular stores</p><ul className="space-y-1.5">{sellers.map((s) => <li key={s.slug}><Link href={`/brand/${s.slug}`} onClick={() => setOpen(false)} className="flex items-center gap-2 text-[13px] hover:text-gs-pink"><span className="grid h-7 w-7 place-items-center rounded-full bg-gs-blush text-gs-ink">{s.name[0]}</span>{s.name}<span className="ml-auto text-[11.5px] text-gs-muted">{s.city}</span></Link></li>)}</ul></div>
            </div>
          )}
        </div>
      )}
    </div>
  );
}

const MESSAGES = ["Shop from independent boutiques in a single cart", "Cash on delivery available across Pakistan", "New festive arrivals every week", "Free delivery on selected stores"];

function TopBar() {
  const [i, setI] = useState(0);
  const { city, setCity } = useShop();
  useEffect(() => { const t = setInterval(() => setI((n) => (n + 1) % MESSAGES.length), 4000); return () => clearInterval(t); }, []);
  return (
    <div className="bg-gs-burgundy text-[12px] text-white">
      <div className="mx-auto flex max-w-[1440px] items-center justify-center px-4 py-1.5 lg:justify-between">
        <label className="hidden items-center gap-1.5 lg:flex"><MapPin className="h-3.5 w-3.5" />Deliver to
          <select value={city} onChange={(e) => setCity(e.target.value)} className="cursor-pointer bg-transparent font-semibold outline-none">{CITIES.map((c) => <option key={c} className="text-gs-ink">{c}</option>)}</select>
        </label>
        <span aria-live="polite" className="flex items-center gap-2 font-medium"><Truck className="h-3.5 w-3.5" />{MESSAGES[i]}</span>
        <span className="hidden items-center gap-5 lg:flex"><Link href="/account#orders" className="hover:underline">Track order</Link><Link href="/account#support" className="hover:underline">Help</Link><Link href="/become-a-seller" className="hover:underline">Sell on Gulsera</Link><span className="flex items-center gap-1 opacity-90"><Globe className="h-3.5 w-3.5" />EN | اردو</span></span>
      </div>
    </div>
  );
}

const TAG: Record<string, string> = { "luxury-pret": "Hot", unstitched: "New" };
/** Sheet menu items the API has (Sale always shows). */
const navShown = menuItems;

export function Header({ search = true }: { search?: boolean }) {
  const path = usePathname();
  const { user, saved } = useShop();
  const link = "relative flex shrink-0 items-center gap-1.5 whitespace-nowrap py-3 text-[13.5px] font-medium text-gs-ink transition hover:text-gs-pink";
  return (
    <>
      <TopBar />
      <header className="sticky top-0 z-40 border-b border-gs-border bg-white">
        <div className="mx-auto flex max-w-[1440px] items-center gap-4 px-4 py-2.5 md:gap-8">
          <Link href="/" aria-label="Gulsera home" className="shrink-0"><Wordmark className="h-8 md:h-11" /></Link>
          {search && <div className="hidden min-w-0 flex-1 md:block"><SearchBox /></div>}
          <div className="ml-auto flex shrink-0 items-center">
            <AccountMenu />
            <div className="md:hidden"><IconLink href="/account" label={user ? user.name : "Account"}><User className="h-[22px] w-[22px]" strokeWidth={1.6} /></IconLink></div>
            <IconLink href="/wishlist" label="Saved" count={saved.length}><Heart className="h-[22px] w-[22px]" strokeWidth={1.6} /></IconLink>
            <MiniCart />
          </div>
        </div>
        {search && <div className="px-4 pb-2 md:hidden"><SearchBox /></div>}
        <div className="no-scrollbar flex gap-2 overflow-x-auto px-4 pb-2.5 md:hidden">
          {navShown().map((n) => <Link key={n.label} href={n.href} className={`shrink-0 rounded-full px-3.5 py-1.5 text-[12.5px] font-medium ${n.cat ? "border border-gs-border" : "bg-gs-pink text-white"}`}>{n.label}</Link>)}
        </div>
        <nav aria-label="Categories" className="hidden border-t border-gs-border md:block">
          <div className="mx-auto flex max-w-[1440px] items-center gap-4 px-4 xl:gap-6">
            <div className="group static">
              <button className="flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full bg-gs-blush px-4 py-1.5 text-[13.5px] font-semibold text-gs-pink"><LayoutGrid className="h-4 w-4" />Shop all<ChevronDown className="h-4 w-4 transition group-hover:rotate-180" /></button>
              <div className="invisible absolute inset-x-0 top-full -translate-y-1 border-b border-gs-border bg-white opacity-0 shadow-xl transition duration-200 group-hover:visible group-hover:translate-y-0 group-hover:opacity-100 group-focus-within:visible group-focus-within:translate-y-0 group-focus-within:opacity-100">
                <div className="mx-auto grid max-w-[1440px] grid-cols-[1fr_170px_170px_170px_240px] gap-7 px-4 py-6">
                  <div className="grid grid-cols-4 gap-x-5 gap-y-4">
                    {categories.map((c) => (
                      <div key={c.slug}>
                        <Link href={`/explore?category=${c.slug}`} className="text-[13.5px] font-semibold text-gs-ink hover:text-gs-pink">{c.name} <span className="font-normal text-gs-muted">({products.filter((p) => inCategory(p, c.slug)).length})</span></Link>
                        <ul className="mt-1 space-y-1 text-[13px] text-gs-muted">{c.subs.map((x) => <li key={x.slug}><Link href={`/explore?category=${c.slug}&sub=${x.slug}`} className="hover:text-gs-pink">{x.name}</Link></li>)}</ul>
                      </div>
                    ))}
                  </div>
                  <div><p className="mb-2 text-[13px] font-semibold text-gs-ink">By occasion</p><ul className="space-y-1.5 text-[13px] text-gs-muted">{occasions.map((o) => <li key={o.slug}><Link href={`/explore?occasion=${o.slug}`} className="hover:text-gs-pink">{o.name}</Link></li>)}</ul></div>
                  <div><p className="mb-2 text-[13px] font-semibold text-gs-ink">By season</p><ul className="space-y-1.5 text-[13px] text-gs-muted">{["Summer", "Winter", "All season"].map((x) => <li key={x}><Link href={`/explore?season=${encodeURIComponent(x)}`} className="hover:text-gs-pink">{x}</Link></li>)}<li><Link href="/explore?sort=new" className="font-semibold text-gs-pink">New arrivals</Link></li></ul></div>
                  <div><p className="mb-2 text-[13px] font-semibold text-gs-ink">By price</p><ul className="space-y-1.5 text-[13px] text-gs-muted">{[["Under PKR 5,000", "0-5000"], ["PKR 5,000 – 8,000", "5000-8000"], ["PKR 8,000 – 10,000", "8000-10000"], ["Above PKR 10,000", "10000-999999"]].map(([l, v]) => <li key={v}><Link href={`/explore?price=${v}`} className="hover:text-gs-pink">{l}</Link></li>)}</ul></div>
                  <Link href="/explore?sort=deals" className="relative block overflow-hidden rounded-xl bg-gs-blush">
                    <img src="/gulsera/camp-festive.jpg" alt="" className="absolute inset-0 h-full w-full object-cover object-top" />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/85 to-transparent" />
                    <div className="relative flex h-full min-h-[210px] flex-col justify-end p-4 text-white"><p className="font-promo text-[22px] leading-tight">Festive sale</p><p className="text-[12px] opacity-90">Up to 40% off embroidered pieces</p><span className="mt-2 inline-flex items-center gap-1 text-[12.5px] font-semibold">Shop deals <ChevronRight className="h-4 w-4" /></span></div>
                  </Link>
                </div>
              </div>
            </div>
            {navShown().filter((n) => n.cat).map((n, i) => (
              <Link key={n.label} href={n.href} className={`${link} ${i < 3 ? "" : i < 4 ? "hidden lg:flex" : i < 6 ? "hidden xl:flex" : "hidden 2xl:flex"}`}>{n.label}{TAG[n.cat!] && <span className="rounded bg-gs-pink px-1 py-px text-[9.5px] font-bold leading-tight text-white">{TAG[n.cat!]}</span>}</Link>
            ))}
            <div className="group relative">
              <Link href="/brand" className={`${link} ${path.startsWith("/brand") ? "text-gs-pink" : ""}`}>Stores<ChevronDown className="h-3.5 w-3.5" /></Link>
              <div className="invisible absolute left-0 top-full z-50 w-64 -translate-y-1 rounded-b-2xl border border-gs-border bg-white py-2 opacity-0 shadow-xl transition duration-200 group-hover:visible group-hover:translate-y-0 group-hover:opacity-100">
                {sellers.map((s) => <Link key={s.slug} href={`/brand/${s.slug}`} className="flex items-center gap-3 px-4 py-2 text-[13px] hover:bg-gs-blush"><span className="grid h-8 w-8 place-items-center rounded-full bg-gs-blush text-gs-ink">{s.name[0]}</span><span>{s.name}<span className="block text-[11.5px] text-gs-muted">{s.city}</span></span></Link>)}
                <Link href="/brand" className="mt-1 block border-t border-gs-border px-4 pt-2 text-[13px] font-semibold text-gs-pink">View all stores</Link>
              </div>
            </div>
            <Link href="/explore?sort=deals" className={`${link} !text-gs-pink font-semibold`}>Sale</Link>
            <span className="ml-auto hidden shrink-0 items-center gap-4 whitespace-nowrap text-[12.5px] text-gs-muted 2xl:flex"><span className="flex items-center gap-1.5"><ShieldCheck className="h-4 w-4 text-gs-ink" />Verified stores</span><span className="flex items-center gap-1.5"><Wallet className="h-4 w-4 text-gs-ink" />Cash on delivery</span><Link href="/become-a-seller" className="rounded-full border border-gs-ink px-4 py-1 text-[12.5px] font-semibold text-gs-ink hover:bg-gs-ivory">Sell on Gulsera</Link></span>
          </div>
        </nav>
      </header>
    </>
  );
}

export function BottomNav() {
  const path = usePathname();
  return (
    <nav aria-label="Main" className="pb-safe fixed inset-x-0 bottom-0 z-40 border-t border-gs-border bg-white md:hidden">
      <div className="mx-auto grid h-16 max-w-lg grid-cols-5">
        {NAV.map(({ href, label, Icon }) => {
          const on = isActive(path, href);
          return (
            <Link key={href} href={href} aria-current={on ? "page" : undefined} className={`flex flex-col items-center justify-center gap-0.5 text-[11px] font-medium ${on ? "text-gs-pink" : "text-gs-muted"}`}>
              <Icon className="h-6 w-6" strokeWidth={on ? 2.1 : 1.6} fill={on && label === "Home" ? "currentColor" : "none"} />
              {label}
            </Link>
          );
        })}
      </div>
    </nav>
  );
}

export function Footer() {
  const col = (t: string, items: [string, string][]) => (
    <div>
      <p className="mb-3 text-[14px] font-semibold text-gs-ink">{t}</p>
      <ul className="space-y-2">{items.map(([l, h]) => <li key={l}><Link href={h} className="hover:text-gs-pink">{l}</Link></li>)}</ul>
    </div>
  );
  return (
    <footer className="mt-14 border-t border-gs-border bg-white">
      <div className="bg-gs-blush">
        <div className="mx-auto flex max-w-[1440px] flex-col items-start justify-between gap-4 px-4 py-8 md:flex-row md:items-center">
          <div>
            <p className="font-semibold text-[24px] text-gs-ink md:text-[28px]">Be first to know</p>
            <p className="text-[13.5px] text-gs-muted">New drops, store launches and member-only offers. No spam.</p>
          </div>
          <form onSubmit={async (e) => {
            e.preventDefault();
            const f = e.currentTarget;
            const email = new FormData(f).get("email");
            await api("/newsletter", "POST", { email }).then(() => { f.reset(); alert("You are on the list."); }).catch((x) => alert(x.message));
          }} className="flex w-full max-w-md overflow-hidden rounded-full border border-gs-border bg-white md:w-auto md:min-w-[420px]">
            <input type="email" name="email" required placeholder="Your email address" aria-label="Email address" className="min-w-0 flex-1 bg-transparent px-5 py-3 text-[14px] outline-none" />
            <button className="bg-gs-pink px-6 text-[14px] font-semibold text-white hover:bg-gs-pinkHover">Subscribe</button>
          </form>
        </div>
      </div>
      <div className="mx-auto grid max-w-[1440px] grid-cols-2 gap-8 px-4 py-10 text-[13px] text-gs-muted md:grid-cols-5">
        <div className="col-span-2 md:col-span-1">
          <Wordmark className="h-9" />
          <p className="mt-3 leading-relaxed">Pakistan&apos;s marketplace for women&apos;s fashion. Independent boutiques and brands, one cart, one checkout.</p>
        </div>
        {col("Shop", navShown().map((n) => [n.label, n.href] as [string, string]))}
        {col("Customer care", [["Your orders", "/account#orders"], ["Contact support", "/account#support"], ["Returns & exchanges", "/account#support"], ["Contact us", "/contact-us"]])}
        {col("Sell on Gulsera", [["Open your shop", "/become-a-seller"], ["Delivery rates", "/seller/delivery"], ["Seller guide", "/become-a-seller"]])}
        {col("Company", [["About us", "/about-us"], ["All stores", "/brand"], ["Saved items", "/wishlist"]])}
      </div>
      <div className="border-t border-gs-border">
        <div className="mx-auto flex max-w-[1440px] flex-wrap items-center justify-between gap-3 px-4 py-4 pb-24 text-[12px] text-gs-muted md:pb-4">
          <span>© 2026 Gulsera. All rights reserved.</span>
          <span>Cash on delivery · JazzCash · Easypaisa · Debit &amp; credit cards</span>
        </div>
      </div>
    </footer>
  );
}

/** Page frame used by every Gulsera page. */
/** Fades each section in once when it scrolls into view. */
function useReveal() {
  useEffect(() => {
    const els = Array.from(document.querySelectorAll<HTMLElement>("main section, main li.gs-card"));
    if (!("IntersectionObserver" in window)) return;
    const io = new IntersectionObserver((entries) => {
      for (const e of entries) if (e.isIntersecting) { e.target.classList.add("gs-in"); io.unobserve(e.target); }
    }, { rootMargin: "0px 0px -40px 0px" });
    for (const el of els) { el.classList.add("gs-reveal"); io.observe(el); }
    return () => io.disconnect();
  }, []);
}

export function Page({ children, search = true, header = true }: { children: React.ReactNode; search?: boolean; header?: boolean }) {
  useReveal();
  return (
    <div className="min-h-screen bg-white pb-24 md:pb-0">
      {header && <Header search={search} />}
      <main className="gs-page mx-auto max-w-[1440px]">{children}</main>
      <Footer />
      <BottomNav />
    </div>
  );
}
