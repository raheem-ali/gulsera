import { OrderPlaced } from "@/components/gulsera/Checkout";

export const metadata = { title: "Order placed", robots: { index: false } };

export default function Page({ params }: { params: { id: string } }) {
  return <OrderPlaced id={params.id} />;
}
