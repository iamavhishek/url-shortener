type SwitchProps = {
  label: string;
  /** What it turns on, when the label only says "On" or "Off". */
  name?: string;
  title?: string;
  checked: boolean;
  disabled?: boolean;
  onChange: (checked: boolean) => void;
};

export default function Switch({
  label,
  name,
  title,
  checked,
  disabled,
  onChange,
}: SwitchProps) {
  return (
    <label className="switch" title={title}>
      <input
        type="checkbox"
        role={name && "switch"}
        aria-label={name}
        checked={checked}
        disabled={disabled}
        onChange={(event) => onChange(event.target.checked)}
      />
      {label}
    </label>
  );
}
