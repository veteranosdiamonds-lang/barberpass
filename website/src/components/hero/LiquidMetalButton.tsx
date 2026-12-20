import { useEffect, useState, type ReactNode } from "react";
import { LiquidMetal } from "@paper-design/shaders-react";

type Props = {
  children: ReactNode;
  onClick: () => void;
};

function supportsWebGL() {
  try {
    const canvas = document.createElement("canvas");
    return Boolean(canvas.getContext("webgl2") || canvas.getContext("webgl"));
  } catch {
    return false;
  }
}

export default function LiquidMetalButton({ children, onClick }: Props) {
  const [webgl, setWebgl] = useState(false);

  useEffect(() => {
    setWebgl(supportsWebGL());
  }, []);

  return (
    <button className="landing-primary landing-primary-shader" onClick={onClick}>
      <span className="liquid-metal-surface" aria-hidden="true">
        {webgl ? (
          <LiquidMetal
            colorBack="#8f6d3e"
            colorTint="#f0d8aa"
            speed={0.34}
            scale={0.68}
            distortion={0.12}
            contour={0.32}
            softness={0.18}
            repetition={2.1}
            shiftRed={0.12}
            shiftBlue={-0.12}
            angle={72}
            shape="circle"
            style={{ position: "absolute", inset: 0, width: "100%", height: "100%" }}
          />
        ) : (
          <span className="liquid-metal-fallback" />
        )}
      </span>
      <span className="landing-primary-content">{children}</span>
    </button>
  );
}
