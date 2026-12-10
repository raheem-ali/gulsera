"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import { Lock, Mail, Minus, Plus, Trash2 } from "lucide-react";
import { money, sellerBySlug } from "@/lib/gulsera/data";
import { productById, useShop, type Address, type OrderLine } from "@/lib/gulsera/shop";
import { DELIVERY_FEES, FREE_DELIVERY_FROM, ORDERS_LIVE, OrderError, groupBySeller, placeOrder } from "@/lib/gulsera/orders";
import { Page } from "./Shell";
import { Button, EmptyState, Field } from "./ui";

function useLines(): OrderLine[] {
  const { bag } = useShop();
  return useMemo(
    () =>
      bag.flatMap((l) => {
        const p = productById(l.productId);
        return p ? [{ ...l, name: p.name, price: p.price, image: p.images[0], seller: p.seller }] : [];
      }),
    [bag],
  );
}

const fee = (subtotal: number, d: "standard" | "express") => (d === "standard" && subtotal >= FREE_DELIVERY_FROM ? 0 : DELIVERY_FEES[d]);

function Totals({ subtotal, delivery }: { subtotal: number; delivery: number }) {
  return (
    <dl className="space-y-2 text-[14px]">
      <div className="flex justify-between"><dt className="text-gs-muted">Subtotal</dt><dd>{money(subtotal)}</dd></div>
      <div className="flex justify-between"><dt className="text-gs-muted">Delivery</dt><dd>{delivery === 0 ? "Free" : money(delivery)}</dd></div>
      <div className="flex justify-between border-t border-gs-border pt-2 text-[16px] font-bold"><dt>Total</dt><dd className="text-gs-burgundy">{money(subtotal + delivery)}</dd></div>
    </dl>
  );
}

// ───────────────────────── Bag ─────────────────────────
export function Bag() {
  const { ready, bag, setQty, removeLine } = useShop();
  const lines = useLines();
  const groups = groupBySeller(lines);
  const subtotal = lines.reduce((s, l) => s + l.price * l.qty, 0);

  if (!ready) return <Page search={false}><div className="h-64" /></Page>;
  if (lines.length === 0)
    return (
      <Page search={false}>
        <EmptyState title="Your bag is empty" text="Find something you love and add it to your bag." action="Explore" href="/explore" />
      </Page>
    );

  return (
    <Page search={false}>
      <div className="px-4 md:grid md:grid-cols-[1fr_340px] md:gap-8">
        <div>
          <h1 className="text-[22px] font-semibold text-gs-burgundy">Your Bag <span className="text-[15px] font-normal text-gs-muted">({lines.reduce((s, l) => s + l.qty, 0)} items)</span></h1>
          {groups.map((g) => (
            <section key={g.seller.slug} className="mt-4 rounded-xl border border-gs-border">
              <p className="border-b border-gs-border px-4 py-2.5 text-[13px] font-semibold">Sold by <Link className="text-gs-burgundy" href={`/brand/${g.seller.slug}`}>{g.seller.name}</Link></p>
              <ul>
                {g.items.map((l) => {
                  const i = bag.findIndex((b) => b.productId === l.productId && b.size === l.size && b.color === l.color);
                  const slug = productById(l.productId)?.slug;
                  return (
                    <li key={`${l.productId}-${l.size}-${l.color}`} className="flex gap-3 border-b border-gs-border p-4 last:border-0">
                      <Link href={`/product/${slug}`} className="h-28 w-[84px] shrink-0 overflow-hidden rounded-lg bg-gs-ivory">
                        <img src={l.image} alt="" className="h-full w-full object-cover object-top" />
                      </Link>
                      <div className="flex min-w-0 flex-1 flex-col">
                        <Link href={`/product/${slug}`} className="line-clamp-2 text-[14px]">{l.name}</Link>
                        <p className="text-[12px] text-gs-muted">{l.color} · Size {l.size}</p>
                        <p className="mt-1 text-[15px] font-bold text-gs-burgundy">{money(l.price * l.qty)}</p>
                        <div className="mt-auto flex items-center gap-2">
                          <div className="flex items-center rounded-lg border border-gs-border">
                            <button type="button" aria-label="Less" onClick={() => setQty(i, l.qty - 1)} disabled={l.qty <= 1} className="grid h-10 w-10 place-items-center disabled:opacity-30"><Minus className="h-4 w-4" /></button>
                            <span className="w-6 text-center text-[14px]" aria-label="Quantity">{l.qty}</span>
                            <button type="button" aria-label="More" onClick={() => setQty(i, l.qty + 1)} disabled={l.qty >= 10} className="grid h-10 w-10 place-items-center disabled:opacity-30"><Plus className="h-4 w-4" /></button>
                          </div>
                          <button type="button" onClick={() => removeLine(i)} aria-label={`Remove ${l.name}`} className="ml-auto grid h-10 w-10 place-items-center text-gs-muted hover:text-red-600"><Trash2 className="h-4 w-4" /></button>
                        </div>
                      </div>
                    </li>
                  );
                })}
              </ul>
            </section>
          ))}
        </div>
        <aside className="mt-6 md:mt-12">
          <div className="rounded-xl bg-gs-ivory p-4">
            <Totals subtotal={subtotal} delivery={fee(subtotal, "standard")} />
            {subtotal < FREE_DELIVERY_FROM && <p className="mt-2 text-[12px] text-gs-muted">Add {money(FREE_DELIVERY_FROM - subtotal)} more for free delivery.</p>}
            <Button href="/checkout" className="mt-4 w-full">Checkout</Button>
          </div>
        </aside>
      </div>
    </Page>
  );
}

