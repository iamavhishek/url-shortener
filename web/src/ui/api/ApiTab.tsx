import { CodeXml } from "lucide-react";
import Keys from "./Keys.tsx";
import Reference from "./Reference.tsx";
import "../styles/api.css";

type ApiTabProps = {
  creating: boolean;
  setCreating: (creating: boolean) => void;
};

export default function ApiTab(props: ApiTabProps) {
  return (
    <div className="api">
      <Keys
        kind="api"
        icon={CodeXml}
        title="Use Snip from your own code"
        text="Create a key, then make short links and read their clicks from a script, a website or another app."
        {...props}
      />
      <Reference />
    </div>
  );
}
