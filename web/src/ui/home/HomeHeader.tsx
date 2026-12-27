import PublicHeader from "../PublicHeader.tsx";

export default function HomeHeader() {
  return (
    <PublicHeader>
      <nav className="home-nav" aria-label="Page sections">
        <a href="#features">Features</a>
        <a href="#reports">Reports</a>
        <a href="#privacy">Privacy</a>
        <a href="#questions">Questions</a>
      </nav>
    </PublicHeader>
  );
}
