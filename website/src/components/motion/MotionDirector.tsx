import { useGSAP } from "@gsap/react";
import Lenis from "lenis";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";

gsap.registerPlugin(ScrollTrigger, useGSAP);

function animateCounter(element: HTMLElement) {
  const raw = element.dataset.count ?? element.textContent ?? "0";
  const match = raw.match(/^([^0-9]*)([0-9,.]+)(.*)$/);
  if (!match) return;
  const [, prefix, numeric, suffix] = match;
  const target = Number(numeric.replace(/,/g, ""));
  if (!Number.isFinite(target)) return;
  const decimals = numeric.includes(".") ? numeric.split(".")[1].length : 0;
  const grouped = numeric.includes(",");
  const value = { current: 0 };

  gsap.to(value, {
    current: target,
    duration: 0.95,
    ease: "power2.out",
    onUpdate: () => {
      const rounded = decimals ? value.current.toFixed(decimals) : Math.round(value.current).toString();
      const formatted = grouped
        ? Number(rounded).toLocaleString("en-US", { maximumFractionDigits: decimals })
        : rounded;
      element.textContent = `${prefix}${formatted}${suffix}`;
    },
    scrollTrigger: { trigger: element, start: "top 88%", once: true },
  });
}

export default function MotionDirector() {
  useGSAP(() => {
    const media = gsap.matchMedia();

    media.add("(prefers-reduced-motion: no-preference)", () => {
      const lenis = new Lenis({
        autoRaf: false,
        duration: 0.82,
        smoothWheel: true,
        syncTouch: false,
        anchors: true,
      });
      const updateScroll = () => ScrollTrigger.update();
      const tick = (time: number) => lenis.raf(time * 1000);
      let disposed = false;

      lenis.on("scroll", updateScroll);
      gsap.ticker.add(tick);
      gsap.ticker.lagSmoothing(0);

      const hero = document.querySelector<HTMLElement>(".landing-hero");
      if (hero) {
        const intro = gsap.timeline({ defaults: { ease: "power3.out" } });
        intro
          .fromTo(".landing-hero .eyebrow", { autoAlpha: 0, y: 10 }, { autoAlpha: 1, y: 0, duration: 0.38 })
          .fromTo(".landing-title", { autoAlpha: 0, y: 20 }, { autoAlpha: 1, y: 0, duration: 0.62 }, "-=0.14")
          .fromTo(".landing-lead", { autoAlpha: 0, y: 12 }, { autoAlpha: 1, y: 0, duration: 0.44 }, "-=0.3")
          .fromTo(".landing-actions", { autoAlpha: 0, y: 8 }, { autoAlpha: 1, y: 0, duration: 0.36 }, "-=0.22")
          .fromTo(".landing-hero-visual", { autoAlpha: 0, y: 12 }, { autoAlpha: 1, y: 0, duration: 0.62 }, "-=0.42");

        gsap.to(".landing-hero-visual", {
          yPercent: 5,
          ease: "none",
          scrollTrigger: { trigger: hero, start: "top top", end: "bottom top", scrub: 0.65 },
        });
        gsap.to(".landing-hero-copy", {
          y: -9,
          ease: "none",
          scrollTrigger: { trigger: hero, start: "top top", end: "bottom top", scrub: 0.65 },
        });
      }

      const sections = gsap.utils.toArray<HTMLElement>(
        ".landing-intro, .landing-split, .landing-editorial, .landing-steps, .landing-quote, .landing-entry"
      );
      sections.forEach((section) => {
        const splitImage = section.querySelector<HTMLElement>(".landing-split-image");
        const copyItems = section.querySelectorAll<HTMLElement>(
          ".landing-split-copy .eyebrow, .landing-split-copy h2, .landing-split-copy > p, .landing-split-copy li, .landing-split-copy .landing-text-link"
        );
        const reveal = gsap.timeline({
          scrollTrigger: { trigger: section, start: "top 82%", once: true },
          defaults: { ease: "power3.out" },
        });
        reveal.fromTo(
          section,
          { autoAlpha: 0, y: 30 },
          { autoAlpha: 1, y: 0, duration: 0.72 }
        );
        if (copyItems.length) {
          reveal.fromTo(
            copyItems,
            { autoAlpha: 0, y: 22 },
            { autoAlpha: 1, y: 0, duration: 0.58, stagger: 0.075 },
            "-=0.42"
          );
        }
        if (splitImage) {
          reveal.fromTo(
            splitImage,
            { clipPath: "inset(0 8% 0 8%)", scale: 1.055 },
            { clipPath: "inset(0 0% 0 0%)", scale: 1, duration: 1.05 },
            "-=0.72"
          );
          gsap.to(splitImage, {
            backgroundPosition: "50% 62%",
            ease: "none",
            scrollTrigger: {
              trigger: section,
              start: "top bottom",
              end: "bottom top",
              scrub: 0.8,
            },
          });
        }
      });

      gsap.utils.toArray<HTMLElement>(".landing-hero-visual").forEach((visual) => {
        gsap.to(visual, {
          backgroundPosition: "50% 58%",
          ease: "none",
          scrollTrigger: { trigger: ".landing-hero", start: "top top", end: "bottom top", scrub: 0.8 },
        });
      });

      gsap.utils.toArray<HTMLElement>(".shop-card").forEach((card) => {
        const image = card.querySelector<HTMLElement>(".shop-image");
        if (!image) return;
        card.addEventListener("pointerenter", () => gsap.to(image, { scale: 1.045, duration: 0.55, ease: "power3.out" }));
        card.addEventListener("pointerleave", () => gsap.to(image, { scale: 1, duration: 0.65, ease: "power3.out" }));
      });

      document.querySelectorAll<HTMLElement>("[data-count]").forEach(animateCounter);

      const refresh = () => {
        if (!disposed) ScrollTrigger.refresh();
      };
      if (document.fonts?.ready) void document.fonts.ready.then(refresh);
      window.addEventListener("load", refresh, { once: true });

      return () => {
        disposed = true;
        window.removeEventListener("load", refresh);
        gsap.ticker.remove(tick);
        lenis.off("scroll", updateScroll);
        lenis.destroy();
        gsap.ticker.lagSmoothing(500, 33);
      };
    });

    media.add("(prefers-reduced-motion: reduce)", () => {
      gsap.set(".landing-hero, .landing-intro, .landing-split, .landing-editorial, .landing-steps, .landing-quote, .landing-entry", {
        clearProps: "all",
      });
    });

    return () => media.revert();
  });

  return null;
}
