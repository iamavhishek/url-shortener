import { useState } from "react";
import { Check, Copy } from "lucide-react";
import Button from "../kit/Button.tsx";

type CopyButtonProps = {
  text: string;
  label: string;
  primary?: boolean;
};

export default function CopyButton({ text, label, primary }: CopyButtonProps) {
  const [status, setStatus] = useState("");
  async function copy() {
    try {
      await navigator.clipboard.writeText(text);
      setStatus("Copied");
    } catch {
      setStatus("Select the text to copy it");
    }
    setTimeout(() => setStatus(""), 1800);
  }
  return (
    <Button
      variant={primary ? "primary" : "secondary"}
      icon={status === "Copied" ? Check : Copy}
      onClick={copy}
    >
      <span aria-live="polite">{status || label}</span>
    </Button>
  );
}
