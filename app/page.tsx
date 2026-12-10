import SolamoHeader from "@/components/SolamoHeader";
import SolamoHero from "@/components/SolamoHero";
import SolamoInstallationReminder from "@/components/SolamoInstallationReminder";
import BrandAdBanner from "@/components/BrandAdBanner";
import SolamoFlashdeals from "@/components/Solamoflashdeals";
import SolamoMarquee from "@/components/SolamoMarquee";
import SolamoProductCarousel from "@/components/SolamoProductCarousel";
import SolamoBrands from "@/components/SolamoBrands";
import SolamoWhySolamo from "@/components/SolamoWhySolamo";
import SolamoCtaBanner from "@/components/SolamoCtaBanner";
import SolamoTestimonials from "@/components/SolamoTestinomials";
import SolamoFooter from "@/components/SolamoFooter";
import WhatsAppFloat from "@/components/WhatsAppFloat";
import SolamoSeoContent, { faqs } from "@/components/SolamoSeoContent"; // NEW

// NEW: meta title + description
export const metadata = {
  title: "Buy Solar Panels, Inverters & Batteries Online in Pakistan",
  description:
    "Shop solar panels, inverters, lithium batteries, and electrical products online in Pakistan. Compare brands, check prices, and find solar products at Solamo.pk.",
};

const jsonLd = {
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "OnlineMarketplace",
      "@id": "https://solamo.pk/#marketplace",
      name: "Solamo",
      url: "https://solamo.pk/",
      description:
        "A multi-vendor online marketplace where independent sellers list products for customers to discover and purchase.",
    },
    {
      "@type": "WebSite",
      "@id": "https://solamo.pk/#website",
      url: "https://solamo.pk/",
      name: "Solamo",
      publisher: { "@id": "https://solamo.pk/#marketplace" },
    },
    {
      "@type": "WebPage",
      "@id": "https://solamo.pk/#webpage",
      url: "https://solamo.pk/",
      name: "Solamo",
      isPartOf: { "@id": "https://solamo.pk/#website" },
      about: { "@id": "https://solamo.pk/#marketplace" },
      mainEntity: { "@id": "https://solamo.pk/#marketplace" },
    },
    // NEW: FAQ schema (uses the same FAQs shown on the page)
    {
      "@type": "FAQPage",
      mainEntity: faqs.map((f) => ({
        "@type": "Question",
        name: f.q,
        acceptedAnswer: { "@type": "Answer", text: f.a },
      })),
    },
  ],
};

export default function SolamoHomePage() {
  return (
    <main className="min-h-screen bg-gray-100">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
      />

      <SolamoHeader />
      <SolamoHero />

      {/* Reminder 1: between Hero and FlashDeals */}
      <SolamoInstallationReminder />

      {/* Ad Slot 1 */}
      <BrandAdBanner video="/ads/banner-1.mp4.mp4" />

      <SolamoFlashdeals />
      <SolamoMarquee />

      <SolamoProductCarousel
        title="Batteries"
        subtitle="Solar batteries & energy storage"
        categoryFilter="Batteries"
        badgeText="BATTERY"
        viewAllHref="/category/batteries"
      />

      <SolamoProductCarousel
        title="Inverters"
        subtitle="Hybrid & on-grid solar inverters"
        categoryFilter="Inverters"
        badgeText="INVERTER"
        viewAllHref="/category/inverters"
      />

      {/* Ad Slot: after Inverters */}
      <BrandAdBanner video="/ads/banner-1.mp4.mp4" />

      <SolamoProductCarousel
        title="Solar Panels"
        subtitle="High-efficiency photovoltaic modules"
        categoryFilter="Solar Panel"
        badgeText="PANEL"
        viewAllHref="/category/solar-panels"
      />

      <SolamoProductCarousel
        title="Power Banks"
        subtitle="Portable power & backup charging"
        categoryFilter="Power Banks"
        badgeText="POWER BANK"
        viewAllHref="/category/power-banks"
      />

      {/* Ad Slot: after Power Banks */}
      <BrandAdBanner video="/ads/banner-2.mp4.mp4" />

      <SolamoBrands />
      <SolamoWhySolamo />
      <SolamoCtaBanner />
      <SolamoTestimonials />

      {/* NEW: SEO content section */}
      <SolamoSeoContent />

      {/* Reminder 2: between Testimonials and Footer */}
      <SolamoInstallationReminder />

      {/* Ad Slot 2 */}
      <BrandAdBanner video="/ads/banner-2.mp4.mp4" />

      <SolamoFooter />
      <WhatsAppFloat />
    </main>
  );
}