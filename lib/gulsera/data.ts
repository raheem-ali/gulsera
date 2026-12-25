// Sample catalogue for the frontend (no backend yet).
// All products, prices and shop names are illustrative. Replace with the real
// API (products, sellers, homepage content) when the backend is ready.

export const CURRENCY = "PKR";
export const money = (n: number) => `${CURRENCY} ${n.toLocaleString("en-US")}`;

import type { DeliverySettings } from "./delivery";

const img = (f: string) => `/gulsera/${f}`;

export type SubCategory = { slug: string; name: string };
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
  /** Sub-category slug (see categories[].subs). */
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

const sub = (name: string, slug = name.toLowerCase().replace(/[^a-z0-9]+/g, "-")) => ({ slug, name });
/** Category tree from the client sheet (Ecom Categories, Gulsera tab). */
const allCategories: Category[] = [
  { slug: "unstitched", name: "Unstitched", image: img("col-lawn.jpg"), subs: [sub("1 Piece", "unstitched-1-piece"), sub("2 Piece", "unstitched-2-piece"), sub("3 Piece", "unstitched-3-piece")] },
  { slug: "ready-to-wear", name: "Ready to Wear", image: img("cat-kurtis.jpg"), subs: [sub("Kurtis"), sub("Pret"), sub("2 Piece", "rtw-2-piece"), sub("3 Piece", "rtw-3-piece")] },
  { slug: "luxury-pret", name: "Luxury Pret", image: img("p3.jpg"), subs: [sub("Embroidered"), sub("Luxury Collections"), sub("Designer Wear")] },
  { slug: "formal-wear", name: "Formal Wear", image: img("camp-festive.jpg"), subs: [sub("Party Wear"), sub("Wedding Wear"), sub("Evening Wear")] },
  { slug: "bridal-wear", name: "Bridal Wear", image: img("camp-festive.jpg"), subs: [sub("Bridal Dresses"), sub("Mehndi"), sub("Barat"), sub("Walima")] },
  { slug: "western-wear", name: "Western Wear", image: img("cat-coords.jpg"), subs: [sub("Tops"), sub("Shirts", "western-shirts"), sub("Dresses"), sub("Jeans"), sub("Trousers")] },
  { slug: "modest-wear", name: "Modest Wear", image: img("cat-abayas.jpg"), subs: [sub("Abayas"), sub("Hijabs"), sub("Scarves"), sub("Kaftans")] },
  { slug: "plus-size", name: "Plus Size", image: img("cat-eastern.jpg"), subs: [sub("Eastern Wear", "plus-eastern"), sub("Western Wear", "plus-western"), sub("Formal Wear", "plus-formal")] },
  { slug: "winter-wear", name: "Winter Wear", image: img("cat-winter.jpg"), subs: [sub("Shawls"), sub("Sweaters"), sub("Jackets"), sub("Cardigans")] },
  { slug: "activewear", name: "Activewear", image: img("camp-everyday.jpg"), subs: [sub("Gym Wear"), sub("Leggings"), sub("Tracksuits")] },
  { slug: "sleepwear", name: "Sleepwear", image: img("camp-everyday.jpg"), subs: [sub("Nightwear"), sub("Pajamas"), sub("Lounge Wear")] },
  { slug: "footwear", name: "Footwear", image: img("p1.jpg"), subs: [sub("Heels"), sub("Flats"), sub("Sandals"), sub("Khussa")] },
  { slug: "jewellery", name: "Jewellery", image: img("p1.jpg"), subs: [sub("Earrings"), sub("Rings"), sub("Necklaces"), sub("Bangles")] },
  { slug: "bags", name: "Bags", image: img("p1.jpg"), subs: [sub("Handbags"), sub("Clutches"), sub("Crossbody Bags")] },
  { slug: "accessories", name: "Accessories", image: img("p1.jpg"), subs: [sub("Sunglasses"), sub("Watches"), sub("Hair Accessories"), sub("Belts")] },
];

/** Sheet rule: a category shows only when it has enough products. */
export const MIN_CATEGORY_PRODUCTS = 3;

/** Main menu from the sheet, in order. Sale is a dynamic view (discounted items). */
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

export const occasions: Occasion[] = [
  { slug: "everyday", name: "Everyday", icon: "calendar" },
  { slug: "workwear", name: "Workwear", icon: "briefcase" },
  { slug: "festive", name: "Festive", icon: "party" },
  { slug: "holiday", name: "Holiday", icon: "palm" },
  { slug: "wedding", name: "Wedding", icon: "rings" },
  { slug: "gifting", name: "Gifting", icon: "gift" },
];

