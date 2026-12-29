import type { Metadata, Viewport } from "next";
import Script from "next/script";
import "./globals.css";
import { ShopProvider } from "@/lib/gulsera/shop";

const GTM_ID = "GTM-WVFTKMP3";

export const metadata: Metadata = {
  title: { default: "Gulsera | Women's Fashion Marketplace", template: "%s | Gulsera" },
  description:
    "Shop kurtis, co-ords, dresses, abayas and eastern wear from independent boutiques and brands on Gulsera.",
  verification: {
    google: "8mVh2VexvvXi-04OqyLvqfesUwlA2kS1E4FRXG2dYYo",
    other: { "msvalidate.01": "9DDC79ECB9BA4429E27922E0A99CA491" },
  },
};

export const viewport: Viewport = {
  themeColor: "#790D36",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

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
        <noscript>
          <iframe
            src={`https://www.googletagmanager.com/ns.html?id=${GTM_ID}`}
            height="0"
            width="0"
            style={{ display: "none", visibility: "hidden" }}
          />
        </noscript>

        <Script id="gtm" strategy="afterInteractive">
          {`(function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start':new Date().getTime(),event:'gtm.js'});
var f=d.getElementsByTagName(s)[0],j=d.createElement(s),dl=l!='dataLayer'?'&l='+l:'';
j.async=true;j.src='https://www.googletagmanager.com/gtm.js?id='+i+dl;
f.parentNode.insertBefore(j,f);})(window,document,'script','dataLayer','${GTM_ID}');`}
        </Script>

        <ShopProvider>{children}</ShopProvider>
      </body>
    </html>
  );
}