"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useState } from "react";
import { ChevronRight, Heart, LogOut, MapPin, Mail, Package, Search, Settings, Store } from "lucide-react";
import { money, products, sellerBySlug, sellers, type Seller } from "@/lib/gulsera/data";
import { useShop } from "@/lib/gulsera/shop";
import { DASHBOARD_URL } from "@/lib/gulsera/api";
import { CITIES } from "@/lib/gulsera/delivery";
import { Page } from "./Shell";
import { Button, EmptyState, Field, ProductCard } from "./ui";

// ───────────────────────── Brands directory ─────────────────────────
export function Brands() {
  const [q, setQ] = useState("");
  const list = sellers.filter((s) => `${s.name} ${s.city}`.toLowerCase().includes(q.toLowerCase()));
  return (
    <Page search={false}>
      <div className="px-4">
        <h1 className="text-[22px] font-semibold text-gs-ink">Brands &amp; Boutiques</h1>
        <p className="mt-1 text-[14px] text-gs-muted">Independent shops selling on Gulsera.</p>
        <label className="mt-4 flex h-12 items-center gap-3 rounded-full border border-gs-border px-4">
          <Search className="h-5 w-5 text-gs-muted" />
          <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search brands" aria-label="Search brands" className="flex-1 bg-transparent text-[14px] outline-none" />
        </label>
        {list.length === 0 ? (
          <EmptyState title="No brands found" text="Try another name." action="See all brands" href="/brand" />
        ) : (
          <ul className="mt-5 grid gap-3 sm:grid-cols-2">
            {list.map((s) => {
              const n = products.filter((p) => p.seller === s.slug).length;
              return (
                <li key={s.slug}>
                  <Link href={`/brand/${s.slug}`} className="flex items-center gap-4 rounded-xl border border-gs-border p-4 hover:border-gs-pink">
                    <BrandLogo s={s} />
                    <div className="flex-1">
                      <p className="text-[15px] font-semibold">{s.name}</p>
                      <p className="text-[12px] text-gs-muted">{s.city} · {n} {n === 1 ? "product" : "products"}</p>
                    </div>
                    <ChevronRight className="h-5 w-5 text-gs-muted" />
                  </Link>
                </li>
              );
            })}
          </ul>
        )}
      </div>
    </Page>
  );
}

function BrandLogo({ s, big = false }: { s: Seller; big?: boolean }) {
  return (
    <span className={`grid shrink-0 place-items-center rounded-full bg-gs-blush font-semibold text-gs-ink ${big ? "h-20 w-20 text-[30px]" : "h-12 w-12 text-[20px]"}`}>
      {s.name[0]}
    </span>
  );
}

export function BrandProfile({ slug }: { slug: string }) {
  const s = sellerBySlug(slug);
  if (!s) return <Page search={false}><EmptyState title="Shop not found" text="This shop may have moved." action="See all brands" href="/brand" /></Page>;
  const list = products.filter((p) => p.seller === s.slug);
  return (
    <Page search={false}>
      <div className="px-4">
        <div className="flex items-center gap-4 rounded-2xl bg-gs-ivory p-5">
          <BrandLogo s={s} big />
          <div>
            <h1 className="text-[22px] font-semibold">{s.name}</h1>
            <p className="text-[13px] text-gs-muted">{s.city}</p>
            <p className="mt-1 text-[14px] text-gs-muted">{s.about}</p>
          </div>
        </div>
        <DeliveryTable slug={s.slug} />
        <h2 className="mt-6 text-[18px] font-semibold text-gs-ink">Products ({list.length})</h2>
        <div className="mt-3 grid grid-cols-2 gap-x-3 gap-y-6 sm:grid-cols-3 lg:grid-cols-4">
          {list.map((p) => <ProductCard key={p.id} p={p} />)}
        </div>
      </div>
    </Page>
  );
}

function DeliveryTable({ slug }: { slug: string }) {
  const { deliveryOf } = useShop();
  const d = deliveryOf(slug);
  if (!d) return null;
  const rows = CITIES.map((c) => [c, Object.prototype.hasOwnProperty.call(d.rates, c) ? d.rates[c] : d.otherCities] as const);
  const show = (v: number | null | undefined) => (v === null || v === undefined ? "No delivery" : v === 0 ? "Free" : money(v));
  return (
    <details className="mt-4 rounded-xl border border-gs-border">
      <summary className="flex min-h-12 cursor-pointer items-center px-4 text-[14px] font-semibold">Delivery charges by city · {d.days}</summary>
      <div className="border-t border-gs-border px-4 py-3">
        <table className="w-full text-[13px]">
          <tbody>
            {rows.map(([c, v]) => (
              <tr key={c} className="border-b border-gs-border last:border-0">
                <td className="py-1.5 text-gs-muted">{c}</td>
                <td className={`py-1.5 text-right ${v === null || v === undefined ? "text-gs-muted" : "font-semibold"}`}>{show(v)}</td>
              </tr>
            ))}
            <tr><td className="py-1.5 text-gs-muted">Other cities</td><td className="py-1.5 text-right font-semibold">{show(d.otherCities)}</td></tr>
          </tbody>
        </table>
        {d.freeFrom ? <p className="mt-2 text-[12px] text-gs-muted">Free delivery on orders over {money(d.freeFrom)} from this shop.</p> : null}
      </div>
    </details>
  );
}

// ───────────────────────── Saved ─────────────────────────
export function Saved() {
  const { ready, saved } = useShop();
  const list = products.filter((p) => saved.includes(p.id));
  return (
    <Page search={false}>
      <div className="px-4">
        <h1 className="text-[22px] font-semibold text-gs-ink">Saved</h1>
      </div>
      {!ready ? <div className="h-64" /> : list.length === 0 ? (
        <EmptyState title="Nothing saved yet" text="Tap the heart on any item to keep it here." action="Explore" href="/explore" />
      ) : (
        <div className="mt-4 grid grid-cols-2 gap-x-3 gap-y-6 px-4 sm:grid-cols-3 lg:grid-cols-4">
          {list.map((p) => <ProductCard key={p.id} p={p} />)}
        </div>
      )}
    </Page>
  );
}

