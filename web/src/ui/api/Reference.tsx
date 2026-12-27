import { useState } from "react";
import Segments from "../kit/Segments.tsx";
import CopyButton from "./CopyButton.tsx";
import { endpoints, languages, snippet } from "./examples.ts";
import type { Language } from "./examples.ts";

export default function Reference() {
  const [index, setIndex] = useState(0);
  const [language, setLanguage] = useState<Language>("cURL");
  const base = location.origin + "/api/v1";
  const all = endpoints(location.origin);
  const endpoint = all[index];
  const code = snippet(endpoint, base, language);
  return (
    <>
      <section className="sheet" aria-labelledby="start-title">
        <div className="box-head">
          <h2 id="start-title">Getting started</h2>
        </div>
        <dl className="start">
          <dt>Base URL</dt>
          <dd>
            <code>{base}</code>
          </dd>
          <dt>Authentication</dt>
          <dd>
            Send your key with every request:{" "}
            <code>Authorization: Bearer snip_…</code>
          </dd>
          <dt>Errors</dt>
          <dd>
            Failed requests answer with a 4xx or 5xx status and{" "}
            <code>{'{"error": "What went wrong"}'}</code>
          </dd>
          <dt>Limits</dt>
          <dd>
            You can make as many links as you like, with up to 120 requests a
            minute for your account. Above that, the answer is 429 with a <code>Retry-After</code> header.
          </dd>
          <dt>Security</dt>
          <dd>
            API keys don’t work for AI assistants, and MCP keys don’t work
            here. Keep keys on your server, and give each one only the access it
            needs. A request beyond that answers 403.
          </dd>
          <dt>OpenAPI</dt>
          <dd>
            <a href="/api/v1/openapi.json" target="_blank">
              {base}/openapi.json
            </a>{" "}
            describes the whole API for code generators and AI tools.
          </dd>
        </dl>
      </section>
      <section className="sheet docs" aria-label="Endpoints">
        <div className="endpoints">
          {all.map((item, i) => (
            <button
              key={item.title}
              aria-pressed={i === index}
              onClick={() => setIndex(i)}
            >
              {item.title}
              <span>
                <code>
                  {item.method} {item.path.replace("spring-sale", "{code}")}
                </code>
              </span>
            </button>
          ))}
        </div>
        <div className="snippet">
          <div className="snippet-head">
            <Segments
              label="Language"
              value={language}
              options={languages}
              onChange={setLanguage}
            />
            <CopyButton key={code} text={code} label="Copy code" />
          </div>
          <p>{endpoint.about}</p>
          <pre tabIndex={0} aria-label="Request">
            <code>{code}</code>
          </pre>
          {endpoint.response && (
            <>
              <h3>Response</h3>
              <pre className="response" tabIndex={0} aria-label="Response">
                <code>
                  {JSON.stringify(endpoint.response, null, 2)
                    // Short number lists read better on one line.
                    .replace(/\[[\d,\s]+\]/g, (list) =>
                      list.replace(/\s+/g, " "),
                    )}
                </code>
              </pre>
            </>
          )}
        </div>
      </section>
    </>
  );
}
