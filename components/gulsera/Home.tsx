"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { Gem, Gift, Percent, Tag, ArrowRight, BadgeCheck, ChevronLeft, ChevronRight, Headphones, Package, Plus, Quote, RotateCcw, ShieldCheck, Sparkles, Store, Truck, Wallet, Zap } from "lucide-react";
import { campaigns, categories, categoryCover, collections, heroSlides, occasions, products, sellers } from "@/lib/gulsera/data";

function CatPic({ c, className }: { c: (typeof categories)[number]; className: string }) {
  const src = categoryCover(c);
  return src ? <img src={src} alt="" loading="lazy" className={`${className} object-cover object-top`} /> : <span className={`${className} grid place-items-center bg-gs-blush font-promo text-gs-pink`}>{c.name[0]}</span>;
}
import { useShop } from "@/lib/gulsera/shop";
import { Page } from "./Shell";
import { ProductCard, Stars } from "./ui";

function Title({ children, sub, href, label = "View all" }: { children: React.ReactNode; sub?: string; href?: string; label?: string }) {
  return (
    <div className="mb-4 flex items-end justify-between gap-4">
      <div>
        <h2 className="font-semibold text-[24px] leading-tight text-gs-ink md:text-[30px]">{children}</h2>
        {sub && <p className="mt-0.5 text-[13px] text-gs-muted">{sub}</p>}
      </div>
      {href && <Link href={href} className="flex shrink-0 items-center gap-1 text-[13px] font-semibold text-gs-pink hover:underline">{label} <ChevronRight className="h-4 w-4" /></Link>}
    </div>
  );
}
const SEC = "mt-6 px-4 md:mt-8";

function Hero() {
  const [i, setI] = useState(0);
  const ref = useRef<HTMLDivElement>(null);
  const to = (k: number) => ref.current?.scrollTo({ left: ((k + heroSlides.length) % heroSlides.length) * ref.current.clientWidth, behavior: "smooth" });
  useEffect(() => {
    const t = setInterval(() => { if (!document.hidden) to(i + 1); }, 6000);
    return () => clearInterval(t);
  });
  return (
    <section aria-label="Featured" className="relative min-w-0">
      <div ref={ref} onScroll={() => ref.current && setI(Math.round(ref.current.scrollLeft / ref.current.clientWidth))} className="no-scrollbar flex snap-x snap-mandatory overflow-x-auto rounded-2xl">
        {heroSlides.map((s) => (
          <Link key={s.title} href={s.href} className="relative flex aspect-[2/1] w-full shrink-0 snap-center overflow-hidden bg-gs-blush md:aspect-auto md:h-[290px]">
            <img src={s.image} alt="" className="absolute right-0 top-0 h-full w-[56%] object-cover object-top" />
            <div className="absolute inset-y-0 left-[36%] w-[24%] bg-gradient-to-r from-gs-blush to-transparent" />
            <div className="relative z-10 flex w-[50%] flex-col justify-center pl-5 md:pl-12">
              <span className="text-[11px] font-semibold tracking-[.14em] text-gs-pink md:text-[13px]">{s.kicker}</span>
              <p className="mt-1 whitespace-pre-line font-promo text-[26px] leading-[1.02] text-gs-ink md:text-[42px]">{s.title}</p>
              <p className="mt-2 hidden max-w-sm text-[15px] text-gs-muted md:block">{s.copy}</p>
              <span className="mt-3 inline-flex w-fit items-center gap-2 rounded-full bg-gs-pink px-5 py-2 text-[12px] font-semibold text-white md:mt-4 md:px-6 md:py-2.5 md:text-[13px]">Shop the edit <ArrowRight className="h-4 w-4" /></span>
            </div>
          </Link>
        ))}
      </div>
      <button onClick={() => to(i - 1)} aria-label="Previous" className="absolute left-3 top-1/2 hidden h-11 w-11 -translate-y-1/2 place-items-center rounded-full bg-white/90 text-gs-pink shadow md:grid"><ChevronLeft className="h-5 w-5" /></button>
      <button onClick={() => to(i + 1)} aria-label="Next" className="absolute right-3 top-1/2 hidden h-11 w-11 -translate-y-1/2 place-items-center rounded-full bg-white/90 text-gs-pink shadow md:grid"><ChevronRight className="h-5 w-5" /></button>
      <div className="absolute bottom-3 left-12 flex gap-2">{heroSlides.map((_, k) => <button key={k} onClick={() => to(k)} aria-label={`Slide ${k + 1}`} className={`h-2 rounded-full transition-all ${k === i ? "w-6 bg-gs-pink" : "w-2 bg-gs-border"}`} />)}</div>
    </section>
  );
}


