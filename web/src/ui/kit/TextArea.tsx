import { useId } from "react";
import type { ComponentProps } from "react";

type TextAreaProps = ComponentProps<"textarea"> & {
  label: string;
  hint?: string;
};

export default function TextArea({ label, hint, ...input }: TextAreaProps) {
  const id = useId();
  return (
    <div className="labelled">
      <label htmlFor={id}>{label}</label>
      <textarea
        id={id}
        className="area"
        aria-describedby={hint ? id + "-hint" : undefined}
        {...input}
      />
      {hint && <small id={id + "-hint"}>{hint}</small>}
    </div>
  );
}
