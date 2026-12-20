import tailwindcssAnimate from "tailwindcss-animate";

/** @type {import('tailwindcss').Config} */
export default {
  darkMode: ["class"],
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: { extend: {
    colors: {
      background: "hsl(var(--background))", foreground: "hsl(var(--foreground))",
      card: "hsl(var(--card))", "card-foreground": "hsl(var(--card-foreground))",
      primary: "hsl(var(--primary))", "primary-foreground": "hsl(var(--primary-foreground))",
      muted: "hsl(var(--muted))", "muted-foreground": "hsl(var(--muted-foreground))",
      border: "hsl(var(--border))", input: "hsl(var(--input))", ring: "hsl(var(--ring))"
    },
    borderRadius: { xl: "var(--radius)", lg: "calc(var(--radius) - 2px)", md: "calc(var(--radius) - 4px)" },
    fontFamily: { sans: ["Manrope", "sans-serif"], display: ["Manrope", "sans-serif"], editorial: ["Playfair Display", "serif"] }
  }},
  plugins: [tailwindcssAnimate]
};