import { useId } from "react";

export type Choice<T extends string> = {
  value: T;
  label: string;
  /** What picking it means. */
  text: string;
};

type ChoicesProps<T extends string> = {
  label: string;
  value: T;
  options: readonly Choice<T>[];
  onChange: (value: T) => void;
};

/** One of a few options that each need a line of explanation. */
export default function Choices<T extends string>({
  label,
  value,
  options,
  onChange,
}: ChoicesProps<T>) {
  const id = useId();
  return (
    <fieldset className="choices">
      <legend>{label}</legend>
      {options.map((option) => (
        <label key={option.value}>
          <input
            type="radio"
            name={id}
            checked={option.value === value}
            onChange={() => onChange(option.value)}
            aria-describedby={id + option.value}
            aria-label={option.label}
          />
          <b>{option.label}</b>
          <span id={id + option.value}>{option.text}</span>
        </label>
      ))}
    </fieldset>
  );
}
