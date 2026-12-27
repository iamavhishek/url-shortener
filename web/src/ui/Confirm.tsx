import { useState } from "react";
import type { ReactNode } from "react";
import { errorMessage } from "../state/errors.ts";
import Button from "./kit/Button.tsx";
import Modal from "./Modal.tsx";

type ConfirmProps = {
  title: string;
  action: string;
  /** Danger is for what can't be undone. */
  variant?: "danger" | "primary";
  onConfirm: () => Promise<void>;
  close: () => void;
  children: ReactNode;
};

export default function Confirm({
  title,
  action,
  variant = "danger",
  onConfirm,
  close,
  children,
}: ConfirmProps) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function confirm() {
    setBusy(true);
    setError("");
    try {
      await onConfirm();
      close();
    } catch (e: unknown) {
      setError(errorMessage(e));
      setBusy(false);
    }
  }
  return (
    <Modal title={title} close={close}>
      <div className="confirm">
        <p>{children}</p>
        {error && <p role="alert">{error}</p>}
        <div className="dialog-actions">
          <Button onClick={close}>Cancel</Button>
          <Button variant={variant} disabled={busy} onClick={confirm}>
            {action}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
