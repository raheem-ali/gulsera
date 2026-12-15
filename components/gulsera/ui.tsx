"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowRight, Heart, ShoppingBag, Star } from "lucide-react";
import { money, sellerBySlug, type Product } from "@/lib/gulsera/data";
import { useShop } from "@/lib/gulsera/shop";

export function SectionHeader({ title, href, label = "View All" }: { title: string; href?: string; label?: string }) {
  return (
    <div className="mb-3 flex items-end justify-between px-4">
      <h2 className="text-[20px] font-semibold text-gs-ink md:text-[22px]">{title}</h2>
      {href && (
        <Link href={href} className="flex items-center gap-1 text-[13px] font-medium text-gs-pink">
          {label} <ArrowRight className="h-4 w-4" />
        </Link>
      )}
    </div>
  );
}

export function SaveButton({ id, className = "" }: { id: string; className?: string }) {
  const { isSaved, toggleSaved } = useShop();
  const on = isSaved(id);
  return (
    <button
      type="button"
      aria-label={on ? "Remove from saved" : "Save item"}
      aria-pressed={on}
      onClick={(e) => {
        e.preventDefault();
        e.stopPropagation();
        toggleSaved(id);
      }}
      className={`grid h-11 w-11 place-items-center text-gs-pink ${className}`}
    >
      <Heart className="h-[22px] w-[22px]" strokeWidth={1.7} fill={on ? "currentColor" : "none"} />
    </button>
  );
}

const hash = (id: string) => [...id].reduce((a, c) => a * 31 + c.charCodeAt(0), 7);
export const ratingOf = (id: string) => ({ r: 4 + (hash(id) % 10) / 10, n: 12 + (hash(id) % 240) });

export function Stars({ r, n }: { r: number; n?: number }) {
  return (
    <span className="flex items-center gap-1 text-[12px] text-gs-muted">
      <Star className="h-3.5 w-3.5 fill-gs-ink text-gs-ink" />
      <span className="font-medium text-gs-ink">{r.toFixed(1)}</span>
      {n !== undefined && <span>({n})</span>}
    </span>
  );
}

export function ProductCard({ p, rail = false }: { p: Product; rail?: boolean }) {
  const seller = sellerBySlug(p.seller);
  const { addToBag } = useShop();
  const router = useRouter();
  /** Quick add from a card uses the first size and colour; the product page lets the buyer choose. */
  const quick = { productId: p.id, size: p.sizes[0], color: p.colors[0]?.name ?? "", qty: 1 };
  const { r, n } = ratingOf(p.id);
  const off = p.compareAt ? Math.round((1 - p.price / p.compareAt) * 100) : 0;
  return (
    <div className={`group relative flex flex-col overflow-hidden rounded-xl border border-gs-border bg-white transition hover:border-gs-pink hover:shadow-lg ${rail ? "w-[42vw] max-w-[200px] shrink-0 md:w-[176px]" : ""}`}>
      <Link href={`/product/${p.slug}`} className="block">
        <div className="relative aspect-[4/5] overflow-hidden bg-gs-ivory">
          <img src={p.images[0]} alt={p.name} loading="lazy" className="h-full w-full object-cover object-top transition duration-500 group-hover:scale-[1.04]" />
          {off > 0 && p.stock > 0 && <span className="absolute left-2 top-2 rounded bg-gs-pink px-1.5 py-0.5 text-[11px] font-bold text-white">-{off}%</span>}
          {p.newArrival && <span className="absolute bottom-2 left-2 rounded bg-white/95 px-1.5 py-0.5 text-[10px] font-semibold text-gs-ink">NEW</span>}
          {p.stock === 0 && <span className="absolute inset-x-0 bottom-0 bg-red-600/90 py-1 text-center text-[11px] font-semibold text-white">Sold out</span>}
        </div>
        <div className="space-y-1 px-2.5 pt-2">
          <p className="line-clamp-2 min-h-[2.5rem] text-[13.5px] leading-snug text-gs-ink">{p.name}</p>
          <p className="flex items-baseline gap-1.5">
            <span className="text-[16px] font-bold text-gs-pink">{money(p.price)}</span>
            {p.compareAt && <span className="text-[11.5px] text-gs-muted line-through">{money(p.compareAt)}</span>}
          </p>
          <Stars r={r} n={n} />
          {seller && <p className="truncate text-[11.5px] text-gs-muted">Sold by <span className="font-medium text-gs-ink">{seller.name}</span> · {seller.city}</p>}
        </div>
      </Link>
      <SaveButton id={p.id} className="absolute right-0 top-0 rounded-bl-xl bg-white/80" />
      <div className="mt-auto space-y-1.5 p-2.5">
        {p.stock === 0 ? (
          <span className="flex h-9 w-full items-center justify-center rounded-lg bg-red-600/90 text-[13px] font-semibold text-white">Sold out</span>
        ) : (
          <>
            <button type="button" onClick={() => addToBag(quick)} className="flex h-9 w-full items-center justify-center gap-1.5 rounded-lg bg-gs-pink text-[13px] font-semibold text-white transition hover:bg-gs-pinkHover">
              <ShoppingBag className="h-4 w-4" /> Add to Bag
            </button>
            <button type="button" onClick={() => { addToBag(quick); router.push("/cart"); }} className="flex h-9 w-full items-center justify-center rounded-lg border border-gs-ink bg-white text-[13px] font-semibold text-gs-ink transition hover:bg-gs-ivory">
              Buy now
            </button>
          </>
        )}
      </div>
    </div>
  );
}

export function Button({
  children,
  onClick,
  type = "button",
  variant = "solid",
  disabled,
  className = "",
  href,
}: {
  children: React.ReactNode;
  onClick?: () => void;
  type?: "button" | "submit";
  variant?: "solid" | "outline";
  disabled?: boolean;
  className?: string;
  href?: string;
}) {
  const cls = `inline-flex min-h-12 items-center justify-center gap-2 rounded-xl px-5 text-[15px] font-semibold transition disabled:opacity-50 ${
    variant === "solid" ? "bg-gs-pink text-white hover:bg-gs-pinkHover active:bg-gs-pinkHover" : "border border-gs-ink bg-white text-gs-ink hover:bg-gs-ivory"
  } ${className}`;
  if (href) return <Link href={href} className={cls}>{children}</Link>;
  return (
    <button type={type} onClick={onClick} disabled={disabled} className={cls}>
      {children}
    </button>
  );
}

export function EmptyState({ title, text, action, href }: { title: string; text: string; action: string; href: string }) {
  return (
    <div className="mx-4 mt-10 rounded-2xl bg-gs-blush px-6 py-12 text-center">
      <p className="font-semibold text-[26px] text-gs-ink">{title}</p>
      <p className="mx-auto mt-2 max-w-sm text-[14px] text-gs-muted">{text}</p>
      <Button href={href} className="mt-6">{action} <ArrowRight className="h-4 w-4" /></Button>
    </div>
  );
}

export function Field({
  label,
  error,
  ...rest
}: { label: string; error?: string } & React.InputHTMLAttributes<HTMLInputElement>) {
  return (
    <label className="block">
      <span className="mb-1.5 block text-[13px] font-medium text-gs-ink">{label}</span>
      <input
        {...rest}
        aria-invalid={!!error}
        className={`h-12 w-full rounded-xl border bg-white px-4 text-[15px] outline-none focus:border-gs-ink ${error ? "border-red-500" : "border-gs-border"}`}
      />
      {error && <span className="mt-1 block text-[12px] text-red-600">{error}</span>}
    </label>
  );
}
