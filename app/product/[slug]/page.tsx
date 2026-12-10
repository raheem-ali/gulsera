import { notFound } from "next/navigation";
import ProductDetail from "@/components/gulsera/ProductDetail";
import { productBySlug, products } from "@/lib/gulsera/data";

export function generateStaticParams() {
  return products.map((p) => ({ slug: p.slug }));
}

export function generateMetadata({ params }: { params: { slug: string } }) {
  const p = productBySlug(params.slug);
  return { title: p?.name ?? "Product", description: p?.description };
}

export default function Page({ params }: { params: { slug: string } }) {
  const p = productBySlug(params.slug);
  if (!p) notFound();
  return <ProductDetail p={p} />;
}
