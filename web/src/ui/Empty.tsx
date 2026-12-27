import type { ReactNode } from "react";
import type { LucideIcon } from "lucide-react";
import { Rows } from "./Skeleton.tsx";

type EmptyProps = {
  icon: LucideIcon;
  title: string;
  /** A faint outline of what will be here, so the page isn't blank. */
  ghost?: "rows" | "chart";
  text: ReactNode;
  /** The next step. */
  children?: ReactNode;
};

export default function Empty({
  icon: Icon,
  title,
  ghost,
  text,
  children,
}: EmptyProps) {
  return (
    <section className={ghost ? `sheet empty over-${ghost}` : "sheet empty"}>
      {ghost && (
        <div className="empty-outline" aria-hidden="true">
          {ghost === "rows" ? (
            <Rows count={8} />
          ) : (
            <svg viewBox="0 0 100 100" preserveAspectRatio="none">
              <path
                className="ghost-area"
                d="M0 84C8 82 12 70 20 72S32 88 40 76 52 48 60 54 72 74 80 50 92 24 100 18V100H0Z"
              />
              <path
                className="ghost-line"
                d="M0 84C8 82 12 70 20 72S32 88 40 76 52 48 60 54 72 74 80 50 92 24 100 18"
                vectorEffect="non-scaling-stroke"
              />
            </svg>
          )}
        </div>
      )}
      <div className="empty-text">
        <span className="empty-mark" aria-hidden="true">
          <Icon />
        </span>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
      </div>
    </section>
  );
}
