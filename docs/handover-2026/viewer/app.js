const DOCS = [
  { title: "全体README", path: "../README.md", kind: "readme" },
  { title: "1984-2003 システム変遷", path: "../01_timeline/1984-2003_system-evolution.md", kind: "timeline" },
  { title: "瑞穂PJ発足前活動", path: "../01_timeline/2009_pre-launch-activities.md", kind: "timeline" },
  { title: "情シス向け助言", path: "../03_proposals/01_matsushima-advisory-to-is-dept.md", kind: "proposal" },
  { title: "経営向けサマリー", path: "../03_proposals/02_matsushima-observations-executive-summary.md", kind: "proposal" },
  { title: "AI時代EUC提言", path: "../03_proposals/06_ai-era-euc-and-is-role-shift-proposal.md", kind: "proposal" },
  { title: "非Git参照ガイド", path: "../04_sources/2026-05-07_non-git-reference-guide.md", kind: "guide" },
  { title: "Copilot構築プロセス", path: "../02_poc-ghec-copilot/2026-05-07_copilot-driven-repo-build-process.md", kind: "poc" },
  { title: "研修教材ガイド", path: "../07_training-fiction/README.md", kind: "training" },
  { title: "物語: 3月の壁", path: "../07_training-fiction/3月の壁.md", kind: "training" },
  { title: "物語: 朝霧化工_nexsus", path: "../07_training-fiction/朝霧化工_nexsus.md", kind: "training" }
];

const viewer = document.getElementById("viewer");
const currentPath = document.getElementById("currentPath");
const fileInput = document.getElementById("fileInput");
let activeDocPath = "";

function iconSvg(kind) {
  switch (kind) {
    case "timeline":
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M5 5v14"/><path d="M5 8h5l2-2h7"/><path d="M5 14h7l2-2h5"/></svg>';
    case "proposal":
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M7 3h7l5 5v13H7z"/><path d="M14 3v5h5"/><path d="M10 13h6M10 17h6"/></svg>';
    case "poc":
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M9 3h6"/><path d="M10 3v4l-4 7a5 5 0 0 0 4.3 7h3.4A5 5 0 0 0 18 14l-4-7V3"/></svg>';
    case "guide":
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 5h8a3 3 0 0 1 3 3v11H7a3 3 0 0 0-3 3z"/><path d="M20 5h-8a3 3 0 0 0-3 3"/></svg>';
    case "training":
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 7l8-4 8 4-8 4-8-4z"/><path d="M4 12l8 4 8-4"/><path d="M4 17l8 4 8-4"/></svg>';
    default:
      return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M7 3h10l4 4v14H7z"/><path d="M17 3v4h4"/></svg>';
  }
}

function updateMenuActive(path) {
  const links = document.querySelectorAll("#docList a");
  links.forEach((a) => {
    const target = a.getAttribute("data-doc-path");
    a.classList.toggle("active", target === path);
  });
}

