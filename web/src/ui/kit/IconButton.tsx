import type { ComponentProps } from "react";
import type { LucideIcon } from "lucide-react";

type IconButtonProps = Omit<ComponentProps<"button">, "children"> & {
  icon: LucideIcon;
  /** Read aloud, and shown as a tooltip. */
  label: string;
  bordered?: boolean;
  /** Turns the icon while something loads. */
  spin?: boolean;
};

export default function IconButton({
  icon: Icon,
  label,
  bordered,
  spin,
  ...rest
}: IconButtonProps) {
  return (
    <button
      type="button"
      className={bordered ? "icon-button bordered" : "icon-button"}
      aria-label={label}
      title={label}
      {...rest}
    >
      <Icon className={spin ? "motion-safe:animate-spin" : undefined} />
    </button>
  );
}
