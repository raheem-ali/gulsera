"use client";

import Link from "next/link";
import { ArrowRight, Heart } from "lucide-react";
import { money, sellerBySlug, type Product } from "@/lib/gulsera/data";
import { useShop } from "@/lib/gulsera/shop";

export function SectionHeader({ title, href, label = "View All" }: { title: string; href?: string; label?: string }) {
  return (
    <div className="mb-3 flex items-end justify-between px-4">
      <h2 className="text-[20px] font-semibold text-gs-burgundy md:text-[22px]">{title}</h2>
      {href && (
        <Link href={href} className="flex items-center gap-1 text-[13px] font-medium text-gs-burgundy">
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
      className={`grid h-11 w-11 place-items-center text-gs-burgundy ${className}`}
    >
      <Heart className="h-[22px] w-[22px]" strokeWidth={1.7} fill={on ? "currentColor" : "none"} />
    </button>
  );
}

export function ProductCard({ p, rail = false }: { p: Product; rail?: boolean }) {
  const seller = sellerBySlug(p.seller);
  return (
    <Link href={`/product/${p.slug}`} className={`group block ${rail ? "w-[42vw] max-w-[220px] shrink-0 md:w-[220px]" : ""}`}>
      <div className="relative aspect-[3/4] overflow-hidden rounded-xl bg-gs-ivory">
        <img src={p.images[0]} alt={p.name} loading="lazy" className="h-full w-full object-cover transition duration-500 group-hover:scale-[1.03]" />
        <SaveButton id={p.id} className="absolute right-0 top-0" />
        {p.stock === 0 && <span className="absolute bottom-2 left-2 rounded-full bg-white/90 px-2.5 py-1 text-[11px] font-medium text-gs-muted">Sold out</span>}
        {p.compareAt && p.stock > 0 && (
          <span className="absolute bottom-2 left-2 rounded-full bg-gs-burgundy px-2.5 py-1 text-[11px] font-semibold text-white">
            -{Math.round((1 - p.price / p.compareAt) * 100)}%
          </span>
        )}
      </div>
      <p className="mt-2 line-clamp-1 text-[14px] text-gs-ink">{p.name}</p>
      {!rail && seller && <p className="text-[12px] text-gs-muted">{seller.name}</p>}
      <p className="mt-0.5 flex items-baseline gap-2">
        <span className="text-[16px] font-bold text-gs-burgundy">{money(p.price)}</span>
        {p.compareAt && <span className="text-[12px] text-gs-muted line-through">{money(p.compareAt)}</span>}
      </p>
    </Link>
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
    variant === "solid" ? "bg-gs-burgundy text-white hover:bg-gs-deep active:bg-gs-deep" : "border border-gs-burgundy text-gs-burgundy hover:bg-gs-blush"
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
      <p className="font-serif text-[26px] text-gs-burgundy">{title}</p>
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
        className={`h-12 w-full rounded-xl border bg-white px-4 text-[15px] outline-none focus:border-gs-burgundy ${error ? "border-red-500" : "border-gs-border"}`}
      />
      {error && <span className="mt-1 block text-[12px] text-red-600">{error}</span>}
    </label>
  );
}
