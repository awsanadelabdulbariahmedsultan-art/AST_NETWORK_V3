import { useEffect, useState } from "react";

const THEMES = [
  { id: "light", label: "Light", swatch: "#f1f5f9", ring: "#334155", bg: "#f8fafc" },
  { id: "dim", label: "Dim", swatch: "#1e293b", ring: "#94a3b8", bg: "#1b2230" },
  { id: "midnight", label: "Midnight", swatch: "#0f3460", ring: "#60a5fa", bg: "#0a1d3a" },
  { id: "black", label: "Black", swatch: "#000000", ring: "#d4af37", bg: "#000000" },
];

export default function ThemeSwitcher() {
  const [open, setOpen] = useState(false);
  const [theme, setTheme] = useState(() => localStorage.getItem("ast_theme") || "midnight");

  useEffect(() => {
    const t = THEMES.find((x) => x.id === theme) || THEMES[2];
    localStorage.setItem("ast_theme", t.id);
    document.documentElement.setAttribute("data-ast-theme", t.id);
    document.body.style.background = t.bg;
    let st = document.getElementById("ast-theme-style");
    if (!st) { st = document.createElement("style"); st.id = "ast-theme-style"; document.head.appendChild(st); }
    st.textContent = t.id === "light"
      ? `body{background:#f8fafc !important;} #root{filter:invert(0.92) hue-rotate(180deg);} #root img,#root svg,#root .ast-no-inv{filter:invert(1) hue-rotate(180deg);}`
      : t.id === "black"
      ? `body{background:#000 !important;} #root{background:#000 !important;}`
      : t.id === "dim"
      ? `body{background:#1b2230 !important;} #root{background:#1b2230 !important;}`
      : `body{background:#080c14 !important;}`;
  }, [theme]);

  return (
    <div className="ast-no-inv" style={{ position: "fixed", top: 10, left: 10, zIndex: 9999 }}>
      <button aria-label="Color theme" onClick={() => setOpen((o) => !o)} style={{ width: 34, height: 34, borderRadius: "50%", border: "1px solid rgba(212,175,55,0.5)", background: "rgba(15,23,42,0.92)", color: "#d4af37", fontSize: 16, cursor: "pointer", display: "grid", placeItems: "center" }}>⚙</button>
      {open && (
        <div style={{ marginTop: 8, background: "#0f172a", border: "1px solid rgba(212,175,55,0.45)", borderRadius: 14, padding: "12px 14px", width: 176, boxShadow: "0 10px 28px rgba(0,0,0,0.45)", color: "#fff" }}>
          <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 2 }}>Color theme</div>
          <div style={{ fontSize: 11, color: "#94a3b8", marginBottom: 10 }}>{(THEMES.find((x) => x.id === theme) || THEMES[2]).label}</div>
          <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
            {THEMES.map((t) => (
              <button key={t.id} title={t.label} onClick={() => { setTheme(t.id); setOpen(false); }} style={{ width: 26, height: 26, borderRadius: "50%", background: t.swatch, border: theme === t.id ? `2px solid ${t.ring}` : "1px solid #475569", boxShadow: theme === t.id ? "0 0 0 2px rgba(212,175,55,0.35)" : "none", cursor: "pointer" }} />
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
