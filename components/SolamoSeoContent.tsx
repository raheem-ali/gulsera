import React from "react";
import Link from "next/link";
import {
  ArrowUpRight,
  ChevronDown,
  CreditCard,
  Headphones,
  ListChecks,
  PackageCheck,
  ShieldCheck,
  ShoppingCart,
  Truck,
  Zap,
  Search,
  Boxes,
} from "lucide-react";

// =============================================================
// DATA
// =============================================================

const WHATSAPP_HELP =
  "https://wa.me/923141349717?text=Hello%2C%20I%20need%20help%20choosing%20the%20right%20solar%20products%20from%20Solamo.pk.";

const whyShop = [
  {
    title: "Products for Different Needs",
    description:
      "Explore solar equipment for homes, businesses, and larger projects in one online store.",
    icon: Boxes,
  },
  {
    title: "Clear Product Information",
    description:
      "Review available specifications, features, and product details before you buy.",
    icon: ListChecks,
  },
  {
    title: "Easy Product Discovery",
    description:
      "Browse categories and use available filters to narrow down your options.",
    icon: Search,
  },
  {
    title: "Support When You Need It",
    description:
      "Have questions about a product? Contact our team for assistance with product information and selection.",
    icon: Headphones,
  },
  {
    title: "Convenient Online Shopping",
    description:
      "Explore products, compare options, and place your order online.",
    icon: ShoppingCart,
  },
  {
    title: "Clear Order Information",
    description:
      "Review applicable delivery charges, payment options, and warranty terms before completing your purchase.",
    icon: PackageCheck,
  },
];

const brands = [
  "Goodwe",
  "Fixon Energy",
  "Sunsynk",
  "Crown",
  "Core Tech",
  "Inverex",
  "Canadian Solar",
  "Solis",
  "Aiko",
  "Chint",
  "Million Supreme",
  "Jinko Solar",
];

const buyingChecklist = [
  {
    label: "Power requirements",
    text: "Estimate how much electricity you need.",
  },
  {
    label: "Product specifications",
    text: "Compare wattage, capacity, and key features.",
  },
  {
    label: "Compatibility",
    text: "Check whether your panels, inverter, and batteries work together.",
  },
  {
    label: "Installation requirements",
    text: "Consider your property's space and electrical setup.",
  },
  {
    label: "Warranty and support",
    text: "Review the applicable warranty and support terms for each product.",
  },
];

const orderInfo = [
  {
    title: "Delivery Information",
    description:
      "Check delivery availability, charges, and estimated delivery times for your location before ordering.",
    icon: Truck,
  },
  {
    title: "Secure Checkout",
    description: "Choose from the payment methods available at checkout.",
    icon: CreditCard,
  },
  {
    title: "Product Warranty",
    description:
      "Review the warranty terms listed for each product before making your purchase.",
    icon: ShieldCheck,
  },
  {
    title: "Order Support",
    description:
      "Contact our team if you have questions about your order, delivery, or product information.",
    icon: Headphones,
  },
];

export const faqs = [
  {
    q: "Can I Buy Solar Panels Online in Pakistan?",
    a: "Yes, you can browse available solar panels on Solamo.pk, compare their specifications, and check current prices. Delivery availability depends on the store's shipping policy and your location.",
  },
  {
    q: "What Solar Products Can I Buy from Solamo.Pk?",
    a: "You can explore available solar panels, inverters, batteries, and accessories. Other categories and complete system packages may be available depending on current inventory.",
  },
  {
    q: "How Do I Choose the Right Solar Panel?",
    a: "Consider your energy needs, available space, panel wattage, specifications, budget, and compatibility with the rest of your solar system.",
  },
  {
    q: "Which Solar Inverter Should I Buy?",
    a: "The right inverter depends on your system size, electrical requirements, battery needs, and whether you want an on-grid, off-grid, or hybrid setup. Check the specifications and seek professional guidance when needed.",
  },
  {
    q: "Can I Buy Solar Batteries Online?",
    a: "You can browse available battery products and compare their capacity, specifications, and prices. Always check compatibility with your inverter and intended system.",
  },
  {
    q: "Does Solamo.Pk Deliver Across Pakistan?",
    a: "Please check the delivery information available at checkout or contact our team to confirm service availability, charges, and estimated delivery times for your city.",
  },
];

