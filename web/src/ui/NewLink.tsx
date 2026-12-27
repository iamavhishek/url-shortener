import { useEffect, useRef, useState } from "react";
import { X } from "lucide-react";
import type { Link } from "../types.ts";
import CreatedLink from "./CreatedLink.tsx";
import IconButton from "./kit/IconButton.tsx";
import Shortener from "./Shortener.tsx";

/** The form that opens above the list of links. */
export default function NewLink({ close }: { close: () => void }) {
  const panel = useRef<HTMLDivElement>(null);
  const [made, setMade] = useState<Link | null>(null);
  useEffect(() => panel.current?.querySelector("input")?.focus(), []);
  return (
    <div className="unfold" id="new-link" ref={panel}>
      <section className="sheet create" aria-label="New link">
        <div className="create-head">
          <h2>Shorten a link</h2>
          <IconButton icon={X} label="Close form" onClick={close} />
        </div>
        <Shortener onCreated={setMade} />
        {made && (
          <CreatedLink
            key={made.code}
            link={made}
            dismiss={() => setMade(null)}
          />
        )}
      </section>
    </div>
  );
}
