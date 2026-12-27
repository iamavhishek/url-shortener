import { useState } from "react";
import type { FormEvent, ReactNode } from "react";
import { useStore } from "../state/store.ts";
import { changePassword, saveProfile, setAccess } from "../state/account.ts";
import { setTheme, useTheme } from "../state/theme.ts";
import { errorMessage } from "../state/errors.ts";
import type { Theme } from "../types.ts";
import Button from "./kit/Button.tsx";
import Switch from "./kit/Switch.tsx";
import TextField from "./kit/TextField.tsx";
import "./styles/settings.css";

type PartProps = { title: string; text: string; children: ReactNode };

function Part({ title, text, children }: PartProps) {
  return (
    <section className="sheet setting" aria-label={title}>
      <div className="setting-about">
        <h2>{title}</h2>
        <p>{text}</p>
      </div>
      <div className="setting-body">{children}</div>
    </section>
  );
}

/** Runs a save, and keeps what to say about it. */
function useSave() {
  const [state, setState] = useState({ busy: false, error: "", done: "" });
  async function save(action: () => Promise<void>, done: string) {
    setState({ busy: true, error: "", done: "" });
    try {
      await action();
      setState({ busy: false, error: "", done });
      return true;
    } catch (e: unknown) {
      setState({ busy: false, error: errorMessage(e), done: "" });
      return false;
    }
  }
  return { ...state, save };
}

type SubmitProps = {
  busy: boolean;
  error: string;
  done: string;
  label: string;
};

function Submit({ busy, error, done, label }: SubmitProps) {
  return (
    <>
      {error && <p role="alert">{error}</p>}
      <div className="setting-save">
        <Button type="submit" variant="primary" disabled={busy}>
          {busy ? "Saving…" : label}
        </Button>
        <span role="status">{done}</span>
      </div>
    </>
  );
}

function ProfileForm() {
  const account = useStore();
  const [email, setEmail] = useState(account.email ?? "");
  const { save, ...status } = useSave();
  const moved = email.trim().toLowerCase() !== account.email;
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const text = (name: string) => String(data.get(name) ?? "");
    const saved = await save(
      () =>
        saveProfile({
          firstName: text("firstName"),
          lastName: text("lastName"),
          phone: text("phone"),
          email,
          password: text("password"),
        }),
      "Profile saved",
    );
    if (saved) setEmail(useStore.getState().email ?? "");
  }
  return (
    <form className="setting-form" onSubmit={submit}>
      <div className="setting-pair">
        <TextField
          label="First name"
          name="firstName"
          defaultValue={account.firstName}
          placeholder="Maya"
          required
          maxLength={60}
          autoComplete="given-name"
        />
        <TextField
          label="Last name"
          name="lastName"
          defaultValue={account.lastName}
          placeholder="Sharma"
          required
          maxLength={60}
          autoComplete="family-name"
        />
      </div>
      <TextField
        label="Email"
        type="email"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
        placeholder="you@example.com"
        required
        autoComplete="email"
      />
      {moved && (
        <TextField
          label="Current password"
          hint="Needed because you log in with your email."
          name="password"
          type="password"
          placeholder="Your password"
          required
          autoComplete="current-password"
        />
      )}
      <TextField
        label="Phone (optional)"
        name="phone"
        type="tel"
        defaultValue={account.phone}
        placeholder="+1 555 010 0199"
        maxLength={30}
        autoComplete="tel"
      />
      <Submit {...status} label="Save profile" />
    </form>
  );
}

function PasswordForm() {
  const email = useStore((state) => state.email);
  const { save, ...status } = useSave();
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const data = new FormData(form);
    const saved = await save(
      () =>
        changePassword(String(data.get("current")), String(data.get("next"))),
      "Password changed. Other devices are signed out.",
    );
    if (saved) form.reset();
  }
  return (
    <form className="setting-form" onSubmit={submit}>
      {/* Tells password managers which login this is. */}
      <input
        hidden
        readOnly
        type="email"
        autoComplete="username"
        value={email ?? ""}
      />
      <TextField
        label="Current password"
        name="current"
        type="password"
        placeholder="Your password"
        required
        autoComplete="current-password"
      />
      <TextField
        label="New password"
        hint="At least 8 characters"
        name="next"
        type="password"
        placeholder="Choose a password"
        required
        minLength={8}
        autoComplete="new-password"
      />
      <Submit {...status} label="Change password" />
    </form>
  );
}

function Switches() {
  const { apiEnabled, mcpEnabled } = useStore();
  const { busy, error, save } = useSave();
  const rows = [
    {
      key: "api",
      label: "API",
      text: "Create links and read clicks from your own code.",
      on: apiEnabled,
    },
    {
      key: "mcp",
      label: "MCP",
      text: "Let AI assistants such as Claude use your links.",
      on: mcpEnabled,
    },
  ];
  return (
    <>
      <ul className="setting-rows">
        {rows.map((row) => (
          <li key={row.key}>
            <div>
              <b>{row.label}</b>
              <p>{row.text}</p>
            </div>
            <Switch
              label={row.on ? "On" : "Off"}
              name={row.label}
              checked={row.on}
              disabled={busy}
              onChange={(on) => save(() => setAccess({ [row.key]: on }), "")}
            />
          </li>
        ))}
      </ul>
      {error && <p role="alert">{error}</p>}
    </>
  );
}

const themes: [Theme, string][] = [
  ["system", "System"],
  ["light", "Light"],
  ["dark", "Dark"],
];

function Themes() {
  const theme = useTheme();
  return (
    <fieldset className="themes">
      <legend className="sr-only">Theme</legend>
      {themes.map(([value, label]) => (
        <label key={value}>
          <input
            type="radio"
            name="theme"
            checked={theme === value}
            onChange={() => setTheme(value)}
          />
          <span className={"theme-art " + value} aria-hidden="true">
            <i />
            <i />
          </span>
          {label}
        </label>
      ))}
    </fieldset>
  );
}

export default function Settings() {
  return (
    <div className="settings">
      <Part title="Profile" text="Your name and how to reach you.">
        <ProfileForm />
      </Part>
      <Part
        title="Password"
        text="Changing it signs you out everywhere except here."
      >
        <PasswordForm />
      </Part>
      <Part
        title="API and MCP"
        text="Turn one off and your keys stop working there right away. Turn it on again and they’re back."
      >
        <Switches />
      </Part>
      <Part title="Theme" text="Remembered in this browser.">
        <Themes />
      </Part>
    </div>
  );
}