// =============================================================
// SMALL HELPER: section header (same style as other Solamo sections)
// =============================================================
function SectionHeader({
  icon: Icon,
  title,
  subtitle,
}: {
  icon: React.ComponentType<{ className?: string }>;
  title: string;
  subtitle?: string;
}) {
  return (
    <div className="flex items-center gap-2.5">
      <div className="w-9 h-9 rounded-full bg-[#84CC16] flex items-center justify-center shrink-0">
        <Icon className="w-5 h-5 text-black" />
      </div>
      <div>
        <h2 className="text-[20px] sm:text-[23px] font-black text-[#111] leading-none">
          {title}
        </h2>
        {subtitle && (
          <p className="text-[10px] sm:text-[11px] text-gray-500 mt-1">
            {subtitle}
          </p>
        )}
      </div>
    </div>
  );
}

export default function SolamoSeoContent() {
  return (
    <section className="w-full bg-[#f5f5f5] py-5 sm:py-7 overflow-hidden">
      <div className="max-w-[1400px] mx-auto px-3 sm:px-5 lg:px-6 space-y-4">
        {/* =====================================================
            1. WHY SHOP AT SOLAMO.PK
        ===================================================== */}
        <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
          <div className="px-4 sm:px-6 lg:px-7 pt-5 pb-4 border-b border-gray-100">
            <SectionHeader
              icon={ShieldCheck}
              title="Why Shop at Solamo.pk?"
              subtitle="Buying solar equipment should be clear and convenient. We help you find the right products and make informed purchasing decisions."
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-px bg-gray-200">
            {whyShop.map((item) => {
              const Icon = item.icon;
              return (
                <div
                  key={item.title}
                  className="bg-white p-4 sm:p-5 group hover:bg-[#F7FEE7] transition"
                >
                  <div className="w-10 h-10 rounded-md bg-[#ECFCCB] flex items-center justify-center">
                    <Icon className="w-5 h-5 text-[#111]" />
                  </div>
                  <h3 className="mt-4 text-[13px] sm:text-sm font-black text-[#111] leading-tight">
                    {item.title}
                  </h3>
                  <p className="mt-2 text-[10px] sm:text-[11px] text-gray-500 leading-[1.5]">
                    {item.description}
                  </p>
                </div>
              );
            })}
          </div>
        </div>

        {/* =====================================================
            4. TRUSTED BRANDS
        ===================================================== */}
        <div className="bg-white rounded-lg border border-gray-200 px-4 sm:px-6 lg:px-7 py-5">
          <SectionHeader
            icon={Zap}
            title="Shop Trusted Solar Brands"
            subtitle="Looking for a particular brand? Browse products from available solar equipment manufacturers and compare their specifications."
          />
          <div className="mt-4 flex flex-wrap gap-2">
            {brands.map((brand) => (
              <span
                key={brand}
                className="bg-[#F7FEE7] border border-[#84CC16]/50 text-[#111] font-bold text-[10px] sm:text-xs px-3.5 py-2 rounded-full"
              >
                {brand}
              </span>
            ))}
          </div>
        </div>

        {/* =====================================================
            5. NOT SURE WHICH PRODUCTS (dark CTA, same as WhySolamo CTA)
        ===================================================== */}
        <div className="bg-[#111] rounded-lg overflow-hidden">
          <div className="px-5 sm:px-7 py-6 sm:py-7 grid grid-cols-1 lg:grid-cols-[3fr_2fr] gap-6 lg:items-center">
            <div>
              <h2 className="text-white text-lg sm:text-xl font-black">
                Not Sure Which Solar Products You Need?
              </h2>
              <p className="text-gray-400 text-[10px] sm:text-xs mt-1.5 max-w-[600px] leading-5">
                Choosing solar equipment can feel confusing when you have many
                options. Start by understanding your energy requirements,
                budget, and the type of system you want.
              </p>
              <p className="text-white text-xs font-bold mt-4">
                Before buying, consider:
              </p>
              <ul className="mt-2 space-y-2">
                {buyingChecklist.map((item) => (
                  <li key={item.label} className="flex items-start gap-2">
                    <span className="mt-[3px] w-1.5 h-1.5 rounded-full bg-[#84CC16] shrink-0" />
                    <p className="text-[10px] sm:text-xs text-gray-300 leading-5">
                      <span className="font-bold text-[#84CC16]">
                        {item.label}:
                      </span>{" "}
                      {item.text}
                    </p>
                  </li>
                ))}
              </ul>
            </div>

            <div className="lg:justify-self-end">
              <p className="text-gray-400 text-[10px] sm:text-xs mb-3 max-w-[320px] leading-5">
                Our team can help you understand product information and
                available options.
              </p>
              <Link
                href={WHATSAPP_HELP}
                className="inline-flex items-center justify-center gap-1.5 bg-[#84CC16] hover:bg-[#65A30D] text-black font-black text-[11px] sm:text-xs px-5 py-3 rounded-md transition"
              >
                Contact Our Team
                <ArrowUpRight className="w-4 h-4" />
              </Link>
            </div>
          </div>
        </div>

        {/* =====================================================
            6. SHOP ONLINE WITH CONFIDENCE
        ===================================================== */}
        <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
          <div className="px-4 sm:px-6 lg:px-7 pt-5 pb-4 border-b border-gray-100">
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
              <SectionHeader
                icon={PackageCheck}
                title="Shop Online with Confidence"
                subtitle="We want you to know what to expect when you place an order with Solamo.pk"
              />
              <Link
                href="/category/solar-panels"
                className="inline-flex items-center gap-1 text-[11px] font-bold text-[#111] hover:text-gray-600 transition"
              >
                Shop Now
                <ArrowUpRight className="w-3.5 h-3.5" />
              </Link>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-px bg-gray-200">
            {orderInfo.map((item) => {
              const Icon = item.icon;
              return (
                <div
                  key={item.title}
                  className="bg-white p-4 sm:p-5 group hover:bg-[#F7FEE7] transition"
                >
                  <div className="w-10 h-10 rounded-md bg-[#ECFCCB] flex items-center justify-center">
                    <Icon className="w-5 h-5 text-[#111]" />
                  </div>
                  <h3 className="mt-4 text-[13px] sm:text-sm font-black text-[#111] leading-tight">
                    {item.title}
                  </h3>
                  <p className="mt-2 text-[10px] sm:text-[11px] text-gray-500 leading-[1.5]">
                    {item.description}
                  </p>
                </div>
              );
            })}
          </div>
        </div>

        {/* =====================================================
            7. FAQ (native <details>, no client JS needed)
        ===================================================== */}
        <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
          <div className="px-4 sm:px-6 lg:px-7 pt-5 pb-4 border-b border-gray-100">
            <SectionHeader
              icon={ListChecks}
              title="Frequently Asked Questions (FAQs)"
            />
          </div>

          <div className="divide-y divide-gray-100">
            {faqs.map((faq) => (
              <details key={faq.q} className="group px-4 sm:px-6 lg:px-7">
                <summary className="flex items-center justify-between gap-4 py-4 cursor-pointer list-none [&::-webkit-details-marker]:hidden">
                  <h3 className="text-[13px] sm:text-sm font-black text-[#111] leading-tight">
                    {faq.q}
                  </h3>
                  <ChevronDown className="w-4 h-4 text-gray-500 shrink-0 transition-transform group-open:rotate-180" />
                </summary>
                <p className="pb-4 -mt-1 text-[11px] sm:text-xs text-gray-600 leading-5 max-w-[800px]">
                  {faq.a}
                </p>
              </details>
            ))}
          </div>
        </div>

        {/* =====================================================
            8. FINAL CTA
        ===================================================== */}
        <div className="bg-[#F7FEE7] border-2 border-[#84CC16]/60 rounded-2xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center md:justify-between gap-5">
          <div>
            <h2 className="text-lg sm:text-xl font-black text-[#111]">
              Ready to Find Your Solar Products?
            </h2>
            <p className="mt-1.5 text-[11px] sm:text-xs text-gray-600 leading-5 max-w-[640px]">
              Explore solar panels, inverters, batteries, and accessories in one
              place. Compare available options, review product details, and find
              equipment that suits your energy needs. Start shopping today with
              Solamo.pk.
            </p>
          </div>
          <Link
            href="/category/solar-panels"
            className="shrink-0 inline-flex items-center justify-center gap-1.5 bg-[#84CC16] hover:bg-[#65A30D] text-black font-black text-[11px] sm:text-xs px-6 py-3 rounded-md transition"
          >
            Start Shopping
            <ArrowUpRight className="w-4 h-4" />
          </Link>
        </div>
      </div>
    </section>
  );
}