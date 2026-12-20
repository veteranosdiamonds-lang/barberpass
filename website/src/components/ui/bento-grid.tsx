import type { ComponentPropsWithoutRef, ReactNode } from "react";
import type { LucideIcon } from "lucide-react";
import { ArrowUpRight } from "lucide-react";
import { cn } from "../../lib/utils";

interface BentoGridProps extends ComponentPropsWithoutRef<"div"> {
  children: ReactNode;
  className?: string;
}
interface BentoCardProps extends ComponentPropsWithoutRef<"article"> {
  name: string;
  description: string;
  Icon: LucideIcon;
  price: string;
  duration: string;
  className?: string;
  accent?: string;
}
export function BentoGrid({ children, className, ...props }: BentoGridProps) {
  return <div className={cn("magic-bento-grid grid w-full grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3", className)} {...props}>{children}</div>;
}
export function BentoCard({ name, description, Icon, price, duration, className, accent = "gold", ...props }: BentoCardProps) {
  return (
    <article className={cn("magic-bento-card group relative isolate flex min-h-[220px] flex-col justify-between overflow-hidden rounded-2xl border border-white/[.09] bg-[#15140f] p-6 transition-all duration-500 hover:-translate-y-1 hover:border-[#c7a36a]/50 hover:shadow-[0_18px_55px_rgba(0,0,0,.24)]", className)} {...props}>
      <div aria-hidden="true" className={cn("pointer-events-none absolute -right-12 -top-16 h-48 w-48 rounded-full blur-3xl transition-opacity duration-500 group-hover:opacity-80", accent === "soft" ? "bg-[#c7a36a]/[.09]" : "bg-[#c7a36a]/[.14]")} />
      <div className="relative z-10 flex items-start justify-between">
        <div className="grid h-11 w-11 place-items-center rounded-xl border border-[#c7a36a]/25 bg-[#c7a36a]/10 text-[#d8b77e] transition-transform duration-500 group-hover:rotate-[-6deg] group-hover:scale-105"><Icon size={20} strokeWidth={1.6}/></div>
        <span className="rounded-full border border-white/10 px-3 py-1 text-[9px] tracking-[.12em] text-[#a79a84]">{duration}</span>
      </div>
      <div className="relative z-10 mt-8">
        <h3 className="font-display text-lg font-bold text-[#eee8dc]">{name}</h3>
        <p className="mt-2 max-w-sm text-xs leading-6 text-[#9d9588]">{description}</p>
        <div className="mt-5 flex items-center justify-between border-t border-white/[.08] pt-4">
          <span className="text-[9px] tracking-[.16em] text-[#8d806b]">DESDE</span>
          <div className="flex items-center gap-2 font-display text-xl font-bold text-[#d7b77e]">{price}<ArrowUpRight size={15} className="text-[#9d835b] transition-transform duration-300 group-hover:-translate-y-0.5 group-hover:translate-x-0.5"/></div>
        </div>
      </div>
    </article>
  );
}
