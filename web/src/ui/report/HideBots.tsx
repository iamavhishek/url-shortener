import type { Days } from "../../types.ts";
import Switch from "../kit/Switch.tsx";

export type Range = { days: Days; exclude: boolean };

export type RangeProps = {
  range: Range;
  setRange: (range: Range) => void;
};

export default function HideBots({ range, setRange }: RangeProps) {
  return (
    <Switch
      label="Hide bots"
      title="Leaves out clicks that look automated"
      checked={range.exclude}
      onChange={(exclude) => setRange({ ...range, exclude })}
    />
  );
}
