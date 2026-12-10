"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useState } from "react";
import { Heart, Home, LayoutGrid, Search, ShoppingBag, Store, User } from "lucide-react";
import { useShop } from "@/lib/gulsera/shop";

export const NAV = [
  { href: "/", label: "Home", Icon: Home },
  { href: "/explore", label: "Explore", Icon: LayoutGrid },
  { href: "/brand", label: "Brands", Icon: Store },
  { href: "/wishlist", label: "Saved", Icon: Heart },
  { href: "/account", label: "Account", Icon: User },
];

const isActive = (path: string, href: string) => (href === "/" ? path === "/" : path.startsWith(href));

export function Wordmark({ className = "h-9" }: { className?: string }) {
  // Stand-in taken from the approved mockup. Replace with the official wordmark file.
  return <img src="/gulsera/gulsera-wordmark.png" alt="Gulsera" className={`${className} w-auto`} />;
}

export function BagButton() {
  const { bagCount } = useShop();
  return (
    <Link href="/cart" aria-label={`Shopping bag, ${bagCount} items`} className="relative grid h-11 w-11 place-items-center text-gs-burgundy">
      <ShoppingBag className="h-6 w-6" strokeWidth={1.7} />
      {bagCount > 0 && (
        <span className="absolute right-0.5 top-0.5 grid h-5 min-w-5 place-items-center rounded-full bg-gs-burgundy px-1 text-[11px] font-semibold text-white">{bagCount}</span>
      )}
    </Link>
  );
}

export function SearchBox({ initial = "", autoFocus = false }: { initial?: string; autoFocus?: boolean }) {
  const router = useRouter();
  const [q, setQ] = useState(initial);
  return (
    <form
      role="search"
      onSubmit={(e) => {
        e.preventDefault();
        router.push(q.trim() ? `/explore?q=${encodeURIComponent(q.trim())}` : "/explore");
      }}
      className="flex h-12 items-center gap-3 rounded-full border border-gs-border bg-white px-4 focus-within:border-gs-rose"
    >
      <Search className="h-5 w-5 shrink-0 text-gs-muted" strokeWidth={1.8} />
      <input
        value={q}
        autoFocus={autoFocus}
        onChange={(e) => setQ(e.target.value)}
        placeholder="Search for dresses, kurtis, co-ords and more"
        aria-label="Search products"
        className="min-w-0 flex-1 bg-transparent text-[14px] outline-none placeholder:text-gs-muted"
      />
    </form>
  );
}

export function Header({ search = true }: { search?: boolean }) {
  const path = usePathname();
  return (
    <header className="relative z-30 bg-white">
      <img src="/gulsera/floral-corner.png" alt="" aria-hidden className="pointer-events-none absolute left-0 top-0 w-28 opacity-90 md:w-40" />
      <div className="relative mx-auto max-w-6xl px-4 pb-3 pt-3 md:pb-4">
        <div className="flex items-center">
          {/* desktop nav */}
          <nav className="hidden flex-1 items-center gap-6 md:flex">
            {NAV.slice(1, 3).map((n) => (
              <Link key={n.href} href={n.href} className={`text-[13px] font-medium ${isActive(path, n.href) ? "text-gs-burgundy" : "text-gs-muted hover:text-gs-ink"}`}>
                {n.label}
              </Link>
            ))}
          </nav>
          <div className="w-[88px] md:hidden" />
          <Link href="/" className="mx-auto" aria-label="Gulsera home">
            <Wordmark className="h-9 md:h-11" />
          </Link>
          <div className="flex flex-1 items-center justify-end">
            <Link href="/account" className="mr-1 hidden text-[13px] font-medium text-gs-muted hover:text-gs-ink md:block">Account</Link>
            <Link href="/wishlist" aria-label="Saved items" className="grid h-11 w-11 place-items-center text-gs-burgundy">
              <Heart className="h-6 w-6" strokeWidth={1.7} />
            </Link>
            <BagButton />
          </div>
        </div>
        {search && (
          <div className="mt-3 md:mx-auto md:max-w-2xl">
            <SearchBox />
          </div>
        )}
      </div>
    </header>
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
            <Link key={href} href={href} aria-current={on ? "page" : undefined} className={`flex flex-col items-center justify-center gap-0.5 text-[11px] font-medium ${on ? "text-gs-burgundy" : "text-gs-muted"}`}>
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
  return (
    <footer className="mt-12 hidden border-t border-gs-border bg-gs-ivory md:block">
      <div className="mx-auto grid max-w-6xl grid-cols-4 gap-8 px-4 py-10 text-[13px] text-gs-muted">
        <div>
          <Wordmark className="h-8" />
          <p className="mt-3 leading-relaxed">Women&apos;s fashion from independent boutiques and brands.</p>
        </div>
        <div>
          <p className="mb-3 font-semibold text-gs-ink">Shop</p>
          <ul className="space-y-2">
            <li><Link href="/explore?category=kurtis">Kurtis</Link></li>
            <li><Link href="/explore?category=co-ords">Co-ords</Link></li>
            <li><Link href="/explore?category=abayas">Abayas</Link></li>
          </ul>
        </div>
        <div>
          <p className="mb-3 font-semibold text-gs-ink">Help</p>
          <ul className="space-y-2">
            <li><Link href="/account#orders">Your orders</Link></li>
            <li><Link href="/account#support">Contact support</Link></li>
          </ul>
        </div>
        <div>
          <p className="mb-3 font-semibold text-gs-ink">Sell on Gulsera</p>
          <p className="leading-relaxed">Open a shop and receive orders by email.</p>
          <Link href="/account#seller" className="mt-2 inline-block font-semibold text-gs-burgundy">Start selling →</Link>
        </div>
      </div>
    </footer>
  );
}

/** Page frame used by every Gulsera page. */
export function Page({ children, search = true, header = true }: { children: React.ReactNode; search?: boolean; header?: boolean }) {
  return (
    <div className="min-h-screen bg-white pb-24 md:pb-0">
      {header && <Header search={search} />}
      <main className="mx-auto max-w-6xl">{children}</main>
      <Footer />
      <BottomNav />
    </div>
  );
}
