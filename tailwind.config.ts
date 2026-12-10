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
          burgundy: "#790C36",
          deep: "#590A29",
          blush: "#F9EDEF",
          ivory: "#F8F3EF",
          rose: "#DDBFC4",
          ink: "#202020",
          muted: "#666166",
          border: "#E8E3E3",
        },
        solamo: {
          green: "#79B900",
          darkGreen: "#5f9200",
          lightGreen: "#f2f9e6",
          ink: "#172217",
          gray: "#5b6660",
          border: "#e8ebe4",
        },
      },
      fontFamily: {
        sans: ["var(--font-albert-sans)", "sans-serif"],
        josefin: ["var(--font-josefin)", "sans-serif"],
        inter: ["Inter", "system-ui", "sans-serif"],
        serif: ["'Playfair Display'", "Georgia", "serif"],
      },
    },
  },
  plugins: [],
};
export default config;
