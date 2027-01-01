// Catalogue from the Laravel API. The arrays start empty and loadCatalogue() fills them.
import { api } from "./api";
import { CITIES } from "./delivery";
export const CURRENCY = "PKR";
export const money = (n: number) => `${CURRENCY} ${n.toLocaleString("en-US")}`;

import type { DeliverySettings } from "./delivery";

const img = (f: string) => `/gulsera/${f}`;

export type SubCategory = { slug: string; name: string; image?: string };
export type Category = { slug: string; name: string; image: string; subs: SubCategory[] };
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
  /** Sub-category slug (see categories[].subs). Empty when the API has none. */
  sub: string;
  /** Every [category, sub] the product is listed in. The first is the main one. */
  listings: [string, string][];
  stitched: "Stitched" | "Unstitched";
  pieces: number;
  season: string;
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

const slugify = (s: string) => s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
const sub = (name: string, slug = slugify(name)): SubCategory => ({ slug, name });

/** Sub-categories from the client sheet (Ecom Categories, Gulsera tab), keyed by category slug.
 *  Used when the API sends a category without its own children. */
export const SHEET_SUBS: Record<string, SubCategory[]> = {
  unstitched: [sub("1 Piece", "unstitched-1-piece"), sub("2 Piece", "unstitched-2-piece"), sub("3 Piece", "unstitched-3-piece")],
  "ready-to-wear": [sub("Kurtis"), sub("Pret"), sub("2 Piece", "rtw-2-piece"), sub("3 Piece", "rtw-3-piece")],
  "luxury-pret": [sub("Embroidered"), sub("Luxury Collections"), sub("Designer Wear")],
  "formal-wear": [sub("Party Wear"), sub("Wedding Wear"), sub("Evening Wear")],
  "bridal-wear": [sub("Bridal Dresses"), sub("Mehndi"), sub("Barat"), sub("Walima")],
  "western-wear": [sub("Tops"), sub("Shirts", "western-shirts"), sub("Dresses"), sub("Jeans"), sub("Trousers")],
  "modest-wear": [sub("Abayas"), sub("Hijabs"), sub("Scarves"), sub("Kaftans")],
  "plus-size": [sub("Eastern Wear", "plus-eastern"), sub("Western Wear", "plus-western"), sub("Formal Wear", "plus-formal")],
  "winter-wear": [sub("Shawls"), sub("Sweaters"), sub("Jackets"), sub("Cardigans")],
  activewear: [sub("Gym Wear"), sub("Leggings"), sub("Tracksuits")],
  sleepwear: [sub("Nightwear"), sub("Pajamas"), sub("Lounge Wear")],
  footwear: [sub("Heels"), sub("Flats"), sub("Sandals"), sub("Khussa")],
  jewellery: [sub("Earrings"), sub("Rings"), sub("Necklaces"), sub("Bangles")],
  bags: [sub("Handbags"), sub("Clutches"), sub("Crossbody Bags")],
  accessories: [sub("Sunglasses"), sub("Watches"), sub("Hair Accessories"), sub("Belts")],
};

/** Main menu from the sheet, in order. Items show only when the API has that category. Sale is a dynamic view. */
export const mainNav: { label: string; href: string; cat?: string }[] = [
  { label: "Unstitched", href: "/explore?category=unstitched", cat: "unstitched" },
  { label: "Ready to Wear", href: "/explore?category=ready-to-wear", cat: "ready-to-wear" },
  { label: "Luxury Pret", href: "/explore?category=luxury-pret", cat: "luxury-pret" },
  { label: "Formal Wear", href: "/explore?category=formal-wear", cat: "formal-wear" },
  { label: "Western Wear", href: "/explore?category=western-wear", cat: "western-wear" },
  { label: "Modest Wear", href: "/explore?category=modest-wear", cat: "modest-wear" },
  { label: "Accessories", href: "/explore?category=accessories", cat: "accessories" },
  { label: "Sale", href: "/explore?sort=deals" },
];
export const SEASONS = ["Summer", "Winter", "All season"];

/** Menu to show: sheet items the API has, else the API's own categories. Sale always last. */
export function menuItems() {
  const sheet = mainNav.filter((n) => n.cat && categories.some((c) => c.slug === n.cat));
  const items = sheet.length ? sheet : categories.slice(0, 7).map((c) => ({ label: c.name, href: `/explore?category=${c.slug}`, cat: c.slug }));
  return [...items, mainNav[mainNav.length - 1]];
}

export const inCategory = (p: Product, cat: string, s?: string) => p.listings.some(([c, x]) => c === cat && (!s || x === s));
export const subName = (slug: string) => {
  for (const c of categories) { const x = c.subs.find((y) => y.slug === slug); if (x) return x.name; }
  for (const list of Object.values(SHEET_SUBS)) { const x = list.find((y) => y.slug === slug); if (x) return x.name; }
  return undefined;
};

const seasonOf = (category: string, fabric: string) => (category === "winter-wear" ? "Winter" : /lawn|linen|cotton/i.test(fabric) ? "Summer" : "All season");

export function toProduct(p: any, cats: any[] = [], cols: any[] = [], subs: any[] = []): Product {
  const variants: any[] = p.variants ?? [];
  const sizes: string[] = p.sizes?.length ? p.sizes : [...new Set<string>(variants.map((v) => v.size))];
  const category: string = cats.find((c) => c.id === p.category_id)?.slug ?? "";
  const subSlug: string = p.sub_category?.slug ?? p.subcategory?.slug ?? p.sub_category_slug ?? subs.find((x) => x.id === p.subcategory_id)?.slug ?? "";
  return {
    id: String(p.id), slug: p.slug, name: p.name, price: p.price,
    compareAt: p.compare_price > p.price ? p.compare_price : undefined,
    images: p.images?.length ? p.images : [img("p1.jpg")],
    category,
    sub: subSlug,
    listings: [[category, subSlug]],
    stitched: p.stitched === "Unstitched" || p.stitched === false || category === "unstitched" ? "Unstitched" : "Stitched",
    pieces: Number(p.pieces) || 1,
    season: p.season || seasonOf(category, p.fabric ?? ""),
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

/** Category and sub-category pictures from the client's Canva set, in public/gulsera/cat/<slug>.webp. */
const CAT_FILES = new Set("lawn ready-to-wear bridal-wear formal-wear western-wear modest-wear plus-size winter-wear activewear sleepwear footwear jewellery bags accessories unstitched-1-piece unstitched-2-piece unstitched-3-piece ready-to-wear-kurtis ready-to-wear-pret ready-to-wear-2-piece ready-to-wear-3-piece luxury-pret-embroidered luxury-pret-luxury-collections luxury-pret-designer-wear formal-wear-party-wear formal-wear-wedding-wear formal-wear-evening-wear bridal-wear-bridal-dresses bridal-wear-mehndi bridal-wear-barat bridal-wear-walima western-wear-tops western-wear-shirts western-wear-dresses western-wear-jeans western-wear-trousers modest-wear-abayas modest-wear-hijabs modest-wear-scarves modest-wear-kaftans plus-size-eastern-wear plus-size-western-wear plus-size-formal-wear winter-wear-shawls winter-wear-sweaters winter-wear-jackets activewear-gym-wear activewear-leggings activewear-tracksuits sleepwear-nightwear sleepwear-pajamas sleepwear-lounge-wear footwear-heels footwear-flats footwear-sandals footwear-khussa jewellery-earrings jewellery-rings jewellery-necklaces jewellery-bangles bags-handbags bags-clutches bags-crossbody-bags accessories-sunglasses accessories-watches accessories-hair-accessories accessories-belts".split(" "));
/** Older categories that share a picture with a newer one. */
const CAT_ALIAS: Record<string, string> = { unstitched: "unstitched-3-piece", formal: "formal-wear", kurtis: "ready-to-wear-kurtis", "luxury-pret": "luxury-pret-embroidered", bridal: "bridal-wear" };
export const catPic = (slug: string) => { const f = CAT_FILES.has(slug) ? slug : CAT_ALIAS[slug]; return f ? `/gulsera/cat/${f}.webp` : ""; };

export async function loadCatalogue() {
  const [home, rows, shops, cities] = await Promise.all([api("/home"), allProducts(), api<any[]>("/sellers"), api<any[]>("/cities")]);
  const item = (c: any) => ({ slug: c.slug, name: c.name, image: c.image || img("cat-eastern.jpg"), icon: c.icon || "gift" });
  const apiSubs: any[] = home.subcategories ?? [];
  const children = (c: any): SubCategory[] => (c.children ?? c.subcategories ?? apiSubs.filter((x) => x.parent_id === c.id)).map((x: any) => ({ slug: x.slug, name: x.name, image: x.image || catPic(x.slug) }));
  fill(categories, home.categories.map((c: any) => { const own = children(c); return { ...item(c), image: c.image || catPic(c.slug) || img("cat-eastern.jpg"), subs: (own.length ? own : SHEET_SUBS[c.slug] ?? []).map((x) => ({ ...x, image: x.image || catPic(x.slug) })) }; }));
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
  fill(products, rows.map((p) => toProduct(p, home.categories, home.collections, apiSubs)));
  const slides = home.slides.map((s: any) => ({ kicker: s.eyebrow ?? "", title: s.title, copy: s.subtitle ?? "", image: s.image || img("hero-lawn.jpg"), href: s.link || "/explore" }));
  fill(heroSlides, slides.length ? slides : [{ kicker: "", title: "Gulsera", copy: "Fashion from independent boutiques.", image: img("hero-lawn.jpg"), href: "/explore" }]);
}

/** Category picture from the API, else the Canva set, else the first product photo in it, else "" (show a letter tile). */
export const categoryCover = (c: Category) => (c.image && c.image !== img("cat-eastern.jpg") ? c.image : products.find((p) => inCategory(p, c.slug))?.images[0] ?? "");

export const productBySlug = (slug: string) => products.find((p) => p.slug === slug);
export const sellerBySlug = (slug: string) => sellers.find((s) => s.slug === slug);
export const categoryBySlug = (slug: string) => categories.find((c) => c.slug === slug);
