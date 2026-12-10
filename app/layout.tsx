import type { Metadata, Viewport } from "next";
import "./globals.css";
import { CityProvider } from "./context/CityContext";
import { ShopProvider } from "@/lib/gulsera/shop";

export const metadata: Metadata = {
  title: { default: "Gulsera | Women's Fashion Marketplace", template: "%s | Gulsera" },
  description: "Shop kurtis, co-ords, dresses, abayas and eastern wear from independent boutiques and brands on Gulsera.",
};

export const viewport: Viewport = { themeColor: "#790C36", width: "device-width", initialScale: 1, viewportFit: "cover" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:wght@400;500;600&family=Albert+Sans:wght@400;500;600;700;800&family=Josefin+Sans:wght@400;500;600;700&display=swap"
          rel="stylesheet"
        />
      </head>
      <body className="font-inter antialiased bg-white text-gs-ink">
        <CityProvider>
          <ShopProvider>{children}</ShopProvider>
        </CityProvider>
      </body>
    </html>
  );
}
