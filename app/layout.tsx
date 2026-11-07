import type { Metadata } from "next";
import { Albert_Sans, Josefin_Sans } from "next/font/google";
import "./globals.css";
import { CityProvider } from "./context/CityContext";
import Script from "next/script";

const albertSans = Albert_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700", "800"],
  display: "swap",
  variable: "--font-albert-sans",
});

const josefinSans = Josefin_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
  display: "swap",
  variable: "--font-josefin",
});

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
    <html
      lang="en-US"
      className={`${albertSans.variable} ${josefinSans.variable}`}
    >
      <head>
        <meta name="google-site-verification" content="KVCj_2ddzQNrDQ_Xn1ky1e7Kuae5Q75UW38ivvcOxgM" />
        <meta name="msvalidate.01" content="9DDC79ECB9BA4429E27922E0A99CA491" />

        {/* <!-- Google tag (gtag.js) --> */}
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