// ───────────────────────── Checkout ─────────────────────────
const emailRe = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const phoneRe = /^\+?[0-9\s-]{9,16}$/;

export function Checkout() {
  const router = useRouter();
  const { ready, user, address, saveAddress, addOrder, clearBag } = useShop();
  const lines = useLines();
  const groups = groupBySeller(lines);
  const [a, setA] = useState<Address>(() => ({ name: "", phone: "", email: "", line1: "", area: "", city: "Dubai" }));
  const [loaded, setLoaded] = useState(false);
  const [delivery, setDelivery] = useState<"standard" | "express">("standard");
  const [payment, setPayment] = useState<"cod" | "card_on_delivery">("cod");
  const [notes, setNotes] = useState("");
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);
  const [formError, setFormError] = useState("");

  // Fill from the saved address or the signed-in user once.
  if (ready && !loaded) {
    setLoaded(true);
    setA((x) => ({ ...x, ...(address ?? {}), name: address?.name || user?.name || "", email: address?.email || user?.email || "", phone: address?.phone || user?.phone || "" }));
  }

  const subtotal = lines.reduce((s, l) => s + l.price * l.qty, 0);
  const deliveryFee = fee(subtotal, delivery);

  if (ready && lines.length === 0)
    return (
      <Page search={false}>
        <EmptyState title="Your bag is empty" text="Add items to your bag before checking out." action="Explore" href="/explore" />
      </Page>
    );

  const up = (k: keyof Address) => (e: React.ChangeEvent<HTMLInputElement>) => {
    setA({ ...a, [k]: e.target.value });
    if (errors[k]) setErrors({ ...errors, [k]: "" });
  };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    const er: Record<string, string> = {};
    if (a.name.trim().length < 2) er.name = "Enter your full name.";
    if (!phoneRe.test(a.phone.trim())) er.phone = "Enter a valid phone number.";
    if (!emailRe.test(a.email.trim())) er.email = "Enter a valid email. Your order confirmation is sent here.";
    if (a.line1.trim().length < 4) er.line1 = "Enter your building / street.";
    if (!a.city.trim()) er.city = "Enter your city.";
    setErrors(er);
    if (Object.keys(er).length) {
      setFormError("Please check the highlighted fields.");
      return;
    }
    setBusy(true);
    setFormError("");
    try {
      const clean = Object.fromEntries(Object.entries(a).map(([k, v]) => [k, v.trim()])) as Address;
      const order = await placeOrder({ lines, address: clean, delivery, payment, notes: notes.trim(), subtotal, deliveryFee, total: subtotal + deliveryFee });
      saveAddress(clean);
      addOrder(order);
      clearBag();
      router.replace(`/order/${order.id}`);
    } catch (err) {
      const oe = err instanceof OrderError ? err : new OrderError("Your order could not be placed. Please try again.");
      setErrors(oe.fieldErrors);
      setFormError(oe.message);
      setBusy(false);
    }
  };

  const Option = ({ on, onClick, title, sub }: { on: boolean; onClick: () => void; title: string; sub: string }) => (
    <button type="button" onClick={onClick} aria-pressed={on} className={`flex w-full items-center gap-3 rounded-xl border p-4 text-left ${on ? "border-gs-burgundy bg-gs-blush" : "border-gs-border"}`}>
      <span className={`grid h-5 w-5 shrink-0 place-items-center rounded-full border-2 ${on ? "border-gs-burgundy" : "border-gs-rose"}`}>{on && <span className="h-2.5 w-2.5 rounded-full bg-gs-burgundy" />}</span>
      <span><span className="block text-[14px] font-semibold">{title}</span><span className="block text-[12px] text-gs-muted">{sub}</span></span>
    </button>
  );

  return (
    <Page search={false}>
      <form onSubmit={submit} noValidate className="px-4 md:grid md:grid-cols-[1fr_360px] md:gap-8">
        <div className="space-y-7">
          <h1 className="text-[22px] font-semibold text-gs-burgundy">Checkout</h1>
          {!user && (
            <p className="rounded-xl bg-gs-ivory px-4 py-3 text-[13px] text-gs-muted">
              Checking out as a guest. <Link href="/account?next=/checkout" className="font-semibold text-gs-burgundy underline">Sign in</Link> to keep your orders in one place.
            </p>
          )}
          <section className="space-y-4">
            <h2 className="text-[16px] font-semibold">Contact &amp; delivery address</h2>
            <Field label="Full name" autoComplete="name" value={a.name} onChange={up("name")} error={errors.name} />
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label="Phone" type="tel" autoComplete="tel" value={a.phone} onChange={up("phone")} error={errors.phone} placeholder="+971 5x xxx xxxx" />
              <Field label="Email" type="email" autoComplete="email" value={a.email} onChange={up("email")} error={errors.email} />
            </div>
            <Field label="Building / street" autoComplete="address-line1" value={a.line1} onChange={up("line1")} error={errors.line1} />
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label="Area (optional)" autoComplete="address-line2" value={a.area} onChange={up("area")} />
              <Field label="City" autoComplete="address-level2" value={a.city} onChange={up("city")} error={errors.city} />
            </div>
          </section>
          <section className="space-y-3">
            <h2 className="text-[16px] font-semibold">Delivery</h2>
            <Option on={delivery === "standard"} onClick={() => setDelivery("standard")} title={`Standard · ${fee(subtotal, "standard") === 0 ? "Free" : money(DELIVERY_FEES.standard)}`} sub={`2–4 working days. Free over ${money(FREE_DELIVERY_FROM)}.`} />
            <Option on={delivery === "express"} onClick={() => setDelivery("express")} title={`Express · ${money(DELIVERY_FEES.express)}`} sub="1–2 working days." />
          </section>
          <section className="space-y-3">
            <h2 className="text-[16px] font-semibold">Payment</h2>
            <Option on={payment === "cod"} onClick={() => setPayment("cod")} title="Cash on delivery" sub="Pay when your order arrives." />
            <Option on={payment === "card_on_delivery"} onClick={() => setPayment("card_on_delivery")} title="Card on delivery" sub="Pay by card to the courier." />
          </section>
          <label className="block">
            <span className="mb-1.5 block text-[13px] font-medium">Note for the seller (optional)</span>
            <textarea value={notes} onChange={(e) => setNotes(e.target.value)} rows={3} maxLength={500} className="w-full rounded-xl border border-gs-border p-3 text-[14px] outline-none focus:border-gs-burgundy" />
          </label>
        </div>

        <aside className="mt-8 md:mt-12">
          <div className="sticky top-4 rounded-xl bg-gs-ivory p-4">
            <h2 className="text-[16px] font-semibold">Order summary</h2>
            {groups.map((g) => (
              <div key={g.seller.slug} className="mt-3 border-b border-gs-border pb-3">
                <p className="text-[12px] font-semibold text-gs-muted">{g.seller.name}</p>
                {g.items.map((l) => (
                  <div key={`${l.productId}-${l.size}-${l.color}`} className="mt-2 flex gap-3">
                    <img src={l.image} alt="" className="h-14 w-11 rounded-md object-cover object-top" />
                    <div className="flex-1 text-[13px]">
                      <p className="line-clamp-1">{l.name}</p>
                      <p className="text-gs-muted">{l.size} · {l.color} · ×{l.qty}</p>
                    </div>
                    <p className="text-[13px] font-semibold">{money(l.price * l.qty)}</p>
                  </div>
                ))}
              </div>
            ))}
            <div className="mt-3"><Totals subtotal={subtotal} delivery={deliveryFee} /></div>
            <p className="mt-3 flex gap-2 text-[12px] text-gs-muted">
              <Mail className="mt-0.5 h-4 w-4 shrink-0" />
              {groups.length > 1 ? `Your order goes by email to ${groups.length} shops.` : `Your order goes by email to ${groups[0]?.seller.name ?? "the shop"}.`} You get a copy by email.
            </p>
            {formError && <p className="mt-3 rounded-lg bg-red-50 px-3 py-2 text-[13px] text-red-700" role="alert">{formError}</p>}
            <Button type="submit" disabled={busy || !ready} className="mt-4 w-full">
              <Lock className="h-4 w-4" /> {busy ? "Placing order…" : `Place order · ${money(subtotal + deliveryFee)}`}
            </Button>
            {!ORDERS_LIVE && <p className="mt-2 text-center text-[11px] text-gs-muted">Preview: no email is sent yet. The order is saved in this browser.</p>}
          </div>
        </aside>
      </form>
    </Page>
  );
}

