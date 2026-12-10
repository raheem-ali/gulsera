"use client";

import React, { useRef } from "react";
import Link from "next/link";
import { Swiper, SwiperRef, SwiperSlide } from "swiper/react";
import { Pagination, Autoplay } from "swiper/modules";
import {
  ArrowLeft,
  ArrowRight,
  ArrowUpRight,
  BatteryCharging,
  Smartphone,
  Sun,
  Zap,
} from "lucide-react";

// @ts-ignore Swiper CSS is handled by the app's bundler.
import "swiper/css";
// @ts-ignore Swiper CSS is handled by the app's bundler.
import "swiper/css/pagination";

// =============================================================
// HERO SLIDES DATA
// Each slide = one banner in the carousel (noon-style rotating hero)
// The first slide holds the main SEO heading (rendered as <h1>).
// =============================================================

type HeroSlide = {
  badge: string;
  heading: React.ReactNode;
  description: string;
  primaryCta: { label: string; href: string };
  secondaryCta?: { label: string; href: string };
  media: string;
  mediaType: "video" | "image";
  compact?: boolean; // smaller heading for long titles
};

const VIDEO = "https://solamoenergy.com/wp-content/uploads/2026/05/Karachi-1.mp4";
const QUOTE_LINK =
  "https://wa.me/923141349717?text=Hello%2C%20I%20would%20like%20to%20get%20a%20free%20quote%20for%20Solamo%20Energy%20solar%20systems%20and%20installation%20services.";

const heroSlides: HeroSlide[] = [
  // ---------- NEW SEO SLIDES ----------
  {
    badge: "Solamo.pk",
    compact: true,
    heading: (
      <>
        Buy <span className="text-[#84CC16]">Solar Panels, Inverters &amp; Batteries</span>{" "}
        Online in Pakistan
      </>
    ),
    description:
      "Find the right solar panels, inverters, batteries, and accessories for your energy needs. Explore available products, compare specifications, and check prices in one place. Whether you are planning a home solar system or buying equipment for a business, Solamo.pk helps you shop with confidence.",
    primaryCta: { label: "Shop Solar Products", href: "/category/solar-panels" },
    media: VIDEO,
    mediaType: "video",
  },
  {
    badge: "About Us",
    heading: (
      <>
        About <span className="text-[#84CC16]">Solamo.pk</span>
      </>
    ),
    description:
      "Solamo.pk helps customers explore solar products online. Our goal is to make it easier to compare equipment, understand product specifications, and shop with confidence.",
    primaryCta: { label: "Explore Products", href: "/category/solar-panels" },
    media: VIDEO,
    mediaType: "video",
  },
  {
    badge: "Shop Online",
    heading: (
      <>
        Find the <span className="text-[#84CC16]">Solar Products</span> You Need
      </>
    ),
    description:
      "Explore our product categories and find the equipment that suits your requirements and budget.",
    primaryCta: { label: "Shop Solar Panels", href: "/category/solar-panels" },
    secondaryCta: { label: "Shop Batteries", href: "/category/batteries" },
    media: VIDEO,
    mediaType: "video",
  },

  // ---------- EXISTING SLIDES ----------
  {
    badge: "Karachi's #1 Partner",
    heading: (
      <>
        <span className="text-[#84CC16]">Pakistan&apos;s</span> Most Trusted
        Solar Energy Company
      </>
    ),
    description:
      "Cut your electricity bills by up to 80%. Premium solar solutions for homes, businesses, farms & industries across Karachi.",
    primaryCta: { label: "Get Free Quote", href: QUOTE_LINK },
    media: VIDEO,
    mediaType: "video",
  },
  {
    badge: "Free Service",
    heading: (
      <>
        Get a Free <span className="text-[#84CC16]">Site Assessment</span>
      </>
    ),
    description:
      "Our team visits your location, evaluates your roof and power needs, and gives you a custom system recommendation, no cost, no obligation.",
    primaryCta: { label: "Book Free Assessment", href: QUOTE_LINK },
    media: VIDEO,
    mediaType: "video",
  },
  {
    badge: "Aftercare",
    heading: (
      <>
        Keep Your System Running at{" "}
        <span className="text-[#84CC16]">Full Output</span>
      </>
    ),
    description:
      "Dust and grime can cut solar output by up to 20%. Book professional cleaning and maintenance to protect your investment.",
    primaryCta: { label: "Book Maintenance Visit", href: QUOTE_LINK },
    media: VIDEO,
    mediaType: "video",
  },
];

