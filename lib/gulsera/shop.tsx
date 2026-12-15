"use client";

// Bag, saved items, account and orders, kept in this browser (frontend only).

import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";
import { products, sellerBySlug, type Product } from "./data";
import type { DeliverySettings } from "./delivery";

export type BagLine = { productId: string; size: string; color: string; qty: number };
export type Address = { name: string; phone: string; email: string; line1: string; area: string; city: string };
export type Review = { rating: number; name: string; text: string; date: string };
export type User = { name: string; email: string; phone: string };
export type OrderLine = BagLine & { name: string; price: number; image: string; seller: string };
export type Order = {
  id: string;
  createdAt: string;
  lines: OrderLine[];
  address: Address;
  /** Charge each shop set for the customer's city. */
  deliveryBySeller: { seller: string; fee: number }[];
  payment: "cod" | "card_on_delivery";
  subtotal: number;
  deliveryFee: number;
  total: number;
  notes?: string;
  status: "placed";
};

type Shop = {
  ready: boolean;
  bag: BagLine[];
  bagCount: number;
  addToBag: (l: BagLine) => void;
  setQty: (i: number, qty: number) => void;
  removeLine: (i: number) => void;
  clearBag: () => void;
  saved: string[];
  toggleSaved: (id: string) => void;
  isSaved: (id: string) => boolean;
  user: User | null;
  signIn: (u: User) => void;
  signOut: () => void;
  address: Address | null;
  saveAddress: (a: Address) => void;
  orders: Order[];
  addOrder: (o: Order) => void;
  /** City the customer wants delivery to. */
  city: string;
  setCity: (c: string) => void;
  /** Seller's delivery settings (with edits from the seller page). */
  deliveryOf: (sellerSlug: string) => DeliverySettings | undefined;
  saveDelivery: (sellerSlug: string, d: DeliverySettings) => void;
  /** Reviews written in this browser, by product id (until the server stores them). */
  reviews: Record<string, Review[]>;
  addReview: (productId: string, r: Review) => void;
};

const Ctx = createContext<Shop | null>(null);
const K = { bag: "gs_bag", saved: "gs_saved", user: "gs_user", address: "gs_address", orders: "gs_orders", city: "gs_city", delivery: "gs_seller_delivery", reviews: "gs_reviews" };

function load<T>(k: string, fallback: T): T {
  try {
    const v = localStorage.getItem(k);
    return v ? (JSON.parse(v) as T) : fallback;
  } catch {
    return fallback;
  }
}

export function ShopProvider({ children }: { children: React.ReactNode }) {
  const [ready, setReady] = useState(false);
  const [bag, setBag] = useState<BagLine[]>([]);
  const [saved, setSaved] = useState<string[]>([]);
  const [user, setUser] = useState<User | null>(null);
  const [address, setAddress] = useState<Address | null>(null);
  const [orders, setOrders] = useState<Order[]>([]);
  const [city, setCity] = useState("Karachi");
  const [deliveryEdits, setDeliveryEdits] = useState<Record<string, DeliverySettings>>({});
  const [reviews, setReviews] = useState<Record<string, Review[]>>({});

  useEffect(() => {
    setBag(load(K.bag, []));
    setSaved(load(K.saved, []));
    setUser(load(K.user, null));
    setAddress(load(K.address, null));
    setOrders(load(K.orders, []));
    setCity(load(K.city, "Karachi"));
    setDeliveryEdits(load(K.delivery, {}));
    setReviews(load(K.reviews, {}));
    setReady(true);
  }, []);

  useEffect(() => { if (ready) localStorage.setItem(K.bag, JSON.stringify(bag)); }, [bag, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.saved, JSON.stringify(saved)); }, [saved, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.user, JSON.stringify(user)); }, [user, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.address, JSON.stringify(address)); }, [address, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.orders, JSON.stringify(orders)); }, [orders, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.city, JSON.stringify(city)); }, [city, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.delivery, JSON.stringify(deliveryEdits)); }, [deliveryEdits, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.reviews, JSON.stringify(reviews)); }, [reviews, ready]);

  const addToBag = useCallback((l: BagLine) => {
    setBag((b) => {
      const i = b.findIndex((x) => x.productId === l.productId && x.size === l.size && x.color === l.color);
      if (i < 0) return [...b, l];
      const n = [...b];
      n[i] = { ...n[i], qty: Math.min(n[i].qty + l.qty, 10) };
      return n;
    });
  }, []);

  const value = useMemo<Shop>(
    () => ({
      ready,
      bag,
      bagCount: bag.reduce((s, l) => s + l.qty, 0),
      addToBag,
      setQty: (i, qty) => setBag((b) => b.map((l, j) => (j === i ? { ...l, qty: Math.max(1, Math.min(qty, 10)) } : l))),
      removeLine: (i) => setBag((b) => b.filter((_, j) => j !== i)),
      clearBag: () => setBag([]),
      saved,
      toggleSaved: (id) => setSaved((s) => (s.includes(id) ? s.filter((x) => x !== id) : [...s, id])),
      isSaved: (id) => saved.includes(id),
      user,
      signIn: (u) => setUser(u),
      signOut: () => setUser(null),
      address,
      saveAddress: (a) => setAddress(a),
      orders,
      addOrder: (o) => setOrders((os) => [o, ...os]),
      city,
      setCity,
      deliveryOf: (slug) => deliveryEdits[slug] ?? sellerBySlug(slug)?.delivery,
      saveDelivery: (slug, d) => setDeliveryEdits((e) => ({ ...e, [slug]: d })),
      reviews,
      addReview: (id, rv) => setReviews((all) => ({ ...all, [id]: [rv, ...(all[id] ?? [])] })),
    }),
    [ready, bag, saved, user, address, orders, addToBag, city, deliveryEdits, reviews],
  );

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useShop() {
  const c = useContext(Ctx);
  if (!c) throw new Error("useShop must be used inside ShopProvider");
  return c;
}

export const productById = (id: string): Product | undefined => products.find((p) => p.id === id);
