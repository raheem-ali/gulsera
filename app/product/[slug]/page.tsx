import ProductView from "./ProductView";
import { API_URL } from "@/lib/gulsera/api";

export async function generateMetadata({ params }: { params: { slug: string } }) {
  try {
    const r = await fetch(`${API_URL}/products?per_page=100&q=`, { next: { revalidate: 300 } });
    const p = (await r.json()).data.find((x: { slug: string }) => x.slug === params.slug);
    if (p) return { title: p.name, description: p.description ?? undefined };
  } catch { /* API offline */ }
  return { title: "Product" };
}

export default function Page({ params }: { params: { slug: string } }) {
  return <ProductView slug={params.slug} />;
}
