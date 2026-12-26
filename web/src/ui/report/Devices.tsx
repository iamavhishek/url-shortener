import type { CSSProperties } from "react";
import { Monitor, Smartphone, Tablet, HelpCircle } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { number, percentage } from "./format.ts";
import type { Report } from "../../types.ts";

const deviceIcons: Partial<Record<string, LucideIcon>> = {
  Mobile: Smartphone,
  Desktop: Monitor,
  Tablet,
};

type DevicesProps = {
  report: Report;
};

export default function Devices({ report }: DevicesProps) {
  const items = report.breakdown.devices || [];
  return (
    <section className="sheet devices">
      <div className="box-head">
        <h2>
          <Monitor />
          Devices
        </h2>
      </div>
      {items.map(({ name, count }) => {
        const Icon = deviceIcons[name] || HelpCircle;
        return (
          <div key={name} className="rank-row device-key">
            <div className="rank-line">
              <Icon className="device-icon" />
              <span className="rank-name" title={name}>
                {name}
              </span>
              <b>{number(count)}</b>
              <small>{percentage(count, report.total)}</small>
            </div>
            <div className="rank-track">
              <div
                className="rank-fill"
                style={
                  { "--share": (100 * count) / report.total + "%" } as CSSProperties
                }
              />
            </div>
          </div>
        );
      })}
      {!items.length && (
        <p className="blank">Device mix appears after a visit.</p>
      )}
    </section>
  );
}