// =============================================================
// PRODUCT CATEGORY CARDS (shown in the "More reasons" / "In focus" blocks)
// =============================================================
const categoryCards = [
  {
    badge: "BATTERY",
    title: "Solar Batteries",
    description:
      "Explore battery options for energy storage and backup power. Check capacity, compatibility, and product details.",
    cta: "Shop Batteries",
    href: "/category/batteries",
    bg: "bg-[#fff0d8]",
    icon: BatteryCharging,
    iconColor: "text-gray-700",
  },
  {
    badge: "INVERTER",
    title: "Solar Inverters",
    description:
      "Find inverter options for different solar setups. Compare features and specifications before making your choice.",
    cta: "Shop Inverters",
    href: "/category/inverters",
    bg: "bg-[#e8f1ff]",
    icon: Zap,
    iconColor: "text-[#2563eb]",
  },
  {
    badge: "PANEL",
    title: "Solar Panels",
    description:
      "Explore solar panels from available brands. Compare wattage, technology, specifications, and prices to find the right option.",
    cta: "Shop Solar Panels",
    href: "/category/solar-panels",
    bg: "bg-[#e6f8d7]",
    icon: Sun,
    iconColor: "text-[#65A30D]",
  },
  {
    badge: "POWER BANK",
    title: "Solar Power Banks",
    // NOTE: your original copy here talked about EV chargers; this is the power bank version.
    description:
      "Explore portable power banks for charging and backup on the go. Check capacity, output, and product details.",
    cta: "Shop Power Banks",
    href: "/category/power-banks",
    bg: "bg-[#fff1d4]",
    icon: Smartphone,
    iconColor: "text-gray-700",
  },
];

function CategoryCard({ card }: { card: (typeof categoryCards)[number] }) {
  const Icon = card.icon;
  return (
    <Link
      href={card.href}
      className={`relative min-h-[235px] lg:h-[235px] rounded-lg overflow-hidden ${card.bg} group`}
    >
      <div className="p-3 sm:p-4 relative z-10 h-full flex flex-col">
        <span className="w-fit bg-black text-[#84CC16] text-[7px] sm:text-[8px] font-bold px-2 py-1 rounded">
          {card.badge}
        </span>
        <h3 className="mt-2 text-[14px] sm:text-[15px] font-black leading-tight">
          {card.title}
        </h3>
        <p className="mt-2 text-[8px] sm:text-[9px] text-gray-600 leading-[1.5]">
          {card.description}
        </p>
        <span className="mt-auto w-fit bg-[#84CC16] text-black font-bold text-[9px] sm:text-[10px] px-3 py-1.5 rounded-md inline-flex items-center gap-1 group-hover:bg-[#65A30D] transition">
          {card.cta}
          <ArrowUpRight className="w-3 h-3" />
        </span>
      </div>
      <div className="absolute right-[-22px] bottom-[-22px] w-[95px] h-[95px] rounded-full bg-white/60 flex items-center justify-center group-hover:scale-105 transition">
        <Icon className={`w-10 h-10 ${card.iconColor}`} strokeWidth={1.3} />
      </div>
    </Link>
  );
}

