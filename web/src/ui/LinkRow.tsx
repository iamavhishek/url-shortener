import { useState } from "react";
import type { Link } from "../types.ts";
import ShareButtons from "./ShareButtons.tsx";

/** A guest's link on the public home page. */
export default function LinkRow({ item }: { item: Link }) {
  const [error, setError] = useState("");
  return (
    <li>
      <div className="link-row">
        <div className="link-main">
          <a
            href={location.origin + "/s/" + item.code}
            target="_blank"
            rel="noreferrer"
          >
            {location.host}/s/
            <wbr />
            {item.code}
          </a>
        </div>
        <p className="link-dest" title={item.url}>
          {item.url}
        </p>
        <div className="link-actions">
          <ShareButtons code={item.code} onError={setError} bordered />
        </div>
      </div>
      {error && <p role="alert">{error}</p>}
    </li>
  );
}
