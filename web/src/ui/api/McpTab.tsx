import { useState } from "react";
import { MessageSquareText, Plug } from "lucide-react";
import CopyButton from "./CopyButton.tsx";
import Keys from "./Keys.tsx";
import Select from "../kit/Select.tsx";
import { setups } from "./setups.ts";
import "../styles/api.css";

const examples = [
  "Shorten example.org/spring and call it spring-sale.",
  "Which of my links did best this week, and why?",
  "Tag my spring-sale link for Instagram, email and LinkedIn.",
];

const tools = [
  ["create_link", "Make a short link", "Create"],
  ["list_links", "Find links and see their clicks", "Read"],
  ["get_report", "Read clicks per day and where they came from", "Read"],
  ["tag_link", "Tag a link for each place it’s shared", "Read"],
  ["delete_link", "Delete a link and its clicks", "Full"],
];

type McpTabProps = {
  creating: boolean;
  setCreating: (creating: boolean) => void;
};

/** Connects an AI assistant through the Model Context Protocol. */
export default function McpTab(props: McpTabProps) {
  const [index, setIndex] = useState(0);
  const url = location.origin + "/mcp";
  const { app, where, code: setup } = setups[index];
  const code = setup(url);
  return (
    <div className="api">
      <Keys
        kind="mcp"
        icon={Plug}
        title="Use Snip from your AI assistant"
        text="Create a key, then connect an assistant such as Claude, Codex or Cursor. It can make links and read your clicks for you."
        {...props}
      />
      <section className="sheet" aria-labelledby="setup-title">
        <div className="box-head">
          <h2 id="setup-title">Connect your assistant</h2>
        </div>
        <div className="docs">
          {/* Phones get a dropdown: the list would push the setup off screen. */}
          <div className="app-pick">
            <Select
              label="App"
              value={index}
              options={setups.map((item, i) => ({ value: i, label: item.app }))}
              onChange={setIndex}
            />
          </div>
          <div className="endpoints apps" role="group" aria-label="App">
            {setups.map((item, i) => (
              <button
                key={item.app}
                type="button"
                aria-pressed={i === index}
                onClick={() => setIndex(i)}
              >
                {item.app}
              </button>
            ))}
          </div>
          <div className="snippet">
            <div className="snippet-head">
              <h3>{app}</h3>
              <CopyButton key={code} text={code} label="Copy setup" />
            </div>
            <p>
              {where} Put your own MCP key where it says{" "}
              <code>YOUR_KEY</code>.
            </p>
            <pre tabIndex={0} aria-label="Setup">
              <code>{code}</code>
            </pre>
            <h4>Then just ask</h4>
            <ul className="asks">
              {examples.map((text) => (
                <li key={text}>
                  <MessageSquareText aria-hidden="true" />
                  {text}
                </li>
              ))}
            </ul>
            <h4>What it can do</h4>
            <ul className="tools">
              {tools.map(([name, text, access]) => (
                <li key={name}>
                  <code>{name}</code>
                  <span>{text}</span>
                  <small>{access}</small>
                </li>
              ))}
            </ul>
          </div>
        </div>
      </section>
      <section className="sheet" aria-labelledby="mcp-title">
        <div className="box-head">
          <h2 id="mcp-title">Good to know</h2>
        </div>
        <dl className="start">
          <dt>Server address</dt>
          <dd>
            <code>{url}</code>
          </dd>
          <dt>Other apps</dt>
          <dd>
            Any app works if it supports MCP over HTTP and lets you set a
            header: <code>Authorization: Bearer snip_mcp_…</code>. Apps that only
            connect through a web login, such as Claude on the web, don’t work
            yet.
          </dd>
          <dt>Keys</dt>
          <dd>
            MCP keys only work here, and API keys only work on the API. Give
            each assistant its own, so you can remove one without the others.
          </dd>
          <dt>Access</dt>
          <dd>
            An assistant only sees the tools its key allows. Read and create is
            a good start: it can’t delete anything.
          </dd>
          <dt>Limits</dt>
          <dd>
            120 requests a minute for your account, shared with the API. You
            can make as many links as you like.
          </dd>
        </dl>
      </section>
    </div>
  );
}
