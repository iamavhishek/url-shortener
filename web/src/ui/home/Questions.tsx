import { ChevronDown } from "lucide-react";

const questions: [string, string][] = [
  [
    "Do I need an account?",
    "No. You can shorten links and pick a custom alias without one. You can make 10 a day. A free account has no limit, and adds a saved list and click reports.",
  ],
  [
    "Do short links expire?",
    "No, they have no end date. A link saved to an account works until you delete it.",
  ],
  [
    "What happens to my list when I reload?",
    "Without an account, the list clears but the links keep working. Copy them before you leave.",
  ],
  [
    "Can I add a guest link to my account later?",
    "No. Sign in first, then create the link, and it’s saved to your account.",
  ],
  [
    "Can I change where a link goes?",
    "No. Create a new short link for the new address.",
  ],
  [
    "Which aliases can I use?",
    "Use 3 to 40 letters, numbers, hyphens or underscores. Each alias can be used once, so yours may already be taken.",
  ],
];

export default function Questions() {
  return (
    <div className="home-answers">
      <section id="privacy">
        <h2>What a click records</h2>
        <dl className="privacy">
          <div>
            <dt>Links made without an account</dt>
            <dd>Only a click count.</dd>
          </div>
          <div>
            <dt>Links saved to an account</dt>
            <dd>
              The time, referring site, campaign tags, device type, browser,
              operating system and country.
            </dd>
          </div>
          <div>
            <dt>Never kept in click records</dt>
            <dd>
              Visitors’ IP addresses, the full address of the page they came
              from, or their raw browser details.
            </dd>
          </div>
        </dl>
      </section>
      <section id="questions">
        <h2>Common questions</h2>
        <div className="faq">
          {questions.map(([question, answer]) => (
            <details key={question}>
              <summary>
                {question}
                <ChevronDown aria-hidden="true" />
              </summary>
              <p>{answer}</p>
            </details>
          ))}
        </div>
      </section>
    </div>
  );
}