// ───────────────────────── Order placed ─────────────────────────
export function OrderPlaced({ id }: { id: string }) {
  const { ready, orders } = useShop();
  const o = orders.find((x) => x.id === id);
  if (!ready) return <Page search={false}><div className="h-64" /></Page>;
  if (!o) return <Page search={false}><EmptyState title="Order not found" text="This order is not saved in this browser." action="Go home" href="/" /></Page>;
  const groups = groupBySeller(o.lines);
  return (
    <Page search={false}>
      <div className="mx-auto max-w-xl px-4 text-center">
        <div className="mx-auto mt-6 grid h-20 w-20 place-items-center rounded-full bg-gs-blush text-gs-burgundy"><Mail className="h-9 w-9" strokeWidth={1.5} /></div>
        <h1 className="mt-4 font-serif text-[32px] text-gs-burgundy">Order placed</h1>
        <p className="mt-1 text-[14px] text-gs-muted">Order <span className="font-semibold text-gs-ink">{o.id}</span> · {money(o.total)} · {o.payment === "cod" ? "Cash on delivery" : "Card on delivery"}</p>
        <div className="mt-6 space-y-3 text-left">
          {groups.map((g) => (
            <div key={g.seller.slug} className="rounded-xl border border-gs-border p-4">
              <p className="flex items-center gap-2 text-[14px] font-semibold"><Mail className="h-4 w-4 text-gs-burgundy" /> Sent to {g.seller.name} by email</p>
              <p className="mt-1 text-[13px] text-gs-muted">{g.items.map((l) => `${l.name} (${l.size}) ×${l.qty}`).join(", ")}</p>
              <p className="mt-1 text-[12px] text-gs-muted">The shop will confirm your order and arrange delivery.</p>
            </div>
          ))}
        </div>
        <p className="mt-4 text-[13px] text-gs-muted">{ORDERS_LIVE ? "A copy has been sent to" : "A copy will be sent to"} <span className="text-gs-ink">{o.address.email}</span>.</p>
        {!ORDERS_LIVE && <p className="mt-1 text-[11px] text-gs-muted">Preview: the server is not connected yet, so no email was actually sent.</p>}
        <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:justify-center">
          <Button href="/account#orders" variant="outline">View my orders</Button>
          <Button href="/explore">Continue shopping</Button>
        </div>
      </div>
    </Page>
  );
}

export const sellerName = (slug: string) => sellerBySlug(slug)?.name ?? slug;
