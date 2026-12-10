import type { Metadata } from "next";
import { Home } from "lucide-react";
import SolamoComingSoon from "@/components/SolamoComingSoon";

export const metadata: Metadata = {
  title: { absolute: "Home | Solamo - Coming Soon" },
  robots: { index: false, follow: true },
};

export default function HomeComingSoonPage() {
  return (
    <SolamoComingSoon
      Icon={Home}
      titleStart="Solamo"
      titleAccent="Home"
      description="We're putting the finishing touches on this page. Please check back soon."
    />
  );
}