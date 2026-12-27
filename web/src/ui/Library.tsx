import { useState } from "react";
import { Link2, Search } from "lucide-react";
import type { Link, SampleLink } from "../types.ts";
import Button from "./kit/Button.tsx";
import Select from "./kit/Select.tsx";
import TextField from "./kit/TextField.tsx";
import Empty from "./Empty.tsx";
import SavedLink, { SampleRow } from "./SavedLink.tsx";

const orders = [
  { value: "new", label: "Newest first" },
  { value: "clicks", label: "Most clicks" },
];

type LibraryProps = {
  links: (Link | SampleLink)[];
  inspect: (code: string) => void;
  tag: (code: string) => void;
  create: () => void;
};

export default function Library({ links, inspect, tag, create }: LibraryProps) {
  const [filter, setFilter] = useState("");
  const [order, setOrder] = useState("new");
  if (!links.length)
    return (
      <Empty
        icon={Link2}
        title="No links yet"
        text="Links you create are saved here with their clicks."
        ghost="rows"
      >
        <Button variant="primary" onClick={create}>
          Create your first link
        </Button>
      </Empty>
    );
  const words = filter.trim().toLowerCase();
  const filtered = links.filter((item) =>
    (item.code + " " + item.url).toLowerCase().includes(words),
  );
  if (order === "clicks") filtered.sort((a, b) => b.clicks - a.clicks);
  return (
    <>
      <div className="toolbar">
        <TextField
          className="search"
          icon={Search}
          type="search"
          placeholder="Search links"
          aria-label="Search links"
          value={filter}
          onChange={(e) => setFilter(e.target.value)}
        />
        <Select
          label="Sort links"
          value={order}
          options={orders}
          onChange={setOrder}
        />
        <p className="note push">
          {words
            ? `${filtered.length} of ${links.length} links`
            : `${links.length} ${links.length === 1 ? "link" : "links"}`}
        </p>
      </div>
      <section className="sheet library" aria-label="Your links">
        <div className="table-head links-table">
          <span>Link</span>
          <span className="link-stats">
            <span>Last 14 days</span>
            <span>All clicks</span>
          </span>
          <span className="link-created">Created</span>
          <span />
        </div>
        <ul aria-live="polite">
          {filtered.map((item) =>
            "sample" in item ? (
              <SampleRow key={item.code} item={item} inspect={inspect} />
            ) : (
              <SavedLink
                key={item.code}
                item={item}
                inspect={inspect}
                tag={tag}
              />
            ),
          )}
        </ul>
        {!filtered.length && (
          <Empty
            icon={Search}
            title="No matching links"
            text="Search looks at short links and where they lead."
          >
            <Button onClick={() => setFilter("")}>Clear search</Button>
          </Empty>
        )}
      </section>
    </>
  );
}
