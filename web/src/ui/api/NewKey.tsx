import { useState } from "react";
import type { FormEvent } from "react";
import { addKey } from "../../state/keys.ts";
import { errorMessage } from "../../state/errors.ts";
import type { Access, KeyKind } from "../../types.ts";
import Button from "../kit/Button.tsx";
import Choices from "../kit/Choices.tsx";
import TextField from "../kit/TextField.tsx";
import Modal from "../Modal.tsx";
import { accesses } from "./access.ts";
import CopyButton from "./CopyButton.tsx";

type NewKeyProps = { kind: KeyKind; close: () => void };

export default function NewKey({ kind, close }: NewKeyProps) {
  const [access, setAccess] = useState<Access>("read_create");
  const [secret, setSecret] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const name = String(new FormData(event.currentTarget).get("name")).trim();
    setBusy(true);
    setError("");
    try {
      const key = await addKey(kind, name, access);
      if (key) setSecret(key);
      else close();
    } catch (e: unknown) {
      setError(errorMessage(e));
    } finally {
      setBusy(false);
    }
  }
  if (secret)
    return (
      <Modal key="secret" title="Copy your key" close={close}>
        <div className="secret">
          <p>
            Copy this key now and keep it somewhere safe. You won’t be able to
            see it again.
          </p>
          <code>{secret}</code>
          <div className="dialog-actions">
            <Button onClick={close}>Done</Button>
            <CopyButton text={secret} label="Copy key" primary />
          </div>
        </div>
      </Modal>
    );
  return (
    <Modal key="name" title={kind === "api" ? "Create API key" : "Create MCP key"} close={close}>
      <form className="campaign" onSubmit={submit}>
        <TextField
          label="Name"
          name="name"
          required
          maxLength={60}
          autoComplete="off"
          placeholder={kind === "api" ? "Newsletter script" : "Claude Code"}
          hint="Name it after where you’ll use it."
        />
        <Choices
          label="Access"
          value={access}
          options={accesses}
          onChange={setAccess}
        />
        {error && <p role="alert">{error}</p>}
        <div className="dialog-actions">
          <Button onClick={close}>Cancel</Button>
          <Button type="submit" variant="primary" disabled={busy}>
            {busy ? "Creating…" : "Create key"}
          </Button>
        </div>
      </form>
    </Modal>
  );
}
