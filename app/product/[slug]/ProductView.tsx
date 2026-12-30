"use client";

import Link from "next/link";
import ProductDetail from "@/components/gulsera/ProductDetail";
import { productBySlug } from "@/lib/gulsera/data";

export default function ProductView({ slug }: { slug: string }) {
  const p = productBySlug(slug);
  if (!p) return <p className="p-10 text-center">This product is not on sale. <Link href="/explore" className="underline">See other items</Link></p>;
  return <ProductDetail key={p.id} p={p} />;
}