function TopBlock() {
  return (
    <section className="grid gap-3 px-4 pt-4 lg:grid-cols-[210px_minmax(0,1fr)_250px]">
      <aside className="hidden self-start rounded-xl border border-gs-border lg:block">
        <p className="border-b border-gs-border px-3 py-2 text-[13px] font-semibold text-gs-ink">Categories</p>
        {categories.slice(0, 8).map((c) => (
          <Link key={c.slug} href={`/explore?category=${c.slug}`} className="flex items-center gap-2.5 px-3 py-1.5 text-[13px] hover:bg-gs-blush">
            <CatPic c={c} className="h-7 w-7 shrink-0 rounded-full text-[14px]" />{c.name}<ChevronRight className="ml-auto h-3.5 w-3.5 text-gs-muted" />
          </Link>
        ))}
        {categories.length > 8 && <Link href="/category" className="flex items-center gap-1 px-3 py-2 text-[13px] font-semibold text-gs-pink hover:underline">View all {categories.length} categories<ChevronRight className="h-3.5 w-3.5" /></Link>}
        <p className="border-y border-gs-border px-3 py-2 text-[13px] font-semibold text-gs-ink">Occasions</p>
        <div className="flex flex-wrap gap-1.5 p-3">
          {occasions.map((o) => <Link key={o.slug} href={`/explore?occasion=${o.slug}`} className="rounded-full bg-gs-ivory px-2.5 py-1 text-[12px] hover:bg-gs-blush">{o.name}</Link>)}
        </div>
      </aside>
      <div className="grid min-w-0 gap-3">
        <Hero />
        <div className="grid grid-cols-3 gap-3">
          {[{ t: "Deals", s: "Deals of the day", h: "/explore?sort=deals", i: "/gulsera/camp-festive.jpg" }, { t: "New this week", s: "Fresh arrivals", h: "/explore?sort=new", i: "/gulsera/p2.jpg" }, { t: "Modest wear", s: "Abayas & more", h: "/explore?category=abayas", i: "/gulsera/cat-abayas.jpg" }].map((x) => (
            <Link key={x.t} href={x.h} className="relative flex h-[88px] overflow-hidden rounded-xl bg-gs-blush md:h-[104px]">
              <img src={x.i} alt="" loading="lazy" className="absolute right-0 top-0 h-full w-2/5 object-cover object-top" />
              <span className="relative z-10 flex w-3/5 flex-col justify-center pl-3 md:pl-4"><b className="font-semibold text-[15px] leading-tight text-gs-ink md:text-[19px]">{x.t}</b><span className="text-[11px] text-gs-muted md:text-[12.5px]">{x.s}</span></span>
            </Link>
          ))}
        </div>
      </div>
      <div className="hidden flex-col gap-3 lg:flex">
        <AccountCard />
        <Link href="/become-a-seller" className="rounded-xl bg-gs-pink p-4 text-white"><Store className="h-6 w-6" strokeWidth={1.5} /><p className="font-semibold mt-2 text-[20px] leading-tight">Open your shop</p><p className="text-[12px] text-white/80">Free to join. Orders by email.</p></Link>
        <Link href="/explore?sort=deals" className="rounded-xl bg-gs-blush p-4"><Percent className="h-6 w-6 text-gs-ink" strokeWidth={1.5} /><p className="font-semibold mt-2 text-[20px] leading-tight text-gs-ink">Today&apos;s offers</p><p className="text-[12px] text-gs-muted">Save on festive and everyday wear.</p></Link>
        <div className="flex-1 rounded-xl border border-gs-border p-3 text-[12px] text-gs-muted"><p className="font-semibold text-gs-ink">Payment options</p><p className="mt-1">Cash on delivery, JazzCash, Easypaisa, cards.</p></div>
      </div>
    </section>
  );
}

