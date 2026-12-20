import { useEffect } from "react";
import Lenis from "lenis";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";

gsap.registerPlugin(ScrollTrigger);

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
    duration: 1.05,
    ease: "power2.out",
    onUpdate: () => {
      const rounded = decimals ? value.current.toFixed(decimals) : Math.round(value.current).toString();
      const formatted = grouped ? Number(rounded).toLocaleString("en-US", { maximumFractionDigits: decimals }) : rounded;
      element.textContent = `${prefix}${formatted}${suffix}`;
    },
    scrollTrigger: { trigger: element, start: "top 88%", once: true },
  });
}

export default function MotionDirector() {
  useEffect(() => {
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    gsap.registerPlugin(ScrollTrigger);

    if (reduced) {
      gsap.set("[data-motion-reveal]", { clearProps: "all" });
      return;
    }

    const lenis = new Lenis({
      autoRaf: false,
      duration: 0.88,
      smoothWheel: true,
      syncTouch: false,
    });
    const updateScroll = () => ScrollTrigger.update();
    const tick = (time: number) => lenis.raf(time * 1000);
    lenis.on("scroll", updateScroll);
    gsap.ticker.add(tick);
    gsap.ticker.lagSmoothing(0);

    const hero = document.querySelector(".landing-hero");
    if (hero) {
      const intro = gsap.timeline({ defaults: { ease: "power3.out" } });
      intro
        .fromTo(".landing-hero .eyebrow", { autoAlpha: 0, y: 12 }, { autoAlpha: 1, y: 0, duration: 0.42 })
        .fromTo(".landing-title", { autoAlpha: 0, y: 24 }, { autoAlpha: 1, y: 0, duration: 0.72 }, "-=0.16")
        .fromTo(".landing-lead", { autoAlpha: 0, y: 14 }, { autoAlpha: 1, y: 0, duration: 0.5 }, "-=0.34")
        .fromTo(".landing-actions", { autoAlpha: 0, y: 10 }, { autoAlpha: 1, y: 0, duration: 0.42 }, "-=0.25")
        .fromTo(".landing-hero-visual", { autoAlpha: 0, y: 14 }, { autoAlpha: 1, y: 0, duration: 0.72 }, "-=0.5");

      gsap.to(".landing-hero-visual", {
        yPercent: 7,
        ease: "none",
        scrollTrigger: { trigger: hero, start: "top top", end: "bottom top", scrub: 0.7 },
      });
      gsap.to(".landing-hero-copy", {
        y: -12,
        ease: "none",
        scrollTrigger: { trigger: hero, start: "top top", end: "bottom top", scrub: 0.7 },
      });
    }

    const sections = gsap.utils.toArray<HTMLElement>(
      ".landing-intro, .landing-split, .landing-editorial, .landing-steps, .landing-quote, .landing-entry"
    );
    sections.forEach((section) => {
      gsap.fromTo(
        section,
        { autoAlpha: 0, y: 22 },
        {
          autoAlpha: 1,
          y: 0,
          duration: 0.68,
          ease: "power3.out",
          scrollTrigger: { trigger: section, start: "top 86%", once: true },
        }
      );
    });

    document.querySelectorAll<HTMLElement>("[data-count]").forEach(animateCounter);

    const refresh = () => ScrollTrigger.refresh();
    if (document.fonts?.ready) document.fonts.ready.then(refresh);
    window.addEventListener("load", refresh, { once: true });

    return () => {
      window.removeEventListener("load", refresh);
      gsap.ticker.remove(tick);
      lenis.off("scroll", updateScroll);
      lenis.destroy();
      ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
      gsap.killTweensOf([".landing-hero-visual", ".landing-hero-copy"]);
      gsap.ticker.lagSmoothing(500, 33);
    };
  }, []);

  return null;
}