export const collections: Collection[] = [
  { slug: "summer-edit", name: "Summer Edit", image: img("col-summer.jpg") },
  { slug: "lawn-classics", name: "Lawn Classics", image: img("col-lawn.jpg") },
  { slug: "modest-wear", name: "Modest Wear", image: img("col-modest.jpg") },
];

export const sellers: Seller[] = [
  { slug: "noor-atelier", name: "Noor Atelier", city: "Karachi", logoText: "NOOR ATELIER", orderEmail: "orders@noor-atelier.example", about: "Hand-embroidered kurtis and festive pieces, made in small batches.", delivery: { rates: { Karachi: 200, Hyderabad: 300, Lahore: 350, Islamabad: 400, Rawalpindi: 400 }, otherCities: 450, freeFrom: 10000, days: "2–4 days" } },
  { slug: "zarina-studio", name: "Zarina Studio", city: "Lahore", logoText: "ZARINA", orderEmail: "orders@zarina-studio.example", about: "Easy co-ords and everyday separates in breathable fabrics.", delivery: { rates: { Lahore: 150, Faisalabad: 250, Sialkot: 250, Islamabad: 300, Rawalpindi: 300, Karachi: 400 }, otherCities: 400, days: "3–5 days" } },
  { slug: "mehr-boutique", name: "Mehr Boutique", city: "Islamabad", logoText: "MEHR", orderEmail: "orders@mehr-boutique.example", about: "Modest wear and abayas with clean, elegant cuts.", delivery: { rates: { Islamabad: 150, Rawalpindi: 150, Peshawar: 300, Lahore: 300, Karachi: 450 }, otherCities: null, freeFrom: 15000, days: "2–5 days" } },
  { slug: "lawn-house", name: "Lawn House", city: "Karachi", logoText: "LAWN HOUSE", orderEmail: "orders@lawn-house.example", about: "Printed lawn and summer classics, ready to wear.", delivery: { rates: { Karachi: 0, Hyderabad: 200 }, otherCities: 350, days: "1–3 days" } },
  { slug: "rida-couture", name: "Rida Couture", city: "Faisalabad", logoText: "RIDA", orderEmail: "orders@rida-couture.example", about: "Wedding and occasion wear by an independent designer.", delivery: { rates: { Faisalabad: 200, Lahore: 250, Multan: 300, Karachi: 500, Quetta: null }, otherCities: 450, days: "4–6 days" } },
];

const S = ["XS", "S", "M", "L", "XL"];
const day = 86_400_000;
const T = Date.UTC(2026, 11, 10);

