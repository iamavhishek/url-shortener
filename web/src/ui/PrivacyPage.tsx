import type { ReactNode } from "react";
import DocPage from "./DocPage.tsx";

// Set when the site is built, see the README.
const operator: string = import.meta.env.VITE_OPERATOR_NAME || "";
const contact: string = import.meta.env.VITE_CONTACT_EMAIL || "";

const parts: { title: string; body: ReactNode }[] = [
  {
    title: "Your account",
    body: (
      <>
        <p>
          We store your name, email address and, if you give one, your phone
          number. Your password and API keys are stored only as hashes, so
          nobody can read them back.
        </p>
        <p>
          We use your email to log you in and to send you a link when you forget
          your password. We don’t send marketing.
        </p>
      </>
    ),
  },
  {
    title: "The links you make",
    body: (
      <p>
        We store each short link, the address it opens and when it was made.
        Anyone who has a short link can open it, so don’t shorten addresses that
        must stay secret.
      </p>
    ),
  },
  {
    title: "The people who click",
    body: (
      <>
        <p>
          For a link made without an account, we only count clicks. For a link
          saved to an account, its owner also sees, for each click:
        </p>
        <ul>
          <li>the time and the country</li>
          <li>the site the click came from, and any campaign tags</li>
          <li>the type of device, browser and operating system</li>
          <li>whether it looks like a bot or an AI assistant</li>
        </ul>
        <p>
          The country is looked up on our own server. IP addresses, full
          referring addresses and raw browser details are not saved with clicks.
        </p>
      </>
    ),
  },
  {
    title: "Reports of harmful links",
    body: (
      <p>
        When you report a link, we store the link, the reason and what you
        write. We don’t store who sent the report.
      </p>
    ),
  },
  {
    title: "IP addresses",
    body: (
      <p>
        To stop password guessing and spam, the server keeps IP addresses in
        memory for up to 24 hours. They are not written to the database.
      </p>
    ),
  },
  {
    title: "Cookies and browser storage",
    body: (
      <p>
        One cookie keeps you logged in for up to 30 days after you last used
        Snip. Your browser also remembers your theme and the click counts from
        your last visit. There are no advertising or tracking cookies.
      </p>
    ),
  },
  {
    title: "Who else is involved",
    body: (
      <p>
        We don’t sell or share your data for advertising. A hosting provider
        runs the server, and an email provider delivers password emails. In the
        dashboard, your browser loads each linked site’s icon from that site,
        which can see your IP address.
      </p>
    ),
  },
  {
    title: "How long we keep it",
    body: (
      <p>
        Links, clicks and accounts stay until they are deleted. Deleting a link
        also deletes its clicks. Backups are kept for up to 14 days, so deleted
        data can remain there until then.
      </p>
    ),
  },
  {
    title: "Your choices",
    body: (
      <p>
        You can see and change your details in Settings, export your clicks as
        CSV, and delete links at any time.
        {contact && (
          <>
            {" "}
            To delete your account or ask for your data, write to{" "}
            <a href={"mailto:" + contact}>{contact}</a>.
          </>
        )}
      </p>
    ),
  },
];

export default function PrivacyPage() {
  return (
    <DocPage
      title="Privacy policy"
      tab="Privacy policy"
      text={
        <>
          What Snip stores, why, and for how long.
          {operator && ` Snip is run by ${operator}.`} Last changed on December
          27, 2026.
        </>
      }
    >
      {parts.map(({ title, body }) => (
        <section key={title}>
          <h2>{title}</h2>
          {body}
        </section>
      ))}
    </DocPage>
  );
}
