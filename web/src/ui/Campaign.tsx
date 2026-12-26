import { useState } from "react";
import { Check, Copy } from "lucide-react";

type CampaignProps = {
  code: string;
};

export default function Campaign({ code }: CampaignProps) {
  const [source, setSource] = useState("");
  const [campaign, setCampaign] = useState("");
  const [status, setStatus] = useState("");
  const url = new URL("/s/" + code, location.origin);
  if (source.trim()) url.searchParams.set("utm_source", source.trim());
  if (campaign.trim()) url.searchParams.set("utm_campaign", campaign.trim());
  async function copy() {
    try {
      await navigator.clipboard.writeText(url.href);
      setStatus("Copied");
    } catch {
      setStatus("Select the link above to copy it.");
    }
  }
  return (
    <div className="campaign">
      <p className="dialog-note">
        Give each channel a different tag to see what brought people to this
        link. Anyone with the URL can see these tags.
      </p>
      <label className="form-label">
        Source
        <input
          className="field"
          maxLength={80}
          placeholder="newsletter"
          value={source}
          onChange={(e) => {
            setSource(e.target.value);
            setStatus("");
          }}
        />
      </label>
      <label className="form-label">
        Campaign
        <input
          className="field"
          maxLength={80}
          placeholder="summer-launch"
          value={campaign}
          onChange={(e) => {
            setCampaign(e.target.value);
            setStatus("");
          }}
        />
      </label>
      <output className="tagged">{url.href}</output>
      <button
        className="primary"
        disabled={!source.trim() && !campaign.trim()}
        onClick={copy}
      >
        {status === "Copied" ? <Check /> : <Copy />}
        {status || "Copy tagged link"}
      </button>
    </div>
  );
}
