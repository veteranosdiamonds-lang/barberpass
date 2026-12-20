import type { ComponentPropsWithoutRef, ReactNode } from "react";
import { motion } from "motion/react";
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
}
export function BentoGrid({ children, className, ...props }: BentoGridProps) {
  return <div className={cn("magic-bento-grid grid w-full grid-cols-1", className)} {...props}>{children}</div>;
}
export function BentoCard({ name, description, Icon, price, duration, className, ...props }: BentoCardProps) {
  return (
    <motion.article className={cn("magic-bento-card group flex flex-col gap-3 border-b border-white/10 py-6 last:border-b-0", className)} initial={{ opacity: 0, y: 14 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true, amount: 0.2 }} whileHover={{ y: -4 }} transition={{ type: "spring", stiffness: 320, damping: 25, mass: 0.8, bounce: 0.1 }} {...props}>
      <div className="flex items-center justify-between gap-4">
        <div className="flex min-w-0 items-center gap-3">
          <Icon aria-hidden="true" size={17} strokeWidth={1.7} className="shrink-0 text-[#c7a36a]" />
          <h3 className="font-display text-lg font-semibold text-[#eee8dc]">{name}</h3>
        </div>
        <span className="shrink-0 text-[10px] tracking-[.12em] text-[#b99a68]">{duration}</span>
      </div>
      <p className="max-w-[62ch] text-[13px] leading-6 text-[#b7ad9c]">{description}</p>
      <div className="flex items-center justify-between gap-4 pt-1">
        <span className="text-[9px] tracking-[.16em] text-[#b7ad9c]">DESDE</span>
        <div className="flex items-center gap-2 font-display text-xl font-semibold text-[#d7b77e]">{price}<ArrowUpRight size={15} aria-hidden="true" /></div>
      </div>
    </motion.article>
  );
}
