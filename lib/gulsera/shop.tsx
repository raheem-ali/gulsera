"use client";

// Bag, saved items, account and orders, kept in this browser (frontend only).

import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";
import { loadCatalogue, products, sellerBySlug, type Product } from "./data";
import { api } from "./api";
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
  status: string;
  discount?: number;
};

function fromServer(o: any, email: string): Order {
  const shipments: any[] = o.shipments ?? [];
  return {
    id: o.number, createdAt: o.created_at, payment: o.payment_method, subtotal: o.subtotal, deliveryFee: o.delivery_total, discount: o.discount, total: o.total, notes: o.notes ?? "",
    status: [...new Set(shipments.map((s) => (s.status === "new" ? "placed" : s.status)))].join(", "),
    address: { ...o.address, area: o.address.area ?? "", email },
    deliveryBySeller: shipments.map((s) => ({ seller: s.seller?.slug ?? "", fee: s.delivery_charge })),
    lines: shipments.flatMap((s) => s.items.map((i: any) => ({ productId: String(i.product_id), size: i.size, color: i.color ?? "", qty: i.qty, name: i.name, price: i.price, image: i.image ?? "", seller: s.seller?.slug ?? "" }))),
  };
}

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
  signIn: (email: string, password: string) => Promise<void>;
  register: (u: User, password: string) => Promise<void>;
  signOut: () => Promise<void>;
  address: Address | null;
  saveAddress: (a: Address) => void;
  orders: Order[];
  addOrder: (o: Order) => void;
  /** City the customer wants delivery to. */
  city: string;
  setCity: (c: string) => void;
  /** Seller's delivery settings. */
  deliveryOf: (sellerSlug: string) => DeliverySettings | undefined;
};

const Ctx = createContext<Shop | null>(null);
const K = { bag: "gs_bag", saved: "gs_saved", user: "gs_user", city: "gs_city" };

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

  const [failed, setFailed] = useState(false);

  const syncSaved = useCallback(async (local: string[]) => {
    await Promise.all(local.map((id) => api(`/buyer/saved/${id}`, "POST").catch(() => {})));
    const b = await api("/bootstrap");
    setSaved(b.saved.map(String));
    setOrders(b.orders.map((o: any) => fromServer(o, o.user?.email ?? "")));
    const a = b.addresses.find((x: any) => x.is_default) ?? b.addresses[0];
    setAddress(a ? { name: a.name, phone: a.phone, email: "", line1: a.line1, area: a.area ?? "", city: a.city } : null);
  }, []);
  const startSession = useCallback(async (u: any) => {
    setUser({ name: u.name, email: u.email, phone: u.phone ?? "" });
    if (u.role === "buyer") await syncSaved(load<string[]>(K.saved, []).filter((id) => productById(id))).catch(() => {});
  }, [syncSaved]);

  useEffect(() => {
    loadCatalogue().then(async () => {
    // Drop bag lines for products that are no longer on sale.
    setBag(load<BagLine[]>(K.bag, []).filter((l) => productById(l.productId)));
    setSaved(load(K.saved, []));
    setCity(load(K.city, "Karachi"));
    await api("/me").then((r) => startSession(r.user)).catch(() => {});
    setReady(true);
    }).catch(() => setFailed(true));
  }, [startSession]);

  useEffect(() => { if (ready) localStorage.setItem(K.bag, JSON.stringify(bag)); }, [bag, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.saved, JSON.stringify(saved)); }, [saved, ready]);
  useEffect(() => { if (ready) localStorage.setItem(K.city, JSON.stringify(city)); }, [city, ready]);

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
      toggleSaved: (id) => {
        const on = saved.includes(id);
        setSaved((s) => (on ? s.filter((x) => x !== id) : [...s, id]));
        if (user) api(`/buyer/saved/${id}`, on ? "DELETE" : "POST").catch(() => {});
      },
      isSaved: (id) => saved.includes(id),
      user,
      signIn: async (email, password) => startSession((await api("/login", "POST", { email, password, remember: true })).user),
      register: async (u, password) => startSession((await api("/register", "POST", { ...u, password })).user),
      signOut: async () => {
        await api("/logout", "POST").catch(() => {});
        setUser(null); setSaved([]); setOrders([]); setAddress(null);
      },
      address,
      saveAddress: (a) => setAddress(a),
      orders,
      addOrder: (o) => setOrders((os) => [o, ...os]),
      city,
      setCity,
      deliveryOf: (slug) => sellerBySlug(slug)?.delivery,
    }),
    [ready, bag, saved, user, address, orders, addToBag, city, startSession],
  );

  if (!ready)
    return (
      <div role="status" className="grid min-h-screen place-items-center p-6 text-center">
        {failed ? <div><p>The shop could not load.</p><button onClick={() => location.reload()} className="mt-3 underline">Try again</button></div> : <p className="animate-pulse font-promo text-[28px] text-gs-burgundy">Gulsera</p>}
      </div>
    );

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useShop() {
  const c = useContext(Ctx);
  if (!c) throw new Error("useShop must be used inside ShopProvider");
  return c;
}

export const productById = (id: string): Product | undefined => products.find((p) => p.id === id);
