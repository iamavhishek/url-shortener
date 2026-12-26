import { useState } from "react";
import { Search, ArrowRight } from "lucide-react";
import type { Link, SampleLink } from "../types.ts";
import LinkRow from "./LinkRow.tsx";

function LinksHead() {
  return (
    <div className="table-head links-head">
      <span>Link</span>
      <span>Destination</span>
      <span className="num">Clicks</span>
      <span>Created</span>
      <span className="actions">Actions</span>
    </div>
  );
}

type LibraryProps = {
  links: (Link | SampleLink)[];
  inspect: (code: string) => void;
  tag: (code: string) => void;
};

export default function Library({ links, inspect, tag }: LibraryProps) {
  const [filter, setFilter] = useState("");
  const [order, setOrder] = useState("new");
  const filtered = links.filter((item) =>
    (item.code + " " + item.url)
      .toLowerCase()
      .includes(filter.trim().toLowerCase()),
  );
  if (order === "clicks") filtered.sort((a, b) => b.clicks - a.clicks);
  return (
    <section className="sheet library">
      <div className="library-tools">
        <label>
          <Search />
          <input
            type="search"
            placeholder="Search links"
            aria-label="Search links"
            value={filter}
            onChange={(e) => setFilter(e.target.value)}
          />
        </label>
        <select
          aria-label="Sort links"
          value={order}
          onChange={(e) => setOrder(e.target.value)}
        >
          <option value="new">Newest first</option>
          <option value="clicks">Most clicks</option>
        </select>
      </div>
      <p className="note">
        {filtered.length} of {links.length} links · Lifetime clicks
      </p>
      <LinksHead />
      <ul aria-live="polite">
        {filtered.map((item) =>
          "sample" in item ? (
            <li key={item.code}>
              <button
                className="sample-link link-content"
                onClick={() => inspect(item.code)}
              >
                <span className="link-main">
                  <strong>/s/{item.code}</strong>
                </span>
                <span className="link-dest">{item.url}</span>
                <span className="link-clicks num">
                  {item.clicks.toLocaleString()}
                </span>
                <span className="link-created" />
                <span className="link-actions">
                  <ArrowRight />
                </span>
              </button>
            </li>
          ) : (
            <LinkRow key={item.code} item={item} inspect={inspect} tag={tag} />
          ),
        )}
      </ul>
      {!filtered.length && (
        <p className="blank">
          {links.length
            ? "No matching links"
            : "Your first saved link will appear here."}
        </p>
      )}
    </section>
  );
}
