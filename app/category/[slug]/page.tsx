import { redirect } from "next/navigation";

// Old Solamo URL: send to Explore with the category filter.
export default function Page({ params }: { params: { slug: string } }) {
  redirect(`/explore?category=${params.slug}`);
}
