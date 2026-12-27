import { useState } from "react";
import type { ComponentProps } from "react";
import TextField from "./TextField.tsx";

type PasswordFieldProps = Omit<ComponentProps<typeof TextField>, "type" | "end">;

/** A password that can be shown while typing. */
export default function PasswordField(props: PasswordFieldProps) {
  const [visible, setVisible] = useState(false);
  return (
    <TextField
      required
      minLength={8}
      {...props}
      type={visible ? "text" : "password"}
      end={
        <button
          type="button"
          aria-pressed={visible}
          onClick={() => setVisible(!visible)}
        >
          {visible ? "Hide" : "Show"}
        </button>
      }
    />
  );
}