// ───────────────────────── Account ─────────────────────────
export function Account() {
  const { ready, user, signIn, register, signOut, orders, address } = useShop();
  const router = useRouter();
  const next = useSearchParams().get("next");
  const [f, setF] = useState({ name: "", email: "", phone: "", password: "" });
  const mode = useSearchParams().get("mode");
  const [isNew, setIsNew] = useState(mode === "signup");
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState<Record<string, string>>({});

  if (!ready) return <Page search={false}><div className="h-64" /></Page>;

  if (!user)
    return (
      <Page search={false}>
        <div className="mx-auto max-w-md px-4">
          <h1 className="font-semibold text-[30px] text-gs-ink">Welcome to Gulsera</h1>
          <p className="mt-1 text-[14px] text-gs-muted">Sign in to see your orders and saved addresses. Use the same login as your buyer dashboard.</p>
          <form
            className="mt-6 space-y-4"
            noValidate
            onSubmit={async (e) => {
              e.preventDefault();
              const er: Record<string, string> = {};
              if (isNew && f.name.trim().length < 2) er.name = "Enter your name.";
              if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(f.email.trim())) er.email = "Enter a valid email.";
              if (f.password.length < 8) er.password = "Use at least 8 characters.";
              setErr(er);
              if (Object.keys(er).length) return;
              setBusy(true);
              try {
                if (isNew) await register({ name: f.name.trim(), email: f.email.trim(), phone: f.phone.trim() }, f.password);
                else await signIn(f.email.trim(), f.password);
                if (next?.startsWith("/") && !next.startsWith("//")) router.replace(next);
              } catch (x) {
                setErr({ form: x instanceof Error ? x.message : "Please try again." });
              }
              setBusy(false);
            }}
          >
            {isNew && <Field label="Name" autoComplete="name" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} error={err.name} />}
            <Field label="Email" type="email" autoComplete="email" value={f.email} onChange={(e) => setF({ ...f, email: e.target.value })} error={err.email} />
            <Field label="Password" type="password" autoComplete={isNew ? "new-password" : "current-password"} value={f.password} onChange={(e) => setF({ ...f, password: e.target.value })} error={err.password} />
            {isNew && <Field label="Phone (optional)" type="tel" autoComplete="tel" value={f.phone} onChange={(e) => setF({ ...f, phone: e.target.value })} />}
            {err.form && <p role="alert" className="text-[13px] text-red-700">{err.form}</p>}
            <Button type="submit" className="w-full">{busy ? "Please wait…" : isNew ? "Create account" : "Sign in"}</Button>
            <button type="button" onClick={() => { setIsNew(!isNew); setErr({}); }} className="w-full text-[13px] underline">{isNew ? "I already have an account" : "Create an account"}</button>
          </form>
          <SellerCard />
        </div>
      </Page>
    );

  return (
    <Page search={false}>
      <div className="mx-auto max-w-2xl px-4">
        <div className="flex items-center gap-4 rounded-2xl bg-gs-blush p-5">
          <span className="grid h-14 w-14 place-items-center rounded-full bg-gs-pink font-semibold text-[22px] text-white">{user.name[0]?.toUpperCase()}</span>
          <div className="min-w-0">
            <p className="text-[18px] font-semibold">Hi, {user.name.split(" ")[0]}</p>
            <p className="truncate text-[13px] text-gs-muted">{user.email}</p>
          </div>
        </div>

        <section id="orders" className="mt-6 scroll-mt-4">
          <h2 className="flex items-center gap-2 text-[17px] font-semibold"><Package className="h-5 w-5 text-gs-ink" /> My orders</h2>
          {orders.length === 0 ? (
            <p className="mt-2 text-[14px] text-gs-muted">No orders yet. <Link className="font-semibold text-gs-pink" href="/explore">Start shopping</Link></p>
          ) : (
            <ul className="mt-3 space-y-2">
              {orders.map((o) => (
                <li key={o.id}>
                  <Link href={`/order/${o.id}`} className="flex items-center gap-3 rounded-xl border border-gs-border p-3 hover:border-gs-pink">
                    <img src={o.lines[0]?.image} alt="" className="h-14 w-11 rounded-md object-cover object-top" />
                    <div className="flex-1 text-[13px]">
                      <p className="font-semibold">{o.id} · {money(o.total)}</p>
                      <p className="text-gs-muted">{new Date(o.createdAt).toLocaleDateString("en-GB", { day: "numeric", month: "short", year: "numeric" })} · {o.lines.reduce((s, l) => s + l.qty, 0)} items · {o.status}</p>
                    </div>
                    <ChevronRight className="h-5 w-5 text-gs-muted" />
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </section>

        <section className="mt-6 overflow-hidden rounded-xl border border-gs-border">
          <Row Icon={Package} title="Track orders and returns" sub="Open your buyer dashboard" href={`${DASHBOARD_URL}/buyer/orders`} />
          <Row Icon={MapPin} title="Saved address" sub={address ? `${address.line1}, ${address.city}` : "Saved when you check out"} href={`${DASHBOARD_URL}/buyer/addresses`} />
          <Row Icon={Heart} title="Saved items" sub="Your wishlist" href="/wishlist" />
          <Row Icon={Mail} title="Help & support" sub="support@gulsera.example" href="mailto:support@gulsera.example" id="support" />
          <Row Icon={Settings} title="Settings" sub="Notifications and privacy (coming soon)" />
        </section>

        <SellerCard />

        <button type="button" onClick={signOut} className="mt-6 flex min-h-12 w-full items-center justify-center gap-2 rounded-xl border border-gs-border text-[14px] font-semibold text-gs-pink">
          <LogOut className="h-4 w-4" /> Sign out
        </button>
      </div>
    </Page>
  );
}

function Row({ Icon, title, sub, href, id }: { Icon: React.ElementType; title: string; sub: string; href?: string; id?: string }) {
  const inner = (
    <>
      <Icon className="h-5 w-5 text-gs-ink" strokeWidth={1.6} />
      <span className="flex-1"><span className="block text-[14px] font-medium">{title}</span><span className="block text-[12px] text-gs-muted">{sub}</span></span>
      {href && <ChevronRight className="h-5 w-5 text-gs-muted" />}
    </>
  );
  const cls = "flex min-h-14 items-center gap-3 border-b border-gs-border px-4 py-3 last:border-0";
  return href ? <Link id={id} href={href} className={cls}>{inner}</Link> : <div id={id} className={cls}>{inner}</div>;
}

function SellerCard() {
  return (
    <section id="seller" className="mt-6 scroll-mt-4 rounded-2xl bg-gs-ivory p-5">
      <p className="font-semibold flex items-center gap-2 text-[22px] text-gs-ink"><Store className="h-5 w-5" /> Sell on Gulsera</p>
      <p className="mt-1 text-[13px] text-gs-muted">Open your shop, list your products, and receive every order by email.</p>
      <div className="mt-3 flex flex-wrap gap-2">
        <Button href="mailto:sellers@gulsera.example?subject=I%20want%20to%20sell%20on%20Gulsera" variant="outline">Become a seller</Button>
        <Button href="/seller/delivery" variant="outline">Seller: delivery charges</Button>
      </div>
    </section>
  );
}