function AccountCard() {
  const { user } = useShop();
  return (
    <div className="rounded-xl border border-gs-border p-3">
      <p className="text-[14px] font-semibold">{user ? `Hi, ${user.name.split(" ")[0]}` : "Welcome to Gulsera"}</p>
      <p className="text-[12px] text-gs-muted">{user ? "Pick up where you left off." : "Sign in for orders and saved items."}</p>
      <div className="mt-2 grid grid-cols-2 gap-2">
        <Link href="/account" className="rounded-lg bg-gs-pink py-1.5 text-center text-[12.5px] font-semibold text-white">{user ? "Account" : "Login"}</Link>
        <Link href="/account" className="rounded-lg border border-gs-ink py-1.5 text-center text-[12.5px] font-semibold text-gs-ink">{user ? "Orders" : "Sign up"}</Link>
      </div>
    </div>
  );
}

function QuickLinks() {
  const q = [
    { I: Zap, l: "Flash deals", h: "/explore?sort=deals" }, { I: Sparkles, l: "New in", h: "/explore?sort=new" }, { I: Gift, l: "Gifting", h: "/explore?occasion=gifting" }, { I: Gem, l: "Wedding", h: "/explore?occasion=wedding" },
    { I: Tag, l: "Under 5k", h: "/explore?price=0-5000" }, { I: Store, l: "All stores", h: "/brand" }, { I: Truck, l: "Free delivery", h: "/explore" }, { I: Percent, l: "Sale", h: "/explore?sort=deals" },
  ];
  return (
    <section className="mt-4 grid grid-cols-4 gap-2 px-4 md:grid-cols-8">
      {q.map(({ I, l, h }) => (
        <Link key={l} href={h} className="flex flex-col items-center gap-1.5 rounded-xl border border-gs-border py-3 text-[12px] font-medium transition hover:border-gs-pink hover:bg-gs-blush">
          <span className="grid h-9 w-9 place-items-center rounded-full bg-gs-blush text-gs-pink"><I className="h-[18px] w-[18px]" strokeWidth={1.7} /></span>{l}
        </Link>
      ))}
    </section>
  );
}

function CategoryRow({ slug }: { slug: string }) {
  const c = categories.find((x) => x.slug === slug);
  const list = products.filter((p) => p.category === slug).slice(0, 10);
  if (!c || !list.length) return null;
  return (
    <section className={`${SEC} grid gap-3 lg:grid-cols-[230px_minmax(0,1fr)]`}>
      <Link href={`/explore?category=${slug}`} className="relative hidden overflow-hidden rounded-xl bg-gs-blush lg:block">
        <img src={c.image} alt="" loading="lazy" className="absolute inset-0 h-full w-full object-cover object-top" />
        <div className="absolute inset-0 bg-gradient-to-t from-black/80 to-transparent" />
        <div className="absolute bottom-0 p-4 text-white"><p className="font-promo text-[28px] leading-tight">{c.name}</p><span className="mt-1 inline-flex items-center gap-1 text-[13px] font-medium">Shop all <ArrowRight className="h-4 w-4" /></span></div>
      </Link>
      <div>
        <Title href={`/explore?category=${slug}`}>{c.name}</Title>
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-5">{list.map((p) => <ProductCard key={p.id} p={p} />)}</div>
      </div>
    </section>
  );
}

