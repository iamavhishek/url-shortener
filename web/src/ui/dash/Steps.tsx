import { useState } from "react";
import { Check, MousePointerClick } from "lucide-react";
import Empty from "../Empty.tsx";
import Button from "../kit/Button.tsx";
import ShareButtons from "../ShareButtons.tsx";
import type { Link } from "../../types.ts";

type StepsProps = {
  latest: Link | undefined;
  create: () => void;
  preview: () => void;
};

export default function Steps({ latest, create, preview }: StepsProps) {
  const [error, setError] = useState("");
  return (
    <>
      <ol className="steps" aria-label="Getting started">
        <li className={latest ? "done" : "now"}>
          <span className="step-mark">{latest ? <Check /> : 1}</span>
          <div>
            <h2>Create a short link</h2>
            <p>
              {latest
                ? "Done. It’s saved to your account."
                : "Paste a long web address and get a short one. It’s saved to your account."}
            </p>
            {!latest && (
              <Button variant="primary" onClick={create}>
                Create a link
              </Button>
            )}
          </div>
        </li>
        <li className={latest ? "now" : undefined}>
          <span className="step-mark">2</span>
          <div>
            <h2>Share it</h2>
            <p>Send it in a message, post it, or print its QR code.</p>
            {latest && (
              <div className="step-link">
                <b>
                  {location.host}/s/
                  <wbr />
                  {latest.code}
                </b>
                <ShareButtons code={latest.code} onError={setError} />
              </div>
            )}
            {error && <p role="alert">{error}</p>}
          </div>
        </li>
        <li>
          <span className="step-mark">3</span>
          <div>
            <h2>See who clicks</h2>
            <p>
              Every click tells you when, from where and on what device.
            </p>
          </div>
        </li>
      </ol>
      <Empty
        icon={MousePointerClick}
        title="Your clicks will show up here"
        text="Curious what that looks like? Take a look around with example clicks."
        ghost="chart"
      >
        <Button onClick={preview}>Explore sample data</Button>
      </Empty>
    </>
  );
}
