import { useEffect, useState } from "react";
import { KeyRound } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { useStore } from "../../state/store.ts";
import { loadKeys, removeKey } from "../../state/keys.ts";
import { errorMessage } from "../../state/errors.ts";
import type { ApiKey, KeyKind } from "../../types.ts";
import { ago, day } from "../report/format.ts";
import Button from "../kit/Button.tsx";
import Confirm from "../Confirm.tsx";
import Empty from "../Empty.tsx";
import Skeleton from "../Skeleton.tsx";
import { accessName } from "./access.ts";
import NewKey from "./NewKey.tsx";

type KeysProps = {
  kind: KeyKind;
  /** What to say before there is a key. */
  icon: LucideIcon;
  title: string;
  text: string;
  creating: boolean;
  setCreating: (creating: boolean) => void;
};

/** The account's keys of one kind. The API and MCP pages each have their own. */
export default function Keys({
  kind,
  icon,
  title,
  text,
  creating,
  setCreating,
}: KeysProps) {
  const all = useStore((s) => s.keys);
  const keys = all?.filter((key) => key.kind === kind);
  const [error, setError] = useState("");
  const [deleting, setDeleting] = useState<ApiKey | null>(null);
  const [now, setNow] = useState(Date.now);
  useEffect(() => {
    loadKeys().then(
      () => setNow(Date.now()),
      (e: unknown) => setError(errorMessage(e)),
    );
  }, []);
  return (
    <section className="sheet keys" aria-labelledby="keys-title">
      <div className="box-head">
        <h2 id="keys-title">{kind === "api" ? "API keys" : "MCP keys"}</h2>
      </div>
      {error && !keys ? (
        <p className="blank" role="alert">
          {error}
        </p>
      ) : !keys ? (
        <Skeleton kind="rows" />
      ) : !keys.length ? (
        <Empty icon={icon} title={title} text={text}>
          <Button
            variant="primary"
            icon={KeyRound}
            onClick={() => setCreating(true)}
          >
            Create key
          </Button>
        </Empty>
      ) : (
        <>
          <div className="table-head keys-table">
            <span>Name</span>
            <span>Key</span>
            <span>Access</span>
            <span>Created</span>
            <span>Last used</span>
            <span />
          </div>
          <ul>
            {keys.map((key) => (
              <li key={key.id} className="table-row keys-table">
                <b>{key.name}</b>
                <code>{key.prefix}…</code>
                <span>{accessName(key.access)}</span>
                <span>{day(new Date(key.created))}</span>
                <span>
                  {key.lastUsed
                    ? "Used " + ago(Date.parse(key.lastUsed), now)
                    : "Never used"}
                </span>
                <Button
                  variant="ghost"
                  className="revoke"
                  aria-label={"Delete key " + key.name}
                  onClick={() => setDeleting(key)}
                >
                  Delete
                </Button>
              </li>
            ))}
          </ul>
        </>
      )}
      {creating && <NewKey kind={kind} close={() => setCreating(false)} />}
      {deleting && (
        <Confirm
          title="Delete this key?"
          action="Delete key"
          onConfirm={() => removeKey(deleting.id)}
          close={() => setDeleting(null)}
        >
          Anything using <b>{deleting.name}</b> will stop working right away.
          Links it created stay.
        </Confirm>
      )}
    </section>
  );
}
