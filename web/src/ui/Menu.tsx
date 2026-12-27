import { useEffect, useRef, useState } from "react";
import type { KeyboardEvent } from "react";
import { Ellipsis } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import IconButton from "./kit/IconButton.tsx";

export type MenuItem = {
  label: string;
  icon: LucideIcon;
  onSelect: () => void;
  destructive?: boolean;
};

type MenuProps = {
  label: string;
  items: MenuItem[];
  bordered?: boolean;
};

export default function Menu({ label, items, bordered }: MenuProps) {
  const root = useRef<HTMLDivElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  const [open, setOpen] = useState(false);
  useEffect(() => {
    if (!open) return;
    root.current?.querySelector<HTMLElement>('[role="menuitem"]')?.focus();
    function outside(event: PointerEvent) {
      if (!root.current?.contains(event.target as Node)) setOpen(false);
    }
    document.addEventListener("pointerdown", outside);
    return () => document.removeEventListener("pointerdown", outside);
  }, [open]);
  function close() {
    setOpen(false);
    trigger.current?.focus();
  }
  function move(event: KeyboardEvent) {
    if (event.key === "Escape") return close();
    if (event.key === "Tab") return setOpen(false);
    const all = [
      ...event.currentTarget.querySelectorAll<HTMLElement>('[role="menuitem"]'),
    ];
    const at = all.indexOf(document.activeElement as HTMLElement);
    const next = {
      ArrowDown: (at + 1) % all.length,
      ArrowUp: (at - 1 + all.length) % all.length,
      Home: 0,
      End: all.length - 1,
    }[event.key];
    if (next === undefined) return;
    event.preventDefault();
    all[next].focus();
  }
  return (
    <div className="menu" ref={root}>
      <IconButton
        ref={trigger}
        icon={Ellipsis}
        label={label}
        bordered={bordered}
        aria-haspopup="menu"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      />
      {open && (
        <div role="menu" aria-label={label} onKeyDown={move}>
          {items.map(({ label, icon: Icon, onSelect, destructive }) => (
            <button
              key={label}
              type="button"
              role="menuitem"
              tabIndex={-1}
              className={destructive ? "destructive" : undefined}
              onClick={() => {
                // Focus goes back first, so a dialog returns it here too.
                close();
                onSelect();
              }}
            >
              <Icon />
              {label}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
