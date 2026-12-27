import type { ComponentProps } from "react";
import type { LucideIcon } from "lucide-react";

type ButtonProps = ComponentProps<"button"> & {
  /** Primary for the one main action, ghost for quiet ones inside a panel. */
  variant?: "primary" | "secondary" | "ghost" | "danger" | "link";
  size?: "md" | "lg";
  icon?: LucideIcon;
};

export default function Button({
  variant = "secondary",
  size = "md",
  icon: Icon,
  type = "button",
  className = "",
  children,
  ...rest
}: ButtonProps) {
  return (
    <button
      type={type}
      className={["button", variant, size, className].filter(Boolean).join(" ")}
      {...rest}
    >
      {Icon && <Icon aria-hidden="true" />}
      {children}
    </button>
  );
}
