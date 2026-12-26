import { useEffect, useRef } from "react";
import type { ReactNode } from "react";
import { X } from "lucide-react";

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
    dialog.showModal();
    dialog.querySelector("input")?.focus();
    return () => dialog.close();
  }, []);
  return (
    <dialog
      className="dash-modal"
      aria-label={title}
      ref={ref}
      onCancel={close}
    >
      <div className="box-head">
        <h2>{title}</h2>
        <button aria-label="Close" title="Close" onClick={close}>
          <X />
        </button>
      </div>
      {children}
    </dialog>
  );
}
