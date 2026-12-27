import { useState } from "react";
import { CircleCheck, X } from "lucide-react";
import type { Link } from "../types.ts";
import IconButton from "./kit/IconButton.tsx";
import ShareButtons from "./ShareButtons.tsx";

type CreatedLinkProps = {
  link: Link;
  dismiss?: () => void;
};

/** The new short link, ready to copy, right where it was made. */
export default function CreatedLink({ link, dismiss }: CreatedLinkProps) {
  const [error, setError] = useState("");
  return (
    <div className="made">
      <CircleCheck aria-hidden="true" />
      <div className="made-text">
        <p role="status">Your link is ready</p>
        <a
          href={location.origin + "/s/" + link.code}
          target="_blank"
          rel="noreferrer"
        >
          {location.host}/s/
          <wbr />
          {link.code}
        </a>
        <p className="link-dest" title={link.url}>
          {link.url}
        </p>
      </div>
      <div className="made-actions">
        <ShareButtons code={link.code} onError={setError} primary />
        {dismiss && (
          <IconButton icon={X} label="Dismiss" onClick={dismiss} />
        )}
      </div>
      {error && <p role="alert">{error}</p>}
    </div>
  );
}
