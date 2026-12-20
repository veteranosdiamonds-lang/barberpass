import { useEffect, useRef } from "react";
import * as THREE from "three";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";

gsap.registerPlugin(ScrollTrigger);

export default function HeroObject() {
  const hostRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;
    const fallback = host.querySelector<HTMLElement>(".hero-object-fallback");
    const mobile = window.matchMedia("(max-width: 760px)").matches;
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (mobile || reduced) return;

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({
        alpha: true,
        antialias: false,
        powerPreference: "low-power",
        stencil: false,
      });
    } catch {
      if (fallback) fallback.hidden = false;
      return;
    }

    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
    renderer.setSize(host.clientWidth, host.clientHeight);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.12;
    renderer.domElement.className = "hero-object-canvas";
    renderer.domElement.setAttribute("aria-hidden", "true");
    host.appendChild(renderer.domElement);
    host.classList.add("has-webgl");
    if (fallback) fallback.hidden = true;

    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(34, host.clientWidth / host.clientHeight, 0.1, 50);
    camera.position.set(0, 0, 4.6);

    const sculpture = new THREE.Group();
    scene.add(sculpture);
    const gold = new THREE.MeshStandardMaterial({
      color: new THREE.Color("#c7a36a"),
      metalness: 0.58,
      roughness: 0.29,
    });
    const highlight = new THREE.MeshStandardMaterial({
      color: new THREE.Color("#f1d6a1"),
      metalness: 0.48,
      roughness: 0.22,
    });
    const knot = new THREE.Mesh(new THREE.TorusKnotGeometry(0.82, 0.115, 112, 9, 2, 3), gold);
    knot.rotation.set(0.34, -0.42, 0.2);
    sculpture.add(knot);
    const orbit = new THREE.Mesh(new THREE.TorusGeometry(1.22, 0.018, 8, 96), highlight);
    orbit.rotation.set(1.12, 0.35, 0.12);
    sculpture.add(orbit);

    scene.add(new THREE.HemisphereLight("#f7e5c7", "#17120b", 1.6));
    const key = new THREE.DirectionalLight("#fff0d5", 3.1);
    key.position.set(2.8, 3.5, 4);
    scene.add(key);
    const rim = new THREE.PointLight("#c7a36a", 18, 9);
    rim.position.set(-3, -1, 2);
    scene.add(rim);

    const resize = () => {
      const width = Math.max(host.clientWidth, 1);
      const height = Math.max(host.clientHeight, 1);
      camera.aspect = width / height;
      camera.updateProjectionMatrix();
      renderer.setSize(width, height);
    };
    const observer = new ResizeObserver(resize);
    observer.observe(host);

    gsap.fromTo(sculpture.scale, { x: 0.88, y: 0.88, z: 0.88 }, {
      x: 1, y: 1, z: 1, duration: 0.85, ease: "power3.out",
    });
    const scrollRotation = gsap.to(sculpture.rotation, {
      x: 0.48,
      y: Math.PI * 1.25,
      z: -0.22,
      ease: "none",
      scrollTrigger: {
        trigger: ".landing-hero",
        start: "top top",
        end: "bottom top",
        scrub: 0.85,
      },
    });
    const render = () => renderer.render(scene, camera);
    gsap.ticker.add(render);

    return () => {
      gsap.ticker.remove(render);
      scrollRotation.scrollTrigger?.kill();
      scrollRotation.kill();
      observer.disconnect();
      knot.geometry.dispose();
      orbit.geometry.dispose();
      gold.dispose();
      highlight.dispose();
      renderer.dispose();
      renderer.domElement.remove();
      host.classList.remove("has-webgl");
    };
  }, []);

  return (
    <div ref={hostRef} className="hero-object" aria-hidden="true">
      <div className="hero-object-fallback" />
    </div>
  );
}
