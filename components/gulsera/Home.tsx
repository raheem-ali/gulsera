"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { ArrowRight, Briefcase, CalendarDays, Gift, Gem, Headphones, Palmtree, PartyPopper, RotateCcw, ShieldCheck, Truck } from "lucide-react";
import { categories, collections, heroSlides, occasions, products, sellers } from "@/lib/gulsera/data";
import { Page } from "./Shell";
import { ProductCard, SectionHeader } from "./ui";

function Hero() {
  const [i, setI] = useState(0);
  const ref = useRef<HTMLDivElement>(null);
  // Swipe on phones (scroll snap); dots follow the scroll position.
  const onScroll = () => {
    const el = ref.current;
    if (el) setI(Math.round(el.scrollLeft / el.clientWidth));
  };
  useEffect(() => {
    const t = setInterval(() => {
      const el = ref.current;
      if (!el || document.hidden) return;
      const next = (Math.round(el.scrollLeft / el.clientWidth) + 1) % heroSlides.length;
      el.scrollTo({ left: next * el.clientWidth, behavior: "smooth" });
    }, 6000);
    return () => clearInterval(t);
  }, []);
  return (
    <section aria-label="Featured collections" className="px-4">
      <div ref={ref} onScroll={onScroll} className="no-scrollbar flex snap-x snap-mandatory overflow-x-auto rounded-2xl">
        {heroSlides.map((s) => (
          <Link key={s.title} href={s.href} className="relative flex aspect-[2.15/1] w-full shrink-0 snap-center overflow-hidden bg-gs-ivory md:aspect-[3/1]">
            <img src={s.image} alt="" className="absolute right-0 top-0 h-full w-[52%] object-cover object-top" />
            <div className="absolute inset-y-0 left-[40%] w-[20%] bg-gradient-to-r from-gs-ivory to-transparent" />
            <img src="/gulsera/floral-corner.png" alt="" aria-hidden className="absolute left-0 top-0 w-20 opacity-80 md:w-32" />
            <div className="relative z-10 flex w-[58%] flex-col justify-center pl-[8%] pr-2">
              <p className="text-[10px] font-medium tracking-[.3em] text-gs-deep md:text-[13px]">{s.kicker}</p>
              <h1 className="mt-1 whitespace-pre-line font-serif text-[28px] leading-[1.02] text-gs-burgundy sm:text-[36px] md:text-[52px]">{s.title}</h1>
              <p className="mt-1.5 text-[12px] text-gs-muted md:text-[15px]">{s.copy}</p>
              <span className="mt-3 inline-flex w-fit items-center gap-1.5 rounded-lg bg-gs-burgundy px-3.5 py-2 text-[12px] font-semibold text-white md:text-[14px]">
                Shop Now <ArrowRight className="h-4 w-4" />
              </span>
            </div>
          </Link>
        ))}
      </div>
      <div className="mt-3 flex justify-center gap-2" aria-hidden>
        {heroSlides.map((_, k) => (
          <span key={k} className={`h-2 w-2 rounded-full ${k === i ? "bg-gs-burgundy" : "bg-gs-rose"}`} />
        ))}
      </div>
    </section>
  );
}

function ShopByBrands() {
  return (
    <section className="mt-7">
      <SectionHeader title="Shop by Brands" href="/brand" />
      <div className="no-scrollbar flex gap-4 overflow-x-auto px-4">
        {sellers.map((s) => (
          <Link key={s.slug} href={`/brand/${s.slug}`} className="flex w-[76px] shrink-0 flex-col items-center gap-1.5 text-center md:w-24">
            <span className="grid h-[72px] w-[72px] place-items-center rounded-full border border-gs-border bg-gs-blush font-serif text-[28px] text-gs-burgundy md:h-20 md:w-20">
              {s.name[0]}
            </span>
            <span className="line-clamp-2 text-[12px] leading-tight text-gs-ink">{s.name}</span>
          </Link>
        ))}
      </div>
    </section>
  );
}

function CategoryRail() {
  return (
    <section className="mt-7">
      <SectionHeader title="Shop by Category" href="/explore" />
      <div className="no-scrollbar flex gap-3 overflow-x-auto px-4">
        {categories.map((c) => (
          <Link key={c.slug} href={`/explore?category=${c.slug}`} className="w-[88px] shrink-0 text-center md:w-[120px]">
            <div className="aspect-[1/1.08] overflow-hidden rounded-xl bg-gs-ivory">
              <img src={c.image} alt="" loading="lazy" className="h-full w-full object-cover object-top" />
            </div>
            <p className="mt-1.5 text-[13px] leading-tight text-gs-ink">{c.name}</p>
          </Link>
        ))}
      </div>
    </section>
  );
}

function CampaignTiles() {
  const tiles = [
    { title: "Festive\nEdit", copy: "Elegant styles\nfor special occasions.", image: "/gulsera/camp-festive.jpg", href: "/explore?occasion=festive" },
    { title: "Everyday\nEssentials", copy: "Comfortable.\nStylish. Versatile.", image: "/gulsera/camp-everyday.jpg", href: "/explore?occasion=everyday" },
  ];
  return (
    <section className="mt-7 grid grid-cols-2 gap-3 px-4">
      {tiles.map((t) => (
        <Link key={t.title} href={t.href} className="relative flex aspect-[1.2/1] overflow-hidden rounded-xl bg-gs-blush sm:aspect-[1.6/1] md:aspect-[2.4/1]">
          <img src={t.image} alt="" loading="lazy" className="absolute bottom-0 right-0 h-[62%] w-[52%] object-cover object-top sm:h-full sm:w-[48%]" />
          <div className="relative z-10 flex w-full flex-col p-3 sm:w-[60%] md:p-5">
            <p className="whitespace-pre-line font-serif text-[19px] leading-[1.05] text-gs-burgundy md:text-[30px]">{t.title}</p>
            <p className="mt-1 max-w-[56%] whitespace-pre-line text-[11px] leading-snug text-gs-muted sm:max-w-none md:text-[13px]">{t.copy}</p>
            <span className="mt-auto grid h-7 w-7 place-items-center rounded-full bg-gs-burgundy text-white" aria-hidden>
              <ArrowRight className="h-4 w-4" />
            </span>
          </div>
        </Link>
      ))}
    </section>
  );
}

