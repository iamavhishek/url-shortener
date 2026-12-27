import { useState } from "react";
import { Check, Copy, QrCode } from "lucide-react";
import Button from "./kit/Button.tsx";
import IconButton from "./kit/IconButton.tsx";
import QrDialog from "./QrDialog.tsx";

type ShareButtonsProps = {
  code: string;
  onError: (message: string) => void;
  /** Copying is the main action here. */
  primary?: boolean;
  /** Icons only, for tight rows. */
  compact?: boolean;
  bordered?: boolean;
};

export default function ShareButtons({
  code,
  onError,
  primary,
  compact,
  bordered,
}: ShareButtonsProps) {
  const [copied, setCopied] = useState(false);
  const [qr, setQr] = useState(false);
  const short = location.origin + "/s/" + code;
  const label = copied ? "Copied" : "Copy link";
  async function copy() {
    try {
      await navigator.clipboard.writeText(short);
      setCopied(true);
      onError("");
      setTimeout(() => setCopied(false), 1800);
    } catch {
      onError("Select the short URL to copy it manually.");
    }
  }
  return (
    <>
      {compact ? (
        <IconButton icon={copied ? Check : Copy} label={label} onClick={copy} />
      ) : (
        <Button
          variant={primary ? "primary" : "secondary"}
          icon={copied ? Check : Copy}
          aria-label={label}
          title={label}
          onClick={copy}
        >
          <span>{copied ? "Copied" : "Copy"}</span>
        </Button>
      )}
      <IconButton
        icon={QrCode}
        label="Show QR code"
        bordered={bordered}
        onClick={() => setQr(true)}
      />
      {qr && <QrDialog code={code} url={short} close={() => setQr(false)} />}
    </>
  );
}
