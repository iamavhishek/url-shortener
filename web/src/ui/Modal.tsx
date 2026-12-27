import { useEffect, useRef } from "react";
import type { ReactNode } from "react";
import { X } from "lucide-react";
import IconButton from "./kit/IconButton.tsx";

type ModalProps = {
  title: string;
  close: () => void;
  children: ReactNode;
};

export default function Modal({ title, close, children }: ModalProps) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const dialog = ref.current;
    if (!dialog) return;
    const opener = document.activeElement;
    dialog.showModal();
    dialog.querySelector("input")?.focus();
    return () => {
      dialog.close();
      // The dialog has left the page by now, so the browser can't do this.
      if (opener instanceof HTMLElement) opener.focus();
    };
  }, []);
  return (
    <dialog
      className="dash-modal"
      aria-label={title}
      ref={ref}
      onCancel={(event) => {
        // React also reports the cancel of a dialog opened from this one.
        if (event.target === event.currentTarget) close();
      }}
    >
      <div className="box-head">
        <h2>{title}</h2>
        <IconButton icon={X} label="Close" onClick={close} />
      </div>
      {children}
    </dialog>
  );
}
