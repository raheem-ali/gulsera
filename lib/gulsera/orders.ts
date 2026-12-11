// Placing an order.
//
// The customer does NOT contact the seller on WhatsApp. The website sends the
// order to the backend, and the backend emails each seller the part of the
// order that is theirs (seller_email below) plus a copy to the customer.
//
// Backend contract (to build):
//   POST {NEXT_PUBLIC_API_URL}/orders
//   body: {
//     customer: { name, phone, email, address: { line1, area, city } },
//     payment: "cod" | "card_on_delivery", notes,
//     sellers: [{ seller_slug, seller_email, items: [{ product_id, name, size, color, qty, unit_price }],
//                 subtotal, delivery_fee }],   // delivery_fee = that seller's charge for customer.address.city

//     subtotal, delivery_fee, total, currency
//   }
//   201 -> { order_id: "GS-12345" }
//   422 -> { message, errors: { field: [message] } }
//
// Until NEXT_PUBLIC_ORDERS_LIVE=true the site runs in PREVIEW: nothing is sent,
// the order is kept in this browser and the confirmation says so.

import { API_URL } from "@/lib/api-products";
import { CURRENCY, sellerBySlug } from "./data";
import type { Order, OrderLine } from "./shop";

export const ORDERS_LIVE = process.env.NEXT_PUBLIC_ORDERS_LIVE === "true";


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
  constructor(message: string, public fieldErrors: Record<string, string> = {}) {
    super(message);
  }
}

export async function placeOrder(o: Omit<Order, "id" | "createdAt" | "status">): Promise<Order> {
  const body = {
    customer: {
      name: o.address.name,
      phone: o.address.phone,
      email: o.address.email,
      address: { line1: o.address.line1, area: o.address.area, city: o.address.city },
    },
    payment: o.payment,
    notes: o.notes ?? "",
    sellers: groupBySeller(o.lines).map((g) => ({
      seller_slug: g.seller.slug,
      seller_email: g.seller.orderEmail,
      items: g.items.map((l) => ({ product_id: l.productId, name: l.name, size: l.size, color: l.color, qty: l.qty, unit_price: l.price })),
      subtotal: g.subtotal,
      delivery_fee: o.deliveryBySeller.find((d) => d.seller === g.seller.slug)?.fee ?? 0,
    })),
    subtotal: o.subtotal,
    delivery_fee: o.deliveryFee,
    total: o.total,
    currency: CURRENCY,
  };

  let id: string;
  if (ORDERS_LIVE) {
    const res = await fetch(`${API_URL}/orders`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      body: JSON.stringify(body),
    }).catch(() => {
      throw new OrderError("Could not reach the server. Check your connection and try again.");
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      const errs: Record<string, string> = {};
      for (const [k, v] of Object.entries(data?.errors ?? {})) errs[k] = Array.isArray(v) ? String(v[0]) : String(v);
      throw new OrderError(data?.message || "Your order could not be placed. Please try again.", errs);
    }
    id = String(data.order_id ?? data.id);
  } else {
    await new Promise((r) => setTimeout(r, 900));
    id = `GS-${Math.floor(10000 + Math.random() * 89999)}`;
  }
  return { ...o, id, createdAt: new Date().toISOString(), status: "placed" };
}