function NewArrivals() {
  const list = products.filter((p) => p.newArrival).sort((a, b) => b.createdAt - a.createdAt);
  return (
    <section className="mt-7">
      <SectionHeader title="New Arrivals" href="/explore?sort=new" />
      <div className="no-scrollbar flex gap-3 overflow-x-auto px-4">
        {list.map((p) => (
          <ProductCard key={p.id} p={p} rail />
        ))}
      </div>
    </section>
  );
}

const OCC_ICON: Record<string, React.ElementType> = { calendar: CalendarDays, briefcase: Briefcase, party: PartyPopper, palm: Palmtree, rings: Gem, gift: Gift };

function Occasions() {
  return (
    <section className="mt-7">
      <SectionHeader title="Shop by Occasion" />
      <div className="no-scrollbar flex justify-between gap-2 overflow-x-auto px-4">
        {occasions.map((o) => {
          const Icon = OCC_ICON[o.icon];
          return (
            <Link key={o.slug} href={`/explore?occasion=${o.slug}`} className="flex w-16 shrink-0 flex-col items-center gap-1.5 md:w-24">
              <span className="grid h-14 w-14 place-items-center rounded-full bg-gs-blush text-gs-burgundy">
                <Icon className="h-6 w-6" strokeWidth={1.5} />
              </span>
              <span className="text-[12px] text-gs-ink">{o.name}</span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}

function WomenSupportingWomen() {
  return (
    <section className="mt-7 px-4">
      <div className="relative flex min-h-[150px] overflow-hidden rounded-2xl bg-gs-blush md:min-h-[220px]">
        <img src="/gulsera/women-banner.jpg" alt="" loading="lazy" className="absolute right-0 top-0 h-full w-[42%] object-cover" />
        <div className="relative z-10 w-[62%] p-4 md:p-8">
          <p className="font-serif text-[22px] leading-[1.05] text-gs-burgundy md:text-[36px]">Women<br />Supporting Women</p>
          <p className="mt-1.5 text-[12px] leading-snug text-gs-muted md:text-[15px]">Discover independent boutiques and local brands on Gulsera.</p>
          <Link href="/brand" className="mt-3 inline-flex items-center gap-1.5 rounded-lg bg-gs-burgundy px-3.5 py-2 text-[12px] font-semibold text-white md:text-[14px]">
            Explore Brands <ArrowRight className="h-4 w-4" />
          </Link>
        </div>
      </div>
    </section>
  );
}

function FeaturedBrands() {
  return (
    <section className="mt-7">
      <SectionHeader title="Featured Brands" href="/brand" />
      <div className="no-scrollbar flex gap-2.5 overflow-x-auto px-4">
        {sellers.map((s) => (
          <Link key={s.slug} href={`/brand/${s.slug}`} className="flex h-12 shrink-0 items-center rounded-lg border border-gs-border px-5 text-[13px] font-semibold tracking-[.12em] text-gs-ink hover:border-gs-rose">
            {s.logoText}
          </Link>
        ))}
      </div>
    </section>
  );
}

function Collections() {
  return (
    <section className="mt-7">
      <SectionHeader title="Collections" />
      <div className="grid grid-cols-3 gap-3 px-4">
        {collections.map((c) => (
          <Link key={c.slug} href={`/explore?collection=${c.slug}`} className="overflow-hidden rounded-xl bg-gs-ivory">
            <img src={c.image} alt="" loading="lazy" className="aspect-[1.4/1] w-full object-cover object-top" />
            <p className="py-2 text-center text-[13px] text-gs-ink">{c.name}</p>
          </Link>
        ))}
      </div>
    </section>
  );
}

export function TrustStrip() {
  const items = [
    { Icon: Truck, a: "Fast", b: "Delivery" },
    { Icon: RotateCcw, a: "Easy", b: "Returns" },
    { Icon: ShieldCheck, a: "Secure", b: "Payment" },
    { Icon: Headphones, a: "Dedicated", b: "Support" },
  ];
  return (
    <section className="mt-7 px-4">
      <div className="grid grid-cols-4 divide-x divide-gs-border rounded-xl border border-gs-border py-3">
        {items.map(({ Icon, a, b }) => (
          <div key={a} className="flex flex-col items-center gap-1 px-1 text-center sm:flex-row sm:justify-center sm:gap-2 sm:text-left">
            <Icon className="h-6 w-6 shrink-0 text-gs-burgundy" strokeWidth={1.5} />
            <p className="text-[11px] leading-tight text-gs-ink">{a}<br />{b}</p>
          </div>
        ))}
      </div>
    </section>
  );
}

export default function Home() {
  return (
    <Page>
      <Hero />
      <ShopByBrands />
      <CategoryRail />
      <CampaignTiles />
      <NewArrivals />
      <Occasions />
      <WomenSupportingWomen />
      <FeaturedBrands />
      <Collections />
      <TrustStrip />
    </Page>
  );
}
