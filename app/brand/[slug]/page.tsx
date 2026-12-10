import { BrandProfile } from "@/components/gulsera/Pages";
import { sellerBySlug, sellers } from "@/lib/gulsera/data";

export function generateStaticParams() {
  return sellers.map((s) => ({ slug: s.slug }));
}

export function generateMetadata({ params }: { params: { slug: string } }) {
  return { title: sellerBySlug(params.slug)?.name ?? "Shop" };
}

export default function Page({ params }: { params: { slug: string } }) {
  return <BrandProfile slug={params.slug} />;
}
