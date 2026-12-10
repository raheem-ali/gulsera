import type { Metadata } from "next";
import { Phone } from "lucide-react";
import SolamoComingSoon from "@/components/SolamoComingSoon";

export const metadata: Metadata = {
  title: { absolute: "Contact Solamo Pakistan | Solamo.pk" },
  description:
    "Contact Solamo Pakistan for questions about solar products, orders, and seller inquiries. Find the right way to get in touch with our team.",
  robots: { index: false, follow: true },
};

export default function ContactUsPage() {
  return (
    <SolamoComingSoon
      Icon={Phone}
      titleStart="Contact"
      titleAccent="Us"
      description="Our contact page is coming soon. In the meantime, reach us at info@Solamoenergy.com or call +92 314 1349717."
    />
  );
}