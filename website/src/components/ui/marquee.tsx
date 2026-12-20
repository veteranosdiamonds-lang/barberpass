import type { ComponentPropsWithoutRef, ReactNode } from "react";
import { cn } from "../../lib/utils";

interface MarqueeProps extends ComponentPropsWithoutRef<"div"> {
  children: ReactNode;
  reverse?: boolean;
  pauseOnHover?: boolean;
  repeat?: number;
  className?: string;
}
export function Marquee({ children, reverse = false, pauseOnHover = true, repeat = 2, className, ...props }: MarqueeProps) {
  const copies = Math.max(2, Math.min(4, Math.floor(repeat)));
  return (
    <div {...props} className={cn("magic-marquee group flex overflow-hidden [--marquee-duration:36s]", pauseOnHover && "magic-marquee-pause", className)}>
      <div className={cn("magic-marquee-track flex w-max shrink-0 items-center gap-4 pr-4", reverse && "magic-marquee-reverse")} style={{ animationDuration: "var(--marquee-duration)" }}>
        {Array.from({ length: copies }, (_, index) => <div key={index} aria-hidden={index > 0 || undefined} className="flex shrink-0 items-center gap-4">{children}</div>)}
      </div>
    </div>
  );
}