function Benefits() {
  const items = [
    { Icon: Truck, a: "Delivery across Pakistan", b: "Rates set by each store" },
    { Icon: Wallet, a: "Cash on delivery", b: "Pay when it arrives" },
    { Icon: RotateCcw, a: "Easy returns", b: "On eligible items" },
    { Icon: BadgeCheck, a: "Verified stores", b: "Every seller is reviewed" },
  ];
  return (
    <section className="mt-5 px-4">
      <div className="grid grid-cols-2 gap-y-4 rounded-2xl bg-gs-ivory px-4 py-4 md:grid-cols-4">
        {items.map(({ Icon, a, b }) => (
          <div key={a} className="flex items-center gap-3 md:justify-center">
            <Icon className="h-7 w-7 shrink-0 text-gs-ink" strokeWidth={1.4} />
            <p className="text-[13px] font-semibold leading-tight">{a}<span className="block text-[11.5px] font-normal text-gs-muted">{b}</span></p>
          </div>
        ))}
      </div>
    </section>
  );
}

function CategoryCircles() {
  return (
    <section className="mt-8 px-4">
      <div className="no-scrollbar flex justify-between gap-5 overflow-x-auto">
        {categories.map((c) => (
          <Link key={c.slug} href={`/explore?category=${c.slug}`} className="group w-[84px] shrink-0 text-center md:w-[130px]">
            <img src={c.image} alt="" loading="lazy" className="mx-auto aspect-square w-full rounded-full border-2 border-transparent object-cover object-top p-0.5 ring-1 ring-gs-border transition group-hover:ring-2 group-hover:ring-gs-pink" />
            <p className="mt-2 text-[13px] font-medium">{c.name}</p>
          </Link>
        ))}
      </div>
    </section>
  );
}

function useCountdown(hours: number) {
  const [end] = useState(() => Date.now() + hours * 3600_000);
  const [left, setLeft] = useState(hours * 3600);
  useEffect(() => { const t = setInterval(() => setLeft(Math.max(0, Math.floor((end - Date.now()) / 1000))), 1000); return () => clearInterval(t); }, [end]);
  return [Math.floor(left / 3600), Math.floor((left % 3600) / 60), left % 60].map((n) => String(n).padStart(2, "0"));
}

function Deals() {
  const t = useCountdown(8);
  const list = products.filter((p) => p.compareAt && p.stock > 0).sort((a, b) => (b.compareAt! - b.price) / b.compareAt! - (a.compareAt! - a.price) / a.compareAt!).slice(0, 14);
  return (
    <section className={SEC}>
      <div className="mb-4 flex flex-wrap items-center gap-x-4 gap-y-2 border-b border-gs-border pb-3">
        <h2 className="font-semibold flex items-center gap-2 text-[24px] text-gs-ink md:text-[30px]"><Zap className="h-6 w-6" strokeWidth={1.6} /> Deals of the day</h2>
        <div className="flex items-center gap-1 text-[13px] font-semibold" aria-label="Time left">
          <span className="mr-1 text-[12px] font-normal text-gs-muted">Ends in</span>
          {t.map((x, k) => <span key={k} className="rounded-md bg-gs-blush px-2 py-1 text-gs-pink">{x}</span>)}
        </div>
        <Link href="/explore?sort=deals" className="ml-auto flex items-center gap-1 text-[13px] font-semibold text-gs-pink hover:underline">See all deals <ChevronRight className="h-4 w-4" /></Link>
      </div>
      <div className="no-scrollbar flex gap-3 overflow-x-auto">{list.map((p) => <ProductCard key={p.id} p={p} rail />)}</div>
    </section>
  );
}

function Categories() {
  return (
    <section className={SEC}>
      <Title href="/category" sub="Everything from everyday kurtis to wedding wear">Shop by category</Title>
      <div className="grid grid-cols-3 gap-3 md:grid-cols-6">
        {categories.slice(0, 11).map((c, i) => (
          <Link key={c.slug} href={`/explore?category=${c.slug}`} className={`group overflow-hidden rounded-xl border border-gs-border bg-white text-center transition hover:border-gs-pink hover:shadow-md ${i >= 5 ? "hidden md:block" : ""}`}>
            <CatPic c={c} className="aspect-square w-full text-[40px] transition duration-500 group-hover:scale-105" />
            <p className="truncate px-1 py-2 text-[13px] font-medium">{c.name}</p>
          </Link>
        ))}
        <Link href="/category" className="grid place-items-center rounded-xl border border-dashed border-gs-pink bg-gs-blush/40 p-3 text-center text-gs-pink transition hover:bg-gs-blush">
          <span><span className="block text-[26px] font-semibold leading-none">{categories.length}</span><span className="mt-1 block text-[13px] font-semibold">View all categories</span><ChevronRight className="mx-auto mt-1 h-4 w-4" /></span>
        </Link>
      </div>
    </section>
  );
}

