import * as React from "react";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "../../lib/utils";

const buttonVariants = cva(
  "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-full text-sm font-semibold tracking-[-.01em] transition-[transform,background-color,border-color,color] duration-200 ease-[cubic-bezier(.22,1,.36,1)] active:translate-y-px active:scale-[.985] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:pointer-events-none disabled:opacity-50",
  {
    variants: {
      variant: {
        default: "bg-primary text-primary-foreground hover:bg-[#d9b77e] hover:-translate-y-0.5",
        outline: "border border-border bg-transparent text-foreground hover:border-primary/60 hover:bg-primary/5",
        ghost: "text-muted-foreground hover:bg-white/5 hover:text-foreground",
        secondary: "border border-white/10 bg-white/[.06] text-foreground hover:bg-white/[.1]",
        destructive: "bg-red-500/10 text-red-300 hover:bg-red-500/20",
      },
      size: {
        default: "h-11 px-5",
        sm: "h-9 rounded-full px-4 text-xs",
        lg: "h-12 px-7 text-sm",
        icon: "h-10 w-10",
      },
    },
    defaultVariants: { variant: "default", size: "default" },
  }
);

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement>, VariantProps<typeof buttonVariants> {}
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(({ className, variant, size, ...props }, ref) => (
  <button ref={ref} className={cn(buttonVariants({ variant, size, className }))} {...props} />
));
Button.displayName = "Button";
