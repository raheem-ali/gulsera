import type { Metadata } from "next";
import { Clock } from "lucide-react";
import SolamoComingSoon from "@/components/SolamoComingSoon";

export const metadata: Metadata = {
  title: { absolute: "Cart Solamo Pakistan | Solamo.pk" },
  description:
    "Cart Solamo Pakistan for questions about solar products, orders, and seller inquiries. Find the right way to get in touch with our team.",
  robots: { index: false, follow: true },
};

export default function CartPage() {
  return (
    <SolamoComingSoon
      Icon={Clock}
      titleStart=""
      titleAccent="Cart"
      description="Our Cart page is coming soon. In the meantime, reach us at info@Solamoenergy.com or call +92 314 1349717."
    />
  );
}