function Campaigns() {
  if (!campaigns.length) return null;
  return (
    <section className={`${SEC} grid gap-3 md:grid-cols-2`}>
      {campaigns.map((t) => (
        <Link key={t.title} href={t.href} className="relative flex h-36 overflow-hidden rounded-xl bg-gs-blush md:h-44">
          <img src={t.image} alt="" loading="lazy" className="absolute right-0 top-0 h-full w-1/2 object-cover object-top" />
          <div className="relative z-10 flex w-1/2 flex-col justify-center p-5">
            <p className="font-promo text-[24px] leading-tight text-gs-ink md:text-[28px]">{t.title}</p>
            <p className="mt-1 text-[12.5px] text-gs-muted">{t.copy}</p>
            <span className="mt-3 inline-flex w-fit items-center gap-1.5 rounded-full bg-gs-pink px-5 py-2 text-[13px] font-semibold text-white">Shop Now <ArrowRight className="h-4 w-4" /></span>
          </div>
        </Link>
      ))}
    </section>
  );
}

function TopStores() {
  return (
    <section className={SEC}>
      <Title href="/brand" label="All stores" sub="Independent boutiques with their own delivery and returns">Top stores</Title>
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
        {sellers.map((s) => {
          const items = products.filter((p) => p.seller === s.slug).slice(0, 3);
          return (
            <Link key={s.slug} href={`/brand/${s.slug}`} className="rounded-xl border border-gs-border bg-white p-3 transition hover:border-gs-pink hover:shadow-md">
              <div className="flex items-center gap-3">
                <span className="grid h-11 w-11 place-items-center rounded-full bg-gs-blush font-semibold text-[20px] text-gs-ink">{s.name[0]}</span>
                <div className="min-w-0">
                  <p className="truncate text-[14px] font-semibold">{s.name}</p>
                  <p className="text-[12px] text-gs-muted">{s.city} · {products.filter((p) => p.seller === s.slug).length} products</p>
                </div>
              </div>
              <div className="mt-3 grid grid-cols-3 gap-1.5">
                {items.map((p) => <img key={p.id} src={p.images[0]} alt="" loading="lazy" className="aspect-[3/4] w-full rounded-md object-cover object-top" />)}
              </div>
              <span className="mt-3 block rounded-lg border border-gs-ink py-1.5 text-center text-[13px] font-semibold text-gs-ink">Visit store</span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}


function Trending() {
  const [tab, setTab] = useState("all");
  const list = (tab === "all" ? products : products.filter((p) => p.category === tab)).slice(0, 12);
  return (
    <section className={SEC}>
      <Title href="/explore" sub="What shoppers are adding to their bags this week">Trending now</Title>
      <div className="no-scrollbar mb-4 flex gap-2 overflow-x-auto">
        {[{ slug: "all", name: "All" }, ...categories].map((c) => (
          <button key={c.slug} onClick={() => setTab(c.slug)} className={`shrink-0 rounded-full border px-4 py-1.5 text-[13px] font-medium transition ${tab === c.slug ? "border-gs-pink bg-gs-pink text-white" : "border-gs-border hover:border-gs-pink"}`}>{c.name}</button>
        ))}
      </div>
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6">{list.map((p) => <ProductCard key={p.id} p={p} />)}</div>
      {list.length === 0 && <p className="py-10 text-center text-[14px] text-gs-muted">Nothing here yet. Check back soon.</p>}
    </section>
  );
}

function PriceTiles() {
  const tiers = [{ max: 5000, label: "Under PKR 5,000", note: "Everyday basics" }, { max: 8000, label: "Under PKR 8,000", note: "Smart picks" }, { max: 10000, label: "Under PKR 10,000", note: "Statement pieces" }, { max: 99999, label: "Premium", note: "Occasion wear" }];
  return (
    <section className={SEC}>
      <Title sub="Find something that fits your budget">Shop by price</Title>
      <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
        {tiers.map((t, k) => (
          <Link key={t.label} href={`/explore?price=0-${t.max}`} className={`rounded-2xl p-5 transition hover:-translate-y-0.5 hover:shadow-md ${k % 2 ? "bg-gs-ivory" : "bg-gs-blush"}`}>
            <p className="font-semibold text-[22px] leading-tight text-gs-ink">{t.label}</p>
            <p className="mt-1 text-[12.5px] text-gs-muted">{t.note}</p>
            <ArrowRight className="mt-5 h-5 w-5 text-gs-ink" />
          </Link>
        ))}
      </div>
    </section>
  );
}

function BestSellers() {
  const list = [...products].sort((a, b) => b.price - a.price).slice(0, 9);
  return (
    <section className={SEC}>
      <Title href="/explore" sub="Ranked by orders across all stores">Best sellers</Title>
      <div className="no-scrollbar flex gap-3 overflow-x-auto">
        {list.map((p, k) => (
          <div key={p.id} className="relative shrink-0">
            <span className="absolute -left-1 -top-1 z-10 grid h-8 w-8 place-items-center rounded-full bg-gs-pink text-[14px] font-bold text-white shadow">{k + 1}</span>
            <ProductCard p={p} rail />
          </div>
        ))}
      </div>
    </section>
  );
}

function Collections() {
  return (
    <section className={SEC}>
      <Title sub="Curated edits from our stores">Collections</Title>
      <div className="grid gap-3 md:grid-cols-3">
        {collections.map((c) => (
          <Link key={c.slug} href={`/explore?collection=${c.slug}`} className="group relative block overflow-hidden rounded-2xl">
            <img src={c.image} alt="" loading="lazy" className="aspect-[4/3] w-full object-cover object-top transition duration-700 group-hover:scale-105" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/75 via-transparent to-transparent" />
            <div className="absolute bottom-0 p-5 text-white">
              <p className="font-promo text-[26px] leading-tight">{c.name}</p>
              <span className="mt-1 inline-flex items-center gap-1 text-[13px] font-medium">Explore <ArrowRight className="h-4 w-4" /></span>
            </div>
          </Link>
        ))}
      </div>
    </section>
  );
}

function Occasions() {
  return (
    <section className={SEC}>
      <Title sub="Dress for the moment">Shop by occasion</Title>
      <div className="grid grid-cols-3 gap-3 md:grid-cols-6">
        {occasions.map((o) => {
          const p = products.find((x) => x.occasions.includes(o.slug));
          return (
            <Link key={o.slug} href={`/explore?occasion=${o.slug}`} className="group text-center">
              <div className="aspect-[4/5] overflow-hidden rounded-2xl bg-gs-ivory">{p && <img src={p.images[0]} alt="" loading="lazy" className="h-full w-full object-cover object-top transition duration-500 group-hover:scale-105" />}</div>
              <p className="mt-2 text-[13.5px] font-medium">{o.name}</p>
            </Link>
          );
        })}
      </div>
    </section>
  );
}

function NewArrivals() {
  const list = products.filter((p) => p.newArrival).sort((a, b) => b.createdAt - a.createdAt);
  return (
    <section className={SEC}>
      <Title href="/explore?sort=new" sub="Fresh from our stores this week">New arrivals</Title>
      <div className="no-scrollbar flex gap-3 overflow-x-auto">{list.map((p) => <ProductCard key={p.id} p={p} rail />)}</div>
    </section>
  );
}

function WomenSupportingWomen() {
  return (
    <section className={SEC}>
      <div className="relative flex min-h-[170px] overflow-hidden rounded-2xl bg-gs-blush md:min-h-[260px]">
        <img src="/gulsera/women-banner.jpg" alt="" loading="lazy" className="absolute right-0 top-0 h-full w-[44%] object-cover" />
        <div className="relative z-10 flex w-[60%] flex-col justify-center p-5 md:p-12">
          <p className="font-promo text-[24px] leading-[1.05] text-gs-ink md:text-[44px]">Women<br />Supporting Women</p>
          <p className="mt-2 max-w-md text-[12.5px] leading-snug text-gs-muted md:text-[15px]">Every purchase backs an independent boutique or local brand run by women across Pakistan.</p>
          <Link href="/brand" className="mt-4 inline-flex w-fit items-center gap-1.5 rounded-full bg-gs-pink px-5 py-2 text-[12.5px] font-semibold text-white md:text-[14px]">Meet the stores <ArrowRight className="h-4 w-4" /></Link>
        </div>
      </div>
    </section>
  );
}

function HowItWorks() {
  const steps = [
    { Icon: Sparkles, t: "Discover", d: "Browse pieces from independent boutiques in one place." },
    { Icon: Package, t: "Fill one bag", d: "Mix items from different stores. Each store ships its own." },
    { Icon: ShieldCheck, t: "Check out securely", d: "Pay by card, wallet or cash on delivery." },
    { Icon: Truck, t: "Delivered to you", d: "Track every parcel and return eligible items easily." },
  ];
  return (
    <section className={SEC}>
      <Title sub="One marketplace, many boutiques">How Gulsera works</Title>
      <ol className="grid gap-3 md:grid-cols-4">
        {steps.map(({ Icon, t, d }, k) => (
          <li key={t} className="rounded-2xl border border-gs-border p-5">
            <div className="flex items-center justify-between"><span className="grid h-11 w-11 place-items-center rounded-full bg-gs-blush text-gs-pink"><Icon className="h-5 w-5" strokeWidth={1.6} /></span><span className="font-semibold text-[28px] text-gs-muted">{k + 1}</span></div>
            <p className="mt-4 text-[15px] font-semibold">{t}</p>
            <p className="mt-1 text-[13px] leading-relaxed text-gs-muted">{d}</p>
          </li>
        ))}
      </ol>
    </section>
  );
}

function FeaturedBrands() {
  return (
    <section className={SEC}>
      <Title href="/brand" sub="Boutiques and labels you can trust">Featured stores</Title>
      <div className="no-scrollbar flex gap-2.5 overflow-x-auto">
        {sellers.map((s) => <Link key={s.slug} href={`/brand/${s.slug}`} className="flex h-14 shrink-0 items-center rounded-xl border border-gs-border px-7 text-[13px] font-semibold tracking-[.12em] hover:border-gs-pink hover:text-gs-pink">{s.logoText}</Link>)}
      </div>
    </section>
  );
}

function SellBanner() {
  const perks = [{ t: "Free to open", d: "No setup fee to list your boutique." }, { t: "Your delivery rates", d: "Set charges city by city." }, { t: "Orders by email", d: "Every order lands in your inbox." }];
  return (
    <section className={SEC}>
      <div className="overflow-hidden rounded-2xl bg-gs-burgundy text-white">
        <div className="grid gap-8 p-6 md:grid-cols-[1.2fr_1fr] md:p-12">
          <div>
            <p className="font-promo text-[30px] leading-[1.05] md:text-[46px]">Have a boutique? Sell on Gulsera.</p>
            <p className="mt-3 max-w-md text-[14.5px] text-white/80">Reach shoppers across Pakistan, keep your own brand and manage everything from one seller account.</p>
            <Link href="/become-a-seller" className="mt-6 inline-flex items-center gap-2 rounded-full bg-white px-7 py-3 text-[14px] font-semibold text-gs-pink hover:bg-gs-blush">Become a seller <ArrowRight className="h-4 w-4" /></Link>
          </div>
          <ul className="space-y-3">
            {perks.map((p) => <li key={p.t} className="flex gap-3 rounded-xl bg-white/10 p-4"><Store className="mt-0.5 h-5 w-5 shrink-0" strokeWidth={1.6} /><span><span className="block text-[14.5px] font-semibold">{p.t}</span><span className="text-[13px] text-white/75">{p.d}</span></span></li>)}
          </ul>
        </div>
      </div>
    </section>
  );
}

function Reviews() {
  const r = [
    { n: "Ayesha K.", c: "Lahore", t: "The kurti fits perfectly and the embroidery is beautiful. Delivery took three days." },
    { n: "Sana R.", c: "Karachi", t: "I ordered from two stores in one cart and both parcels arrived on time. So easy." },
    { n: "Hira M.", c: "Islamabad", t: "Lovely modest wear options. Cash on delivery made me comfortable trying a new store." },
  ];
  return (
    <section className={SEC}>
      <Title sub="Sample reviews, replace with real ones from your backend">What shoppers say</Title>
      <div className="grid gap-3 md:grid-cols-3">
        {r.map((x) => (
          <figure key={x.n} className="rounded-2xl bg-gs-ivory p-5">
            <Quote className="h-6 w-6 text-gs-muted" />
            <blockquote className="mt-2 text-[14px] leading-relaxed">{x.t}</blockquote>
            <figcaption className="mt-4 flex items-center justify-between text-[13px]"><span><b>{x.n}</b> <span className="text-gs-muted">· {x.c}</span></span><Stars r={5} /></figcaption>
          </figure>
        ))}
      </div>
    </section>
  );
}

function JustForYou() {
  const [n, setN] = useState(18);
  return (
    <section className={SEC}>
      <Title sub="Picked from every store">Just for you</Title>
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6">{products.slice(0, n).map((p) => <ProductCard key={p.id} p={p} />)}</div>
      {n < products.length && <div className="mt-6 text-center"><button onClick={() => setN(n + 12)} className="rounded-full border border-gs-ink px-10 py-2.5 text-[14px] font-semibold text-gs-ink hover:bg-gs-ivory">Load more</button></div>}
    </section>
  );
}

function Faq() {
  const q = [
    ["Can I buy from different stores in one order?", "Yes. Add items from any store to one bag. Each store packs and ships its own items."],
    ["How much is delivery?", "Each store sets its own delivery charge by city. You see the total before you pay."],
    ["Can I pay cash on delivery?", "Yes, cash on delivery is available on eligible orders."],
    ["How do returns work?", "Eligible items can be returned within the store's return window. Contact support from your account."],
    ["How do I sell on Gulsera?", "Open the Become a seller page, create your shop and add products. Orders are emailed to you."],
  ];
  return (
    <section className={SEC}>
      <Title sub="Quick answers for shoppers and sellers">Frequently asked questions</Title>
      <div className="divide-y divide-gs-border rounded-2xl border border-gs-border">
        {q.map(([a, b]) => (
          <details key={a} className="group px-5 py-4">
            <summary className="flex cursor-pointer list-none items-center justify-between gap-4 text-[14.5px] font-medium">{a}<Plus className="h-5 w-5 shrink-0 text-gs-ink transition group-open:rotate-45" /></summary>
            <p className="mt-2 max-w-3xl text-[13.5px] leading-relaxed text-gs-muted">{b}</p>
          </details>
        ))}
      </div>
    </section>
  );
}

export function TrustStrip() { return <Benefits />; }

export default function Home() {
  return (
    <Page>
      <TopBlock />
      <QuickLinks />
      <Deals />
      <Categories />
      <Reviews />
      <Campaigns />
      <Trending />
      <CategoryRow slug={categories[0]?.slug ?? ""} />
      <CategoryRow slug={categories[1]?.slug ?? ""} />
      <TopStores />
      <CategoryRow slug={categories[2]?.slug ?? ""} />
      <PriceTiles />
      <BestSellers />
      <CategoryRow slug={categories[3]?.slug ?? ""} />
      <Collections />
      <WomenSupportingWomen />
      <Occasions />
      <NewArrivals />
      <HowItWorks />
      <FeaturedBrands />
      <SellBanner />
      <Benefits />
      <JustForYou />
      <Faq />
    </Page>
  );
}
