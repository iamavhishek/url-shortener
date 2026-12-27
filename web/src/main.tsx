import { createRoot } from "react-dom/client";
import "./state/theme.ts";
import App from "./ui/App.tsx";
import "@fontsource-variable/onest";
import "./ui/styles/style.css";

createRoot(document.getElementById("root")!).render(<App />);
