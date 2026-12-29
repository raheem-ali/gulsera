// Orders go to POST /orders. The server works out prices, delivery and stock.
import { api, ApiError } from "./api";
import { sellerBySlug } from "./data";
import type { Order, OrderLine } from "./shop";

export function groupBySeller(lines: OrderLine[]) {
  const map = new Map<string, OrderLine[]>();
  for (const l of lines) map.set(l.seller, [...(map.get(l.seller) ?? []), l]);
  return [...map.entries()].map(([slug, items]) => ({
    seller: sellerBySlug(slug)!,
    items,
    subtotal: items.reduce((s, l) => s + l.price * l.qty, 0),
  }));
}

export class OrderError extends Error {
  constructor(message: string, public fieldErrors: Record<string, string> = {}) { super(message); }
}

const items = (lines: OrderLine[]) => lines.map((l) => ({ product_id: Number(l.productId), size: l.size, qty: l.qty }));

export const checkCoupon = (coupon: string, city: string, lines: OrderLine[]) =>
  api<{ code: string; discount: number }>("/coupon/check", "POST", { coupon, city, items: items(lines) });

export async function placeOrder(o: Omit<Order, "id" | "createdAt" | "status">, coupon?: string): Promise<Order> {
  try {
    const r = await api("/orders", "POST", {
      payment_method: o.payment,
      address: { name: o.address.name, phone: o.address.phone, line1: o.address.line1, area: o.address.area, city: o.address.city },
      items: items(o.lines),
      notes: o.notes,
      coupon,
    });
    return { ...o, id: r.number, subtotal: r.subtotal, deliveryFee: r.delivery_total, total: r.total, discount: r.discount, createdAt: r.created_at, status: "placed" };
  } catch (e) {
    if (!(e instanceof ApiError)) throw e;
    if (e.status === 401) throw new OrderError("Sign in to place your order. Your bag is kept.");
    if (e.status === 403) throw new OrderError("Orders can only be placed from a buyer account.");
    const fields = Object.fromEntries(Object.entries(e.fieldErrors).map(([k, v]) => [k.replace("address.", ""), v]));
    throw new OrderError(e.message, fields);
  }
}