type Raw = Omit<Product, "sub" | "listings" | "stitched" | "pieces" | "season">;
const rawBase: Raw[] = [
  { id: "g1", slug: "embroidered-lawn-kurti", name: "Embroidered Lawn Kurti", price: 4400, compareAt: 6000, images: [img("p1.jpg"), img("cat-eastern.jpg")], category: "kurtis", occasions: ["everyday", "workwear"], collection: "lawn-classics", seller: "noor-atelier", sizes: S, colors: [{ name: "Powder Blue", hex: "#A9C3CF" }, { name: "Mint", hex: "#BFD9CF" }], stock: 12, fabric: "Lawn", description: "A light lawn kurti with tonal thread embroidery on the yoke and sleeves. Straight cut, side slits.", newArrival: true, createdAt: T },
  { id: "g2", slug: "linen-co-ord-set", name: "Linen Co-ord Set", price: 6400, images: [img("p2.jpg"), img("cat-coords.jpg")], category: "co-ords", occasions: ["everyday", "holiday"], collection: "summer-edit", seller: "zarina-studio", sizes: S, colors: [{ name: "Ivory Floral", hex: "#EFE4CF" }], stock: 7, fabric: "Linen blend", description: "Printed floral shirt with matching straight trousers. Relaxed fit, soft linen blend.", newArrival: true, createdAt: T - day },
  { id: "g3", slug: "embroidered-dress", name: "Embroidered Dress", price: 10000, compareAt: 12400, images: [img("p3.jpg"), img("camp-festive.jpg")], category: "dresses", occasions: ["festive", "wedding"], seller: "rida-couture", sizes: S.slice(1), colors: [{ name: "Burgundy", hex: "#790C36" }], stock: 4, fabric: "Chiffon with organza dupatta", description: "Burgundy chiffon dress with dense embroidery and a sheer organza dupatta.", newArrival: true, createdAt: T - 2 * day },
  { id: "g4", slug: "lilac-chikankari-kurti", name: "Lilac Chikankari Kurti", price: 4800, images: [img("cat-kurtis.jpg"), img("col-summer.jpg")], category: "kurtis", occasions: ["everyday", "festive"], collection: "summer-edit", seller: "noor-atelier", sizes: S, colors: [{ name: "Lilac", hex: "#C9B6E4" }], stock: 9, fabric: "Cotton", description: "Lilac cotton kurti with chikankari-style embroidery and a notched neckline.", newArrival: true, createdAt: T - 3 * day },
  { id: "g5", slug: "sand-classic-shirt-set", name: "Sand Classic Shirt Set", price: 5800, images: [img("cat-coords.jpg"), img("camp-everyday.jpg")], category: "co-ords", occasions: ["workwear", "everyday"], seller: "zarina-studio", sizes: S, colors: [{ name: "Sand", hex: "#D8C3A5" }], stock: 15, fabric: "Cotton satin", description: "Collared button-down shirt with matching trousers. Smart enough for work.", createdAt: T - 6 * day },
  { id: "g6", slug: "blush-embroidered-dress", name: "Blush Embroidered Dress", price: 8200, images: [img("cat-dresses.jpg"), img("col-lawn.jpg")], category: "dresses", occasions: ["festive", "gifting"], collection: "lawn-classics", seller: "lawn-house", sizes: S, colors: [{ name: "Blush", hex: "#E7B8C0" }], stock: 6, fabric: "Lawn", description: "Blush pink dress with tonal embroidery down the front panel.", createdAt: T - 8 * day },
  { id: "g7", slug: "black-embroidered-abaya", name: "Black Embroidered Abaya", price: 9000, images: [img("cat-abayas.jpg"), img("col-modest.jpg")], category: "abayas", occasions: ["everyday", "festive"], collection: "modest-wear", seller: "mehr-boutique", sizes: ["S", "M", "L", "XL"], colors: [{ name: "Black", hex: "#1C1C1C" }], stock: 8, fabric: "Nida", description: "Classic black abaya with gold-tone embroidery on the front placket. Comes with a matching scarf.", newArrival: true, createdAt: T - 4 * day },
  { id: "g8", slug: "sage-eastern-suit", name: "Sage Eastern Suit", price: 7400, images: [img("cat-eastern.jpg"), img("p1.jpg")], category: "eastern-wear", occasions: ["festive", "gifting"], seller: "lawn-house", sizes: S, colors: [{ name: "Sage", hex: "#A8C8B8" }], stock: 0, fabric: "Lawn", description: "Three-piece sage suit with silver thread embroidery.", createdAt: T - 10 * day },
  { id: "g9", slug: "olive-winter-kurta", name: "Olive Winter Kurta", price: 7000, images: [img("cat-winter.jpg")], category: "winter-wear", occasions: ["everyday", "workwear"], seller: "noor-atelier", sizes: S, colors: [{ name: "Olive", hex: "#7B7445" }], stock: 11, fabric: "Khaddar", description: "Warm khaddar kurta in olive with embroidered neckline.", createdAt: T - 12 * day },
  { id: "g10", slug: "festive-burgundy-kurta", name: "Festive Burgundy Kurta", price: 8000, images: [img("camp-festive.jpg"), img("p3.jpg")], category: "eastern-wear", occasions: ["festive", "wedding"], seller: "rida-couture", sizes: S, colors: [{ name: "Burgundy", hex: "#790C36" }], stock: 5, fabric: "Raw silk", description: "Raw silk kurta with heavy neckline embroidery for festive days.", createdAt: T - 5 * day },
  { id: "g11", slug: "beige-everyday-shirt", name: "Beige Everyday Shirt", price: 3400, images: [img("camp-everyday.jpg"), img("cat-coords.jpg")], category: "co-ords", occasions: ["everyday", "workwear"], seller: "zarina-studio", sizes: S, colors: [{ name: "Beige", hex: "#D9C2A3" }], stock: 20, fabric: "Cotton", description: "A simple beige shirt that goes with everything.", createdAt: T - 14 * day },
  { id: "g12", slug: "modest-everyday-abaya", name: "Modest Everyday Abaya", price: 7400, images: [img("col-modest.jpg"), img("cat-abayas.jpg")], category: "abayas", occasions: ["everyday", "holiday"], collection: "modest-wear", seller: "mehr-boutique", sizes: ["S", "M", "L", "XL"], colors: [{ name: "Black", hex: "#1C1C1C" }], stock: 10, fabric: "Crepe", description: "Lightweight crepe abaya for every day.", createdAt: T - 9 * day },
];
/** Where each sample product sits in the sheet's tree: [category, sub, pieces, ...extra listings]. */
const PLACE: Record<string, [string, string, number, ...[string, string][]]> = {
  g1: ["ready-to-wear", "kurtis", 1, ["luxury-pret", "embroidered"]],
  g2: ["ready-to-wear", "rtw-2-piece", 2],
  g3: ["formal-wear", "party-wear", 1, ["luxury-pret", "embroidered"]],
  g4: ["ready-to-wear", "kurtis", 1],
  g5: ["western-wear", "western-shirts", 2, ["ready-to-wear", "rtw-2-piece"]],
  g6: ["luxury-pret", "embroidered", 1, ["formal-wear", "evening-wear"]],
  g7: ["modest-wear", "abayas", 1],
  g8: ["ready-to-wear", "rtw-3-piece", 3, ["plus-size", "plus-eastern"]],
  g9: ["ready-to-wear", "pret", 1, ["plus-size", "plus-eastern"]],
  g10: ["formal-wear", "wedding-wear", 1, ["luxury-pret", "designer-wear"]],
  g11: ["western-wear", "western-shirts", 1, ["western-wear", "tops"]],
  g12: ["modest-wear", "abayas", 1, ["plus-size", "plus-eastern"]],
};
const seasonOf = (p: Raw) => (p.category === "winter-wear" ? "Winter" : /lawn|linen|cotton/i.test(p.fabric) ? "Summer" : "All season");
const place = (p: Raw): Product => {
  const [category, sub, pieces, ...also] = PLACE[p.id];
  return { ...p, category, sub, pieces, listings: [[category, sub], ...also], stitched: "Stitched", season: seasonOf(p) };
};
const baseProducts: Product[] = rawBase.map(place);