function escapeHtml(text) {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/\"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function parseInline(text) {
  let s = escapeHtml(text);
  s = s.replace(/`([^`]+)`/g, "<code>$1</code>");
  s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
  s = s.replace(/\*([^*]+)\*/g, "<em>$1</em>");
  s = s.replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2">$1</a>');
  return s;
}

function splitTableRow(row) {
  const trimmed = row.trim().replace(/^\|/, "").replace(/\|$/, "");
  return trimmed.split("|").map((c) => parseInline(c.trim()));
}

function renderTable(lines, i) {
  const rows = [];
  rows.push(splitTableRow(lines[i]));
  i += 2;
  while (i < lines.length && lines[i].includes("|")) {
    rows.push(splitTableRow(lines[i]));
    i += 1;
  }

  let html = "<table><thead><tr>";
  for (const cell of rows[0]) html += `<th>${cell}</th>`;
  html += "</tr></thead><tbody>";
  for (let r = 1; r < rows.length; r += 1) {
    html += "<tr>";
    for (const cell of rows[r]) html += `<td>${cell}</td>`;
    html += "</tr>";
  }
  html += "</tbody></table>";
  return { html, next: i };
}

function markdownToHtml(md) {
  const lines = md.replace(/\r\n/g, "\n").split("\n");
  const out = [];
  let i = 0;

  while (i < lines.length) {
    const line = lines[i];

    if (!line.trim()) {
      i += 1;
      continue;
    }

    if (line.trim().startsWith("```")) {
      const lang = line.trim().slice(3).trim();
      i += 1;
      const code = [];
      while (i < lines.length && !lines[i].trim().startsWith("```")) {
        code.push(lines[i]);
        i += 1;
      }
      i += 1;
      out.push(`<pre><code class="lang-${escapeHtml(lang)}">${escapeHtml(code.join("\n"))}</code></pre>`);
      continue;
    }

    const heading = line.match(/^(#{1,6})\s+(.+)$/);
    if (heading) {
      const level = heading[1].length;
      out.push(`<h${level}>${parseInline(heading[2])}</h${level}>`);
      i += 1;
      continue;
    }

    if (/^\s*([-*_])\1\1+\s*$/.test(line)) {
      out.push("<hr />");
      i += 1;
      continue;
    }

    if (line.includes("|") && i + 1 < lines.length && /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?\s*$/.test(lines[i + 1])) {
      const t = renderTable(lines, i);
      out.push(t.html);
      i = t.next;
      continue;
    }

    if (/^>\s?/.test(line)) {
      const block = [];
      while (i < lines.length && /^>\s?/.test(lines[i])) {
        block.push(lines[i].replace(/^>\s?/, ""));
        i += 1;
      }
      out.push(`<blockquote>${markdownToHtml(block.join("\n"))}</blockquote>`);
      continue;
    }

    if (/^\s*[-*+]\s+/.test(line)) {
      const items = [];
      while (i < lines.length && /^\s*[-*+]\s+/.test(lines[i])) {
        items.push(lines[i].replace(/^\s*[-*+]\s+/, ""));
        i += 1;
      }
      out.push(`<ul>${items.map((it) => `<li>${parseInline(it)}</li>`).join("")}</ul>`);
      continue;
    }

    if (/^\s*\d+\.\s+/.test(line)) {
      const items = [];
      while (i < lines.length && /^\s*\d+\.\s+/.test(lines[i])) {
        items.push(lines[i].replace(/^\s*\d+\.\s+/, ""));
        i += 1;
      }
      out.push(`<ol>${items.map((it) => `<li>${parseInline(it)}</li>`).join("")}</ol>`);
      continue;
    }

    const para = [];
    while (i < lines.length && lines[i].trim() && !/^(#{1,6})\s+/.test(lines[i])) {
      if (/^\s*[-*+]\s+/.test(lines[i]) || /^\s*\d+\.\s+/.test(lines[i]) || lines[i].trim().startsWith("```")) {
        break;
      }
      if (lines[i].includes("|") && i + 1 < lines.length && /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?\s*$/.test(lines[i + 1])) {
        break;
      }
      para.push(lines[i]);
      i += 1;
    }
    out.push(`<p>${parseInline(para.join(" "))}</p>`);
  }

  return out.join("\n");
}

function normalizePath(path) {
  return path.replace(/\\/g, "/");
}

function resolveRelative(basePath, href) {
  if (/^(https?:|mailto:|#)/i.test(href)) return href;
  const baseParts = normalizePath(basePath).split("/");
  baseParts.pop();
  const relParts = normalizePath(href).split("/");
  for (const p of relParts) {
    if (!p || p === ".") continue;
    if (p === "..") baseParts.pop();
    else baseParts.push(p);
  }
  return baseParts.join("/");
}

function buildFetchCandidates(path) {
  const norm = normalizePath(path || "");
  const clean = norm.trim();
  const set = new Set();

  if (!clean) return ["../README.md"];

  const noHash = clean.split("#")[0];
  set.add(noHash);

  // Accept ./xxx.md and treat as docs/handover-2026 root-relative.
  if (noHash.startsWith("./")) {
    set.add(`../${noHash.slice(2)}`);
  }

  // Accept /xxx.md as docs/handover-2026 root-relative.
  if (noHash.startsWith("/")) {
    set.add(`..${noHash}`);
  }

  // Accept links copied with repository prefix.
  if (noHash.startsWith("docs/handover-2026/")) {
    set.add(`../${noHash.replace(/^docs\/handover-2026\//, "")}`);
  }

  // If neither ../ nor ./ nor absolute path, try from docs root.
  if (!noHash.startsWith("../") && !noHash.startsWith("./") && !noHash.startsWith("/")) {
    set.add(`../${noHash}`);
  }

  return Array.from(set);
}

async function loadDoc(path) {
  const candidates = buildFetchCandidates(path);
  currentPath.textContent = path;

  let lastError = "HTTP 404";
  for (const candidate of candidates) {
    try {
      const res = await fetch(candidate);
      if (!res.ok) {
        lastError = `HTTP ${res.status}`;
        continue;
      }

      const text = await res.text();
      activeDocPath = candidate;
      currentPath.textContent = candidate;
      viewer.innerHTML = markdownToHtml(text);
      bindInnerLinks();
      updateMenuActive(candidate);
      return;
    } catch (err) {
      lastError = String(err.message || err);
    }
  }

  viewer.innerHTML = `
    <h2>読み込みエラー</h2>
    <p>Markdownを読み込めませんでした。</p>
    <p>原因: ${escapeHtml(lastError)}</p>
    <p>指定パス: ${escapeHtml(path)}</p>
    <ul>
      <li>file:// 直開きではブラウザ制約で読み込めない場合があります。</li>
      <li>Webサーバ経由で開くか、左の「ローカルmdを選択」を使ってください。</li>
    </ul>
  `;
}

function bindInnerLinks() {
  const links = viewer.querySelectorAll("a[href]");
  for (const a of links) {
    const href = a.getAttribute("href");
    if (!href) continue;
    if (href.toLowerCase().endsWith(".md") || href.toLowerCase().includes(".md#")) {
      a.addEventListener("click", (e) => {
        e.preventDefault();
        const target = href.split("#")[0];
        const resolved = resolveRelative(activeDocPath, target);
        const url = new URL(window.location.href);
        url.searchParams.set("doc", resolved);
        history.pushState({}, "", url);
        loadDoc(resolved);
      });
    }
  }
}

function buildMenu() {
  const ul = document.getElementById("docList");
  DOCS.forEach((doc) => {
    const li = document.createElement("li");
    const a = document.createElement("a");
    a.href = `?doc=${encodeURIComponent(doc.path)}`;
    a.setAttribute("data-doc-path", doc.path);
    a.innerHTML = `
      <span class="doc-icon">${iconSvg(doc.kind)}</span>
      <span class="doc-main">
        <span class="doc-title">${escapeHtml(doc.title)}</span>
        <span class="doc-path">${escapeHtml(doc.path)}</span>
      </span>
    `;
    a.addEventListener("click", (e) => {
      e.preventDefault();
      const url = new URL(window.location.href);
      url.searchParams.set("doc", doc.path);
      history.pushState({}, "", url);
      loadDoc(doc.path);
    });
    li.appendChild(a);
    ul.appendChild(li);
  });
}

fileInput.addEventListener("change", async (e) => {
  const file = e.target.files && e.target.files[0];
  if (!file) return;
  const text = await file.text();
  currentPath.textContent = `local: ${file.name}`;
  viewer.innerHTML = markdownToHtml(text);
});

buildMenu();
const q = new URLSearchParams(window.location.search);
const doc = q.get("doc") || DOCS[0].path;
loadDoc(doc);
