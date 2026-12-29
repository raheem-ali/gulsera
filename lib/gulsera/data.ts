// Catalogue from the Laravel API. The arrays start empty and loadCatalogue() fills them.
import { api } from "./api";
import { CITIES } from "./delivery";
export const CURRENCY = "PKR";
export const money = (n: number) => `${CURRENCY} ${n.toLocaleString("en-US")}`;

import type { DeliverySettings } from "./delivery";

const img = (f: string) => `/gulsera/${f}`;

export type Category = { slug: string; name: string; image: string };
export type Occasion = { slug: string; name: string; icon: string };
export type Collection = { slug: string; name: string; image: string };
export type Seller = {
  slug: string;
  name: string;
  city: string;
  about: string;
  /** Orders for this shop are emailed here by the backend. */
  orderEmail: string;
  logoText: string;
  /** Set by the seller: charge per city. */
  delivery: DeliverySettings;
};
export type Product = {
  id: string;
  slug: string;
  name: string;
  price: number;
  compareAt?: number;
  images: string[];
  category: string;
  occasions: string[];
  collection?: string;
  seller: string;
  sizes: string[];
  colors: { name: string; hex: string }[];
  stock: number;
  fabric: string;
  description: string;
  newArrival?: boolean;
  createdAt: number;
};

export const categories: Category[] = [];
export const occasions: Occasion[] = [];
export const collections: Collection[] = [];
export const sellers: Seller[] = [];
export const products: Product[] = [];
export const heroSlides: { kicker: string; title: string; copy: string; image: string; href: string }[] = [];

export const campaigns: { title: string; copy: string; image: string; href: string }[] = [];

const fill = <T,>(target: T[], rows: T[]) => target.splice(0, target.length, ...rows);
const HEX: Record<string, string> = { black: "#1c1c1c", white: "#ffffff", red: "#b3202c", blue: "#4a6fa5", green: "#5f8a6b", pink: "#e7b8c0", beige: "#d9c2a3" };

export function toProduct(p: any, cats: any[] = [], cols: any[] = []): Product {
  const variants: any[] = p.variants ?? [];
  const sizes: string[] = p.sizes?.length ? p.sizes : [...new Set<string>(variants.map((v) => v.size))];
  return {
    id: String(p.id), slug: p.slug, name: p.name, price: p.price,
    compareAt: p.compare_price > p.price ? p.compare_price : undefined,
    images: p.images?.length ? p.images : [img("p1.jpg")],
    category: cats.find((c) => c.id === p.category_id)?.slug ?? "",
    collection: cols.find((c) => c.id === p.collection_id)?.slug,
    occasions: p.occasions ?? [], fabric: p.fabric ?? "",
    seller: p.seller?.slug ?? "",
    sizes: sizes.length ? sizes : ["One size"],
    colors: (p.colors ?? []).map((c: any) => typeof c === "string" ? { name: c, hex: HEX[c.toLowerCase()] ?? "#cccccc" } : c),
    stock: variants.reduce((n, v) => n + v.stock, 0),
    description: p.description ?? "",
    newArrival: !!p.new_arrival || Date.now() - Date.parse(p.created_at) < 14 * 86_400_000,
    createdAt: Date.parse(p.created_at),
  };
}

async function allProducts() {
  const rows: any[] = [];
  for (let page = 1, last = 1; page <= last; page++) {
    const r = await api(`/products?per_page=100&page=${page}`);
    rows.push(...r.data);
    last = r.last_page;
  }
  return rows;
}

export async function loadCatalogue() {
  const [home, rows, shops, cities] = await Promise.all([api("/home"), allProducts(), api<any[]>("/sellers"), api<any[]>("/cities")]);
  const item = (c: any) => ({ slug: c.slug, name: c.name, image: c.image || img("cat-eastern.jpg"), icon: c.icon || "gift" });
  fill(categories, home.categories.map(item));
  fill(occasions, home.occasions.map(item));
  fill(collections, home.collections.map(item));
  fill(CITIES, cities.map((c) => c.name));
  fill(sellers, shops.map((s) => {
    const rates: Record<string, number | null> = {};
    let otherCities: number | null = null;
    for (const r of s.rates) {
      const charge = r.enabled ? r.charge ?? 0 : null;
      if (r.city === "*") otherCities = charge; else rates[r.city] = charge;
    }
    return { slug: s.slug, name: s.name, city: s.city ?? "", about: s.about ?? "", orderEmail: "", logoText: s.logo_text ?? s.name, delivery: { rates, otherCities, days: s.delivery_days || "Shop confirms timing" } };
  }));
  fill(campaigns, home.campaigns.map((c: any) => ({ title: c.name, copy: c.discount ?? "", image: c.image || img("camp-festive.jpg"), href: c.link || "/explore" })));
  fill(products, rows.map((p) => toProduct(p, home.categories, home.collections)));
  const slides = home.slides.map((s: any) => ({ kicker: s.eyebrow ?? "", title: s.title, copy: s.subtitle ?? "", image: s.image || img("hero-lawn.jpg"), href: s.link || "/explore" }));
  fill(heroSlides, slides.length ? slides : [{ kicker: "", title: "Gulsera", copy: "Fashion from independent boutiques.", image: img("hero-lawn.jpg"), href: "/explore" }]);
}

export const productBySlug = (slug: string) => products.find((p) => p.slug === slug);
export const sellerBySlug = (slug: string) => sellers.find((s) => s.slug === slug);
export const categoryBySlug = (slug: string) => categories.find((c) => c.slug === slug);
