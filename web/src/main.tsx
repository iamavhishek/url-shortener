import { createRoot } from "react-dom/client";
import App from "./ui/App.tsx";
import "@fontsource-variable/geist";
import "./ui/styles/style.css";

createRoot(document.getElementById("root")!).render(<App />);
