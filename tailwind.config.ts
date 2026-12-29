import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        gs: {
          // Gulsera Brand & Colour Guide (Dec 2026). Follow strictly.
          burgundy: "#790D36", // logo, brand panels, top bar only (about 2%)
          pink: "#D81B60", // shopping actions and offers: Add to Bag, Shop Now, Checkout, discounts
          pinkHover: "#C2185B", // hover on pink buttons
          ink: "#111111", // text, headings, icons
          muted: "#666666", // secondary text
          ivory: "#F5F5F5", // sections and cards
          border: "#E5E5E5", // borders and dividers
          blush: "#FCE4EC", // discount background
          green: "#15803D", // in stock text
        },
      },
      fontFamily: {
        sans: ["var(--font-albert-sans)", "sans-serif"],
        josefin: ["var(--font-josefin)", "sans-serif"],
        inter: ["Inter", "system-ui", "sans-serif"],
        // Playfair Display only on promotional banners (hero, campaigns, collections, sell banner). Inter everywhere else.
        promo: ["'Playfair Display'", "Georgia", "serif"],
      },
    },
  },
  plugins: [],
};
export default config;
