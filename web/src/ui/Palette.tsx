import { useEffect, useRef, useState } from "react";
import type { KeyboardEvent } from "react";
import { Plus, Search } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import type { Tab } from "../state/route.ts";
import type { Link, SampleLink } from "../types.ts";
import SiteIcon from "./SiteIcon.tsx";

type PaletteProps = {
  links: (Link | SampleLink)[];
  pages: [Tab, LucideIcon][];
  go: (tab: Tab, link?: string) => void;
  create: (() => void) | null;
  close: () => void;
};

/** Search and jump anywhere from the keyboard. */
export default function Palette({
  links,
  pages,
  go,
  create,
  close,
}: PaletteProps) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [query, setQuery] = useState("");
  const [index, setIndex] = useState(0);
  useEffect(() => {
    const element = dialog.current;
    if (!element) return;
    const opener = document.activeElement;
    element.showModal();
    return () => {
      element.close();
      if (opener instanceof HTMLElement) opener.focus();
    };
  }, []);
  const words = query.trim().toLowerCase();
  const matches = (text: string) => text.toLowerCase().includes(words);
  const items = [
    ...(create && matches("Create a new link")
      ? [
          {
            id: "create",
            icon: <Plus />,
            label: "Create a new link",
            hint: "",
            run: create,
          },
        ]
      : []),
    ...pages
      .filter(([tab]) => matches(tab))
      .map(([tab, Icon]) => ({
        id: tab,
        icon: <Icon />,
        label: tab,
        hint: "Page",
        run: () => go(tab),
      })),
    ...links
      .filter((link) => matches(link.code + " " + link.url))
      .slice(0, 6)
      .map((link) => ({
        id: "link-" + link.code,
        icon: <SiteIcon url={link.url} sample={"sample" in link} />,
        label: "/s/" + link.code,
        hint: link.url.replace(/^https?:\/\/(www\.)?/, ""),
        run: () => go("Links", link.code),
      })),
  ];
  const current = Math.min(index, items.length - 1);
  function pick(at: number) {
    const item = items[at];
    if (!item) return;
    close();
    item.run();
  }
  function move(event: KeyboardEvent) {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step && items.length) {
      event.preventDefault();
      const next = (current + step + items.length) % items.length;
      setIndex(next);
      document
        .getElementById("palette-" + items[next].id)
        ?.scrollIntoView({ block: "nearest" });
    } else if (event.key === "Enter") {
      event.preventDefault();
      pick(current);
    }
  }
  return (
    <dialog
      ref={dialog}
      className="palette"
      aria-label="Quick search"
      onCancel={close}
      onClick={(event) => {
        if (event.target === event.currentTarget) close();
      }}
    >
      <div className="palette-box">
        <label className="palette-input">
          <Search />
          <input
            autoFocus
            role="combobox"
            aria-label="Find a page or link"
            aria-expanded="true"
            aria-controls="palette-list"
            aria-activedescendant={
              items[current] && "palette-" + items[current].id
            }
            placeholder="Find a page or link"
            value={query}
            onChange={(event) => {
              setQuery(event.target.value);
              setIndex(0);
            }}
            onKeyDown={move}
          />
          <kbd>esc</kbd>
        </label>
        <ul id="palette-list" role="listbox" aria-label="Results">
          {items.map((item, i) => (
            <li
              key={item.id}
              id={"palette-" + item.id}
              role="option"
              aria-selected={i === current}
              onPointerMove={() => setIndex(i)}
              onClick={() => pick(i)}
            >
              {item.icon}
              <b>{item.label}</b>
              <span>{item.hint}</span>
            </li>
          ))}
        </ul>
        {!items.length && <p className="blank">Nothing found</p>}
      </div>
    </dialog>
  );
}
