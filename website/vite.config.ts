import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// GitHub Pages serves the site from /barberpass/; Vercel serves it from /.
export default defineConfig({
  plugins: [react()],
  base: process.env.VERCEL ? "/" : "/barberpass/",
});
