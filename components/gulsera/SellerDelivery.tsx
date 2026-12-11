"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { Check } from "lucide-react";
import { sellers } from "@/lib/gulsera/data";
import { CITIES, type DeliverySettings } from "@/lib/gulsera/delivery";
import { useShop } from "@/lib/gulsera/shop";
import { Page } from "./Shell";
import { Button } from "./ui";

// Seller side: each shop sets its own delivery charge for every city.
// Preview: there is no seller login yet, so you pick the shop and the
// settings are saved in this browser. With the backend this becomes
// PUT /seller/delivery for the signed-in shop.

type Row = { on: boolean; fee: string };

const toRows = (d: DeliverySettings) =>
  Object.fromEntries(
    CITIES.map((c) => {
      const listed = Object.prototype.hasOwnProperty.call(d.rates, c);
      const v = listed ? d.rates[c] : d.otherCities;
      return [c, { on: v !== null && v !== undefined, fee: v === null || v === undefined ? "" : String(v) }];
    }),
  ) as Record<string, Row>;

export default function SellerDelivery() {
  const { ready, deliveryOf, saveDelivery } = useShop();
  const [slug, setSlug] = useState(sellers[0].slug);
  const [rows, setRows] = useState<Record<string, Row>>({});
  const [other, setOther] = useState<Row>({ on: true, fee: "" });
  const [freeFrom, setFreeFrom] = useState("");
  const [days, setDays] = useState("");
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    if (!ready) return;
    const d = deliveryOf(slug);
    if (!d) return;
    setRows(toRows(d));
    setOther({ on: d.otherCities !== null, fee: d.otherCities === null ? "" : String(d.otherCities) });
    setFreeFrom(d.freeFrom ? String(d.freeFrom) : "");
    setDays(d.days);
    setSaved(false);
    setError("");
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [ready, slug]);

  const num = (v: string) => (/^\d+$/.test(v.trim()) ? Number(v.trim()) : NaN);

  const save = () => {
    const rates: Record<string, number | null> = {};
    for (const c of CITIES) {
      const r = rows[c];
      if (!r?.on) rates[c] = null;
      else {
        const n = num(r.fee);
        if (Number.isNaN(n)) return setError(`Enter a charge for ${c} (0 for free), or turn it off.`);
        rates[c] = n;
      }
    }
    const o = other.on ? num(other.fee) : null;
    if (other.on && Number.isNaN(o as number)) return setError("Enter a charge for other cities, or turn it off.");
    const ff = freeFrom.trim() ? num(freeFrom) : null;
    if (freeFrom.trim() && Number.isNaN(ff as number)) return setError("Free delivery amount must be a number.");
    if (!days.trim()) return setError("Enter your delivery time, e.g. 2–4 days.");
    saveDelivery(slug, { rates, otherCities: o, freeFrom: ff, days: days.trim() });
    setError("");
    setSaved(true);
  };

  const rowEdit = ({ label, r, set }: { label: string; r: Row; set: (r: Row) => void }) => (
    <div key={label} className="flex items-center gap-3 border-b border-gs-border py-2.5 last:border-0">
      <label className="flex min-h-10 flex-1 items-center gap-3 text-[14px]">
        <input type="checkbox" checked={r.on} onChange={(e) => { set({ ...r, on: e.target.checked }); setSaved(false); }} className="h-5 w-5 accent-[#790C36]" />
        {label}
      </label>
      {r.on ? (
        <div className="flex items-center gap-1.5">
          <span className="text-[12px] text-gs-muted">PKR</span>
          <input inputMode="numeric" value={r.fee} onChange={(e) => { set({ ...r, fee: e.target.value }); setSaved(false); }} aria-label={`Delivery charge for ${label}`} placeholder="0" className="h-10 w-24 rounded-lg border border-gs-border px-2 text-right text-[14px] outline-none focus:border-gs-burgundy" />
        </div>
      ) : (
        <span className="w-[120px] text-right text-[12px] text-gs-muted">No delivery</span>
      )}
    </div>
  );

  return (
    <Page search={false}>
      <div className="mx-auto max-w-xl px-4">
        <p className="text-[12px] font-semibold tracking-[.12em] text-gs-muted">SELLER</p>
        <h1 className="text-[22px] font-semibold text-gs-burgundy">Delivery charges</h1>
        <p className="mt-1 text-[14px] text-gs-muted">Set your own charge for each city. Customers see it in the bag and at checkout. Use 0 for free delivery; untick a city if you do not deliver there.</p>

        <label className="mt-5 block">
          <span className="mb-1.5 block text-[13px] font-medium">Shop (preview: no seller login yet)</span>
          <select value={slug} onChange={(e) => setSlug(e.target.value)} className="h-12 w-full rounded-xl border border-gs-border bg-white px-3 text-[15px] outline-none focus:border-gs-burgundy">
            {sellers.map((s) => <option key={s.slug} value={s.slug}>{s.name}</option>)}
          </select>
        </label>

        <section className="mt-5 rounded-xl border border-gs-border px-4">
          {CITIES.map((c) => rows[c] && rowEdit({ label: c, r: rows[c], set: (r) => setRows({ ...rows, [c]: r }) }))}
          {rowEdit({ label: "All other cities", r: other, set: setOther })}
        </section>

        <div className="mt-4 grid gap-4 sm:grid-cols-2">
          <label className="block">
            <span className="mb-1.5 block text-[13px] font-medium">Free delivery over (optional)</span>
            <input inputMode="numeric" value={freeFrom} onChange={(e) => { setFreeFrom(e.target.value); setSaved(false); }} placeholder="e.g. 10000" className="h-12 w-full rounded-xl border border-gs-border px-4 text-[15px] outline-none focus:border-gs-burgundy" />
          </label>
          <label className="block">
            <span className="mb-1.5 block text-[13px] font-medium">Delivery time</span>
            <input value={days} onChange={(e) => { setDays(e.target.value); setSaved(false); }} placeholder="e.g. 2–4 days" className="h-12 w-full rounded-xl border border-gs-border px-4 text-[15px] outline-none focus:border-gs-burgundy" />
          </label>
        </div>

        {error && <p className="mt-3 rounded-lg bg-red-50 px-3 py-2 text-[13px] text-red-700" role="alert">{error}</p>}
        <Button onClick={save} className="mt-5 w-full">{saved ? <><Check className="h-4 w-4" /> Saved</> : "Save delivery charges"}</Button>
        <p className="mt-2 text-center text-[11px] text-gs-muted">Preview: saved in this browser only. <Link href={`/brand/${slug}`} className="underline">See how customers see it</Link></p>
      </div>
    </Page>
  );
}
