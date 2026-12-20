import * as React from "react";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "../../lib/utils";
const buttonVariants = cva("inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-xl text-sm font-semibold transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:opacity-50", {
  variants: {
    variant: { default: "bg-primary text-primary-foreground shadow-[0_8px_24px_rgba(199,163,106,.16)] hover:bg-[#d9b77e] hover:-translate-y-0.5", outline: "border border-border bg-transparent text-foreground hover:border-primary/60 hover:bg-primary/5", ghost: "text-muted-foreground hover:bg-white/5 hover:text-foreground", secondary: "bg-white/7 text-foreground hover:bg-white/12", destructive: "bg-red-500/10 text-red-300 hover:bg-red-500/20" },
    size: { default: "h-11 px-5", sm: "h-9 rounded-lg px-3 text-xs", lg: "h-13 px-7 text-sm", icon: "h-10 w-10" }
  }, defaultVariants: { variant: "default", size: "default" }
});
export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement>, VariantProps<typeof buttonVariants> {}
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(({ className, variant, size, ...props }, ref) => <button ref={ref} className={cn(buttonVariants({ variant, size, className }))} {...props} />);
Button.displayName = "Button";