export default function SolamoHero() {
  const categoryRef = useRef<HTMLDivElement>(null);
  const heroSliderRef = useRef<SwiperRef>(null);

  const categories = [
    { title: "Solar Panels", icon: Sun, href: "category/solar-panels", bg: "bg-[#ffe9df]" },
    {
      title: "Batteries",
      icon: BatteryCharging,
      href: "category/batteries",
      bg: "bg-[#e5f5e8]",
    },
    {
      title: "Power Banks",
      icon: Smartphone,
      href: "category/power-banks",
      bg: "bg-[#fff1d4]",
    },
    {
      title: "Inverters",
      icon: Zap,
      href: "category/inverters",
      bg: "bg-[#e8f1ff]",
    },
  ];

  const scrollCategories = (direction: "left" | "right") => {
    if (!categoryRef.current) return;
    categoryRef.current.scrollBy({
      left: direction === "left" ? -320 : 320,
      behavior: "smooth",
    });
  };

  return (
    <section className="w-full bg-[#f5f5f5] overflow-hidden">
      <div className="max-w-[1400px] mx-auto px-3 sm:px-5 lg:px-6 pt-2 pb-5">
        {/* =========================================================
            1. PROMOTION BAR
        ========================================================= */}
        <div
          className="
            min-h-[42px] sm:min-h-[44px] bg-[#2563eb] rounded-md
            flex items-center justify-between gap-3
            px-3 sm:px-5 lg:px-6 py-2 mb-2
          "
        >
          <div className="flex items-center gap-2 sm:gap-3 min-w-0">
            <span className="shrink-0 bg-white text-[#2563eb] font-black text-[10px] sm:text-xs px-2.5 sm:px-3 py-1 rounded">
              SOLAMO
            </span>
            <span className="text-white font-extrabold text-[10px] sm:text-sm truncate">
              Free Site Assessment
            </span>
            <span className="hidden md:inline text-blue-100 text-xs">
              Get a complete solar assessment for your home or business
            </span>
          </div>

          <Link
            href={QUOTE_LINK}
            className="shrink-0 bg-[#84CC16] text-black font-bold text-[9px] sm:text-xs px-3 sm:px-5 py-1.5 rounded-md whitespace-nowrap hover:bg-[#65A30D] transition"
          >
            Get Free Quote
          </Link>
        </div>

        {/* =========================================================
            2. HERO CAROUSEL + FEATURE CARD
        ========================================================= */}
        <div className="grid grid-cols-1 md:grid-cols-[7fr_3fr] gap-0 overflow-hidden rounded-lg">
          {/* LEFT: CAROUSEL */}
          <div className="relative overflow-hidden group">
            <button
              type="button"
              aria-label="Previous slide"
              onClick={() => heroSliderRef.current?.swiper?.slidePrev()}
              className="
                absolute left-2 sm:left-3 top-1/2 -translate-y-1/2 z-30
                w-9 h-9 sm:w-10 sm:h-10 rounded-full bg-white/90 shadow-md
                flex items-center justify-center
                opacity-0 group-hover:opacity-100 transition
                hover:bg-white
              "
            >
              <ArrowLeft className="w-5 h-5 text-black" />
            </button>

            <button
              type="button"
              aria-label="Next slide"
              onClick={() => heroSliderRef.current?.swiper?.slideNext()}
              className="
                absolute right-2 sm:right-3 top-1/2 -translate-y-1/2 z-30
                w-9 h-9 sm:w-10 sm:h-10 rounded-full bg-white/90 shadow-md
                flex items-center justify-center
                opacity-0 group-hover:opacity-100 transition
                hover:bg-white
              "
            >
              <ArrowRight className="w-5 h-5 text-black" />
            </button>

            <Swiper
              ref={heroSliderRef}
              modules={[Pagination, Autoplay]}
              slidesPerView={1}
              loop
              autoplay={{ delay: 5500, disableOnInteraction: false }}
              pagination={{ clickable: true, el: ".hero-pagination" }}
              className="w-full"
            >
              {heroSlides.map((slide, i) => {
                // Only the first slide is the page's <h1>; others are <h2>
                const Heading = i === 0 ? "h1" : "h2";
                return (
                  <SwiperSlide key={i}>
                    <div
                      className="
                        relative overflow-hidden bg-black
                        min-h-[360px] sm:min-h-[380px] md:h-[300px] md:min-h-0
                      "
                    >
                      {slide.mediaType === "video" ? (
                        <video
                          autoPlay
                          muted
                          loop
                          playsInline
                          preload="metadata"
                          className="absolute inset-0 w-full h-full object-cover"
                          src={slide.media}
                        />
                      ) : (
                        // eslint-disable-next-line @next/next/no-img-element
                        <img
                          src={slide.media}
                          alt=""
                          className="absolute inset-0 w-full h-full object-cover"
                        />
                      )}

                      <div className="absolute inset-0 bg-black/40" />
                      <div className="absolute inset-0 bg-gradient-to-r from-black/80 via-black/40 to-transparent" />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-transparent" />

                      <div className="relative z-10 h-full flex flex-col justify-center px-5 sm:px-8 lg:px-10 xl:px-12 py-8 md:py-5">
                        <span
                          className="
                            w-fit inline-flex items-center gap-1.5 bg-[#84CC16] text-black
                            font-bold text-[8px] sm:text-[10px] px-2.5 sm:px-3 py-1.5
                            rounded-full mb-3
                          "
                        >
                          <Zap className="w-3 h-3 fill-black shrink-0" />
                          {slide.badge}
                        </span>

                        <Heading
                          className={`
                            text-white font-black leading-[1.04] max-w-[700px]
                            ${
                              slide.compact
                                ? "text-[24px] sm:text-[30px] md:text-[26px] lg:text-[32px] xl:text-[36px]"
                                : "text-[28px] sm:text-[34px] md:text-[32px] lg:text-[40px] xl:text-[44px]"
                            }
                          `}
                        >
                          {slide.heading}
                        </Heading>

                        <p
                          className={`text-gray-100 text-[10px] sm:text-xs lg:text-sm mt-3 leading-5 ${
                            slide.compact ? "max-w-[700px]" : "max-w-[580px]"
                          }`}
                        >
                          {slide.description}
                        </p>

                        <div className="flex flex-wrap items-center gap-2 mt-4">
                          <Link
                            href={slide.primaryCta.href}
                            className="
                              min-h-[38px] bg-[#84CC16] text-black font-bold text-[10px] sm:text-xs
                              px-3.5 sm:px-4 py-2.5 rounded-md flex items-center justify-center gap-1
                              hover:bg-[#65A30D] transition
                            "
                          >
                            {slide.primaryCta.label}
                            <ArrowUpRight className="w-3.5 h-3.5" />
                          </Link>

                          {slide.secondaryCta && (
                            <Link
                              href={slide.secondaryCta.href}
                              className="
                                min-h-[38px] bg-white/15 border border-white/40 backdrop-blur-sm
                                text-white font-bold text-[10px] sm:text-xs px-3.5 sm:px-4 py-2.5
                                rounded-md flex items-center justify-center hover:bg-white/25 transition
                              "
                            >
                              {slide.secondaryCta.label}
                            </Link>
                          )}
                        </div>
                      </div>
                    </div>
                  </SwiperSlide>
                );
              })}
            </Swiper>

            <div className="hero-pagination absolute bottom-3 left-1/2 -translate-x-1/2 z-30 flex gap-1.5" />
          </div>

          {/* RIGHT: FEATURE CARD (static) */}
          <div
            className="
              hidden md:block relative overflow-hidden bg-[#F7FEE7]
              min-h-[300px] sm:min-h-[310px] md:h-[300px] md:min-h-0
            "
          >
            <div className="absolute right-[-45px] top-[-50px] w-[170px] h-[170px] sm:w-[190px] sm:h-[190px] rounded-full bg-[#84CC16]/40" />
            <div className="absolute right-5 top-6 opacity-[0.12]">
              <Sun
                className="w-[80px] h-[80px] sm:w-[90px] sm:h-[90px]"
                strokeWidth={1}
              />
            </div>

            <div className="relative z-10 h-full px-5 sm:px-7 py-5 flex flex-col justify-between">
              <div>
                <span className="inline-block bg-black text-[#84CC16] font-bold text-[8px] sm:text-[9px] px-2.5 py-1 rounded">
                  FEATURED
                </span>

                <h2 className="mt-3 text-[24px] sm:text-[27px] lg:text-[29px] font-black leading-[1.02] text-black max-w-[300px]">
                  Every Solar Setup.
                  <br />
                  One Place.
                </h2>

                <p className="mt-3 text-[10px] sm:text-xs text-gray-600 leading-4 max-w-[300px]">
                  Inverters, batteries, solar panels and complete hybrid
                  solutions.
                </p>
              </div>

              <div className="mt-5">
                <div className="bg-white rounded-lg p-2.5 sm:p-3 text-center shadow-sm mb-2.5">
                  <p className="text-[8px] sm:text-[10px] text-gray-500 font-semibold uppercase">
                    Installation Warranty
                  </p>
                  <p className="text-lg sm:text-xl font-black text-black mt-0.5">
                    5+ Years
                  </p>
                </div>

                <Link
                  href="https://wa.me/923141349717?text=Hello%2C%20I%20would%20like%20to%20book%20a%20Free%20Site%20Assessment%20for%20my%20home%20or%20business%20with%20Solamo%20Energy."
                  className="
                    w-full min-h-[40px] bg-black text-[#84CC16] rounded-md
                    flex items-center justify-center gap-1 font-bold text-[10px] sm:text-xs
                    hover:bg-gray-900 transition
                  "
                >
                  Free Site Assessment
                  <ArrowUpRight className="w-3.5 h-3.5" />
                </Link>
              </div>
            </div>
          </div>
        </div>

        {/* =========================================================
            3. CATEGORY ROW
        ========================================================= */}
        <div className="relative bg-white mt-2 rounded-lg overflow-hidden">
          <button
            type="button"
            aria-label="Previous categories"
            onClick={() => scrollCategories("left")}
            className="
              absolute left-1 sm:left-2 top-1/2 -translate-y-1/2 z-20
              w-8 h-8 sm:w-9 sm:h-9 bg-white border border-gray-200 rounded-full
              shadow-md flex items-center justify-center hover:bg-gray-50 transition
            "
          >
            <ArrowLeft className="w-4 h-4 text-gray-600" />
          </button>

          <div
            ref={categoryRef}
            className="px-10 sm:px-12 py-3 overflow-x-auto scrollbar-hide scroll-smooth"
          >
            <div className="flex items-start justify-start gap-3 sm:gap-4 min-w-max">
              {categories.map((category) => {
                const Icon = category.icon;
                return (
                  <Link
                    href={category.href}
                    key={category.title}
                    className="w-[78px] sm:w-[90px] md:w-[94px] shrink-0 flex flex-col items-center group"
                  >
                    <div
                      className={`
                        w-[64px] h-[64px] sm:w-[76px] sm:h-[76px] md:w-[82px] md:h-[82px]
                        rounded-[18px] sm:rounded-[20px] ${category.bg}
                        flex items-center justify-center overflow-hidden
                        transition-transform duration-200 group-hover:scale-105
                      `}
                    >
                      <Icon
                        className="w-8 h-8 sm:w-9 sm:h-9 md:w-10 md:h-10 text-[#252525]"
                        strokeWidth={1.6}
                      />
                    </div>
                    <span className="mt-2 text-[9px] sm:text-[10px] md:text-[11px] font-medium text-[#222] text-center leading-[1.15]">
                      {category.title}
                    </span>
                  </Link>
                );
              })}
            </div>
          </div>

          <button
            type="button"
            aria-label="Next categories"
            onClick={() => scrollCategories("right")}
            className="
              absolute right-1 sm:right-2 top-1/2 -translate-y-1/2 z-20
              w-8 h-8 sm:w-9 sm:h-9 bg-white border border-gray-200 rounded-full
              shadow-md flex items-center justify-center hover:bg-gray-50 transition
            "
          >
            <ArrowRight className="w-4 h-4 text-gray-600" />
          </button>
        </div>

        {/* =========================================================
            4. CONTENT MODULES (same 3-column layout as before)
            Left: 2 category cards | Center: video | Right: 2 category cards
        ========================================================= */}
        <div className="hidden md:grid mt-4 grid-cols-1 lg:grid-cols-3 gap-4">
          {/* LEFT */}
          <div>
            <h2 className="text-[19px] sm:text-[21px] lg:text-[22px] font-bold text-[#111] mb-3 px-1">
              More reasons to go solar
            </h2>

            <div className="grid grid-cols-2 gap-2.5 sm:gap-3">
              <CategoryCard card={categoryCards[0]} />
              <CategoryCard card={categoryCards[1]} />
            </div>
          </div>

          {/* CENTER FEATURE */}
          <div className="relative min-h-[200px] sm:min-h-[220px] lg:h-[235px] lg:min-h-0 lg:mt-[39px] rounded-lg overflow-hidden bg-black">
            <video
              autoPlay
              muted
              loop
              playsInline
              preload="metadata"
              className="absolute inset-0 w-full h-full object-cover"
              src={VIDEO}
            />
            <div className="absolute inset-0 bg-black/45" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-black/20 to-transparent" />

            <div className="relative z-10 h-full p-5 flex flex-col justify-end">
              <span className="text-[#84CC16] text-[9px] font-bold uppercase">
                Solamo Energy
              </span>
              <h2 className="text-white text-[21px] sm:text-[23px] font-black leading-tight mt-1">
                Power your home
                <br />
                with solar.
              </h2>
              <Link
                href={QUOTE_LINK}
                className="w-fit mt-3 bg-[#84CC16] text-black font-bold text-[10px] px-4 py-2 rounded-md flex items-center gap-1 hover:bg-[#65A30D] transition"
              >
                Get Free Quote
                <ArrowUpRight className="w-3 h-3" />
              </Link>
            </div>
          </div>

          {/* RIGHT */}
          <div>
            <h2 className="text-[19px] sm:text-[21px] lg:text-[22px] font-bold text-[#111] mb-3 px-1">
              In focus
            </h2>

            <div className="grid grid-cols-2 gap-2.5 sm:gap-3">
              <CategoryCard card={categoryCards[2]} />
              <CategoryCard card={categoryCards[3]} />
            </div>
          </div>
        </div>
      </div>

      <style jsx global>{`
        .hero-pagination .swiper-pagination-bullet {
          width: 7px;
          height: 7px;
          border-radius: 999px;
          background: rgba(255, 255, 255, 0.5);
          opacity: 1;
          transition: all 0.2s ease;
        }
        .hero-pagination .swiper-pagination-bullet-active {
          width: 20px;
          background: #84cc16;
        }
      `}</style>
    </section>
  );
}