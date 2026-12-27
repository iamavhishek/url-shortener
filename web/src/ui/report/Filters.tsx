import type { Link, SampleLink } from "../../types.ts";
import Select from "../kit/Select.tsx";
import HideBots from "./HideBots.tsx";
import type { RangeProps } from "./HideBots.tsx";

type FiltersProps = RangeProps & {
  links: (Link | SampleLink)[];
  selected: string;
  pick: (code: string) => void;
};

/** Narrows the list of clicks on Activity. */
export default function Filters({
  links,
  selected,
  pick,
  range,
  setRange,
}: FiltersProps) {
  return (
    <div className="toolbar">
      <Select
        label="Filter by link"
        value={selected}
        options={[
          { value: "", label: "All links" },
          ...links.map(({ code }) => ({ value: code, label: "/s/" + code })),
        ]}
        onChange={pick}
      />
      <HideBots range={range} setRange={setRange} />
    </div>
  );
}
