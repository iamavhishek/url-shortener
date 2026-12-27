import { useState } from "react";
import { PowerOff } from "lucide-react";
import { setAccess } from "../../state/account.ts";
import { errorMessage } from "../../state/errors.ts";
import Button from "../kit/Button.tsx";
import Empty from "../Empty.tsx";

/** Stands in for the API or MCP page while it is off in Settings. */
export default function TurnedOff({ what }: { what: "API" | "MCP" }) {
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  async function turnOn() {
    setBusy(true);
    setError("");
    try {
      await setAccess(what === "API" ? { api: true } : { mcp: true });
    } catch (e: unknown) {
      setError(errorMessage(e));
      setBusy(false);
    }
  }
  return (
    <Empty
      icon={PowerOff}
      title={what + " is turned off"}
      text={
        error ||
        "Your keys are kept. They work here again as soon as you turn it on."
      }
      ghost="rows"
    >
      <Button variant="primary" disabled={busy} onClick={turnOn}>
        Turn on {what}
      </Button>
    </Empty>
  );
}
