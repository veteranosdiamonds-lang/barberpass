import { useEffect, useRef } from "react";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";

gsap.registerPlugin(ScrollTrigger);

export default function HeroObject() {
  const hostRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;
    const fallback = host.querySelector<HTMLElement>(".hero-object-fallback");
    const media = gsap.matchMedia();

    media.add("(min-width: 761px) and (prefers-reduced-motion: no-preference)", () => {
      let cancelled = false;
      let disposeScene: (() => void) | null = null;

      // Three.js is split into its own chunk and is not downloaded on mobile or reduced-motion devices.
      void Promise.all([
        import("three"),
        import("three/addons/environments/RoomEnvironment.js"),
      ]).then(([THREE, environmentModule]) => {
        if (cancelled || !host.isConnected) return;

        let renderer: import("three").WebGLRenderer;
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

        try {
          renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
          renderer.setSize(host.clientWidth, host.clientHeight);
          renderer.setClearColor(0x000000, 0);
          renderer.outputColorSpace = THREE.SRGBColorSpace;
          renderer.toneMapping = THREE.ACESFilmicToneMapping;
          renderer.toneMappingExposure = 1.08;
          renderer.domElement.className = "hero-object-canvas";
          renderer.domElement.setAttribute("aria-hidden", "true");
          host.appendChild(renderer.domElement);
          host.classList.add("has-webgl");

          const scene = new THREE.Scene();
          const camera = new THREE.PerspectiveCamera(34, host.clientWidth / host.clientHeight, 0.1, 50);
          camera.position.set(0, 0, 4.6);

          // A compact procedural room environment gives the gold surfaces something to reflect.
          let environmentMap: import("three").Texture | null = null;
          const room = new environmentModule.RoomEnvironment();
          const pmrem = new THREE.PMREMGenerator(renderer);
          try {
            environmentMap = pmrem.fromScene(room, 0.04).texture;
            scene.environment = environmentMap;
          } catch {
            scene.environment = null;
          } finally {
            pmrem.dispose();
            room.traverse((node) => {
              if (node instanceof THREE.Mesh) {
                node.geometry.dispose();
                const materials = Array.isArray(node.material) ? node.material : [node.material];
                materials.forEach((material) => material.dispose());
              }
            });
          }

          const sculpture = new THREE.Group();
          scene.add(sculpture);
          const gold = new THREE.MeshStandardMaterial({
            color: new THREE.Color("#c7a36a"),
            metalness: 0.58,
            roughness: 0.29,
            envMapIntensity: 0.85,
          });
          const highlight = new THREE.MeshStandardMaterial({
            color: new THREE.Color("#f1d6a1"),
            metalness: 0.48,
            roughness: 0.22,
            envMapIntensity: 0.9,
          });
          const knot = new THREE.Mesh(new THREE.TorusKnotGeometry(0.82, 0.115, 112, 9, 2, 3), gold);
          knot.rotation.set(0.34, -0.42, 0.2);
          sculpture.add(knot);
          const orbit = new THREE.Mesh(new THREE.TorusGeometry(1.22, 0.018, 8, 96), highlight);
          orbit.rotation.set(1.12, 0.35, 0.12);
          sculpture.add(orbit);

          scene.add(new THREE.HemisphereLight("#f7e5c7", "#17120b", 1.45));
          const key = new THREE.DirectionalLight("#fff0d5", 2.8);
          key.position.set(2.8, 3.5, 4);
          scene.add(key);
          const rim = new THREE.PointLight("#c7a36a", 15, 9);
          rim.position.set(-3, -1, 2);
          scene.add(rim);

          const resize = () => {
            const width = Math.max(host.clientWidth, 1);
            const height = Math.max(host.clientHeight, 1);
            renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
            camera.aspect = width / height;
            camera.updateProjectionMatrix();
            renderer.setSize(width, height);
          };
          const resizeObserver = new ResizeObserver(resize);
          resizeObserver.observe(host);
          window.addEventListener("resize", resize);

          let inView = true;
          const render = () => {
            if (inView && document.visibilityState === "visible") renderer.render(scene, camera);
          };
          const intersectionObserver = new IntersectionObserver(([entry]) => {
            inView = entry.isIntersecting;
            if (inView) render();
          }, { threshold: 0.01 });
          intersectionObserver.observe(host);

          const entrance = gsap.fromTo(
            sculpture.scale,
            { x: 0.92, y: 0.92, z: 0.92 },
            { x: 1, y: 1, z: 1, duration: 0.78, ease: "power3.out" }
          );
          const scrollRotation = gsap.to(sculpture.rotation, {
            x: 0.2,
            y: Math.PI * 0.56,
            z: -0.1,
            ease: "none",
            scrollTrigger: {
              trigger: ".landing-hero",
              start: "top top",
              end: "bottom top",
              scrub: 0.75,
            },
          });
          gsap.ticker.add(render);

          disposeScene = () => {
            gsap.ticker.remove(render);
            entrance.kill();
            scrollRotation.scrollTrigger?.kill();
            scrollRotation.kill();
            intersectionObserver.disconnect();
            resizeObserver.disconnect();
            window.removeEventListener("resize", resize);
            knot.geometry.dispose();
            orbit.geometry.dispose();
            gold.dispose();
            highlight.dispose();
            environmentMap?.dispose();
            renderer.dispose();
            renderer.domElement.remove();
            host.classList.remove("has-webgl");
            if (fallback) fallback.hidden = false;
          };
        } catch {
          renderer.dispose();
          renderer.domElement.remove();
          host.classList.remove("has-webgl");
          if (fallback) fallback.hidden = false;
        }
      }).catch(() => {
        if (!cancelled && fallback) fallback.hidden = false;
      });

      return () => {
        cancelled = true;
        disposeScene?.();
      };
    });

    return () => media.revert();
  }, []);

  return (
    <div ref={hostRef} className="hero-object" aria-hidden="true">
      <div className="hero-object-fallback" />
    </div>
  );
}