// Extra sample listings so grids look like a real catalogue. Delete when the backend is connected.
const VARIANTS = [
  { pre: "Classic", mul: 0.85, off: 1.3 },
  { pre: "Premium", mul: 1.25, off: 1.2 },
  { pre: "Printed", mul: 0.95, off: 0 },
];
const UNSTITCHED: Record<string, string> = { g1: "unstitched-1-piece", g4: "unstitched-1-piece", g8: "unstitched-3-piece" };
const extraProducts: Product[] = VARIANTS.flatMap((v, vi) =>
  baseProducts.map((b, i) => {
    const price = Math.round((b.price * v.mul) / 100) * 100;
    const seller = sellers[(i + vi + 1) % sellers.length].slug;
    return {
      ...b,
      id: `${b.id}-v${vi}`,
      slug: `${v.pre.toLowerCase()}-${b.slug}`,
      name: `${v.pre} ${b.name}`,
      price,
      compareAt: v.off ? Math.round((price * v.off) / 100) * 100 : undefined,
      images: [...b.images].reverse(),
      seller,
      stock: (i * 7 + vi * 3) % 11 === 0 ? 0 : 5 + ((i * 5 + vi) % 20),
      newArrival: (i + vi) % 3 === 0,
      createdAt: b.createdAt - (vi + 1) * 86_400_000 * 2,
      // The "Printed" copies of the lawn kurtis and the 3-piece suit are sold as unstitched fabric.
      ...(v.pre === "Printed" && UNSTITCHED[b.id] ? { category: "unstitched", sub: UNSTITCHED[b.id], listings: [["unstitched", UNSTITCHED[b.id]]] as [string, string][], stitched: "Unstitched" as const, sizes: ["Unstitched"] } : {}),
    } as Product;
  })
);
export const products: Product[] = [...baseProducts, ...extraProducts];

/** Is the product listed in this category (and sub, if given)? */
export const inCategory = (p: Product, cat: string, sub?: string) => p.listings.some(([c, s]) => c === cat && (!sub || s === sub));
/** Categories with enough products, and only their non-empty subs. */
export const categories: Category[] = allCategories
  .filter((c) => products.filter((p) => inCategory(p, c.slug)).length >= MIN_CATEGORY_PRODUCTS)
  .map((c) => ({ ...c, subs: c.subs.filter((x) => products.some((p) => inCategory(p, c.slug, x.slug))) }));
export const subName = (slug: string) => allCategories.flatMap((c) => c.subs).find((x) => x.slug === slug)?.name;

export const heroSlides = [
  { kicker: "THE NEW EDIT", title: "Lawn\nCollection", copy: "Light fabrics. Effortless style.", image: img("hero-lawn.jpg"), href: "/explore?collection=lawn-classics" },
  { kicker: "FESTIVE EDIT", title: "Made for\nCelebrations", copy: "Embroidered pieces for special days.", image: img("camp-festive.jpg"), href: "/explore?occasion=festive" },
  { kicker: "MODEST WEAR", title: "Elegant\nAbayas", copy: "Clean cuts from independent boutiques.", image: img("col-modest.jpg"), href: "/explore?category=modest-wear&sub=abayas" },
];

export const productBySlug = (slug: string) => products.find((p) => p.slug === slug);
export const sellerBySlug = (slug: string) => sellers.find((s) => s.slug === slug);
export const categoryBySlug = (slug: string) => allCategories.find((c) => c.slug === slug);
