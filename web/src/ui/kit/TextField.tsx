import { useId } from "react";
import type { ComponentProps, ReactNode } from "react";
import type { LucideIcon } from "lucide-react";

type TextFieldProps = Omit<ComponentProps<"input">, "size" | "prefix"> & {
  /** Visible name above the field. Without one, pass aria-label. */
  label?: string;
  hint?: string;
  icon?: LucideIcon;
  /** Fixed text before what is typed. */
  prefix?: string;
  /** A small button at the end of the field. */
  end?: ReactNode;
  size?: "md" | "lg";
};

export default function TextField({
  label,
  hint,
  icon: Icon,
  prefix,
  end,
  size = "md",
  className = "",
  ...input
}: TextFieldProps) {
  const id = useId();
  // Clicking anywhere in the box, such as on its icon, focuses the input.
  const Box = label ? "div" : "label";
  const field = (
    <Box className={["field", size, className].filter(Boolean).join(" ")}>
      {Icon && <Icon aria-hidden="true" />}
      {prefix && <span>{prefix}</span>}
      <input
        id={label ? id : undefined}
        aria-describedby={hint ? id + "-hint" : undefined}
        {...input}
      />
      {end}
    </Box>
  );
  if (!label) return field;
  return (
    <div className="labelled">
      <label htmlFor={id}>{label}</label>
      {field}
      {hint && <small id={id + "-hint"}>{hint}</small>}
    </div>
  );
}
