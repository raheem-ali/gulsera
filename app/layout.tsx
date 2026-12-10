import type { Metadata } from "next";
import "./globals.css";
import { CityProvider } from "./context/CityContext";
import Script from "next/script";

export const metadata: Metadata = {
  title: "Solar Company in Karachi | Solamo Energy",
  description:
    "Trusted solar company in Karachi for home, commercial, industrial and agricultural solar systems, net metering, batteries and EV charging.",
  icons: {
    icon: "https://solamoenergy.com/wp-content/uploads/2026/05/cropped-For-light-mode-32x32.png",
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en-US">
      <head>
        <meta
          name="google-site-verification"
          content="KVCj_2ddzQNrDQ_Xn1ky1e7Kuae5Q75UW38ivvcOxgM"
        />
        <meta name="msvalidate.01" content="9DDC79ECB9BA4429E27922E0A99CA491" />

        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Albert+Sans:wght@400;500;600;700;800&family=Josefin+Sans:wght@400;500;600;700&display=swap"
          rel="stylesheet"
        />

        {/* Google tag (gtag.js) */}
        <Script
          src="https://www.googletagmanager.com/gtag/js?id=G-YR81EY278L"
          strategy="afterInteractive"
        />
        <Script id="gtag-init" strategy="afterInteractive">
          {`
            window.dataLayer = window.dataLayer || [];
            function gtag(){dataLayer.push(arguments);}
            gtag('js', new Date());
            gtag('config', 'G-YR81EY278L');
          `}
        </Script>
      </head>
      <body className="font-sans antialiased">
        <CityProvider>{children}</CityProvider>
      </body>
    </html>
  );
}