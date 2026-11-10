python3 << 'PYEOF'
from pathlib import Path

def edit(path, old, new):
    p = Path(path)
    if not p.exists():
        print(f"SKIP MISSING: {path}")
        return
    t = p.read_text()
    if old not in t:
        if new != "" and new in t:
            print(f"ALREADY: {path}")
        else:
            print(f"FAILED OLD NOT FOUND: {path}")
        return
    if new == "":
        p.write_text(t.replace(old, "", 1))
        print(f"OK REMOVED: {path}")
        return
    if new in t:
        print(f"ALREADY: {path}")
        return
    p.write_text(t.replace(old, new, 1))
    print(f"OK: {path}")

def create(path, content):
    p = Path(path)
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(content)
        print(f"CREATED: {path}")
    else:
        print(f"EXISTS: {path}")

def add_import(path, import_line, after_line):
    p = Path(path)
    if not p.exists():
        return
    t = p.read_text()
    if import_line not in t and after_line in t:
        p.write_text(t.replace(after_line, after_line + "\n" + import_line, 1))

def insert_after(path, anchor, new_code):
    p = Path(path)
    if not p.exists():
        return
    t = p.read_text()
    if new_code not in t and anchor in t:
        p.write_text(t.replace(anchor, anchor + "\n" + new_code, 1))

# =====================================================
# FILE 1: index.html
# =====================================================
create("index.html", r"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="AA Explorer — Browse AI model benchmarks powered by Artificial Analysis API v2">
    <title>AA Explorer — Artificial Analysis API v2</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;600;700;800&family=DM+Mono:ital,wght@0,300;0,400;0,500;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <div class="grain-overlay" aria-hidden="true"></div>
    <div class="top-glow" aria-hidden="true"></div>

    <header class="site-header">
        <div class="header-content">
            <div class="brand">
                <div class="brand-mark" aria-hidden="true">&#x2B21;</div>
                <div class="brand-text">
                    <h1>AA Explorer</h1>
                    <span class="brand-sub">Artificial Analysis API v2</span>
                </div>
            </div>
            <div class="api-key-control">
                <div class="key-input-group">
                    <input type="password" id="api-key-input" placeholder="Paste your API key..." autocomplete="off" spellcheck="false" aria-label="API key">
                    <button id="connect-btn" class="btn-primary">Connect</button>
                </div>
                <div class="key-status" id="key-status">
                    <span class="status-dot"></span>
                    <span class="status-text">Not connected</span>
                </div>
            </div>
        </div>
    </header>

    <nav class="category-nav" aria-label="Data categories">
        <div class="nav-scroll" id="category-nav"></div>
    </nav>

    <div class="sub-nav-bar" id="sub-nav-bar">
        <div class="nav-scroll" id="sub-nav-container"></div>
    </div>

    <main class="main-content" id="main-content">
        <div class="initial-loading">
            <div class="welcome-glyph">&#x2B21;</div>
            <p>Initializing&hellip;</p>
        </div>
    </main>

    <footer class="site-footer">
        <div class="footer-content">
            <p>Data from <a href="https://artificialanalysis.ai" target="_blank" rel="noopener">Artificial Analysis</a> &middot; API v2 Free Tier</p>
        </div>
    </footer>

    <script src="js/config.js"></script>
    <script src="js/app.js"></script>
</body>
</html>
""")

# =====================================================
# FILE 2: css/styles.css
# =====================================================
create("css/styles.css", r"""/* ============================================================
   AA EXPLORER — Artificial Analysis API v2 Dashboard
   Aesthetic: Observatory — dark, precise, instrument-panel
   Fonts: Syne (display) + DM Mono (data/body)
   ============================================================ */

/* ---- Reset & Foundation ---- */
*, *::before, *::after {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
}

html {
    font-size: 16px;
    scroll-behavior: smooth;
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
}

body {
    font-family: 'DM Mono', 'Courier New', monospace;
    font-weight: 400;
    color: #e2e8f4;
    background: #070b14;
    line-height: 1.6;
    min-height: 100vh;
    overflow-x: hidden;
}

a {
    color: #00e5c3;
    text-decoration: none;
    transition: color 0.2s ease;
}
a:hover {
    color: #e2e8f4;
}

/* ---- CSS Custom Properties ---- */
:root {
    --bg: #070b14;
    --bg-elevated: #0b1120;
    --surface: #0f1729;
    --surface-hover: #141f35;
    --border: #1a2744;
    --border-subtle: #121d33;

    --text: #e2e8f4;
    --text-secondary: #8899b4;
    --text-muted: #556784;

    --accent: #00e5c3;
    --accent-soft: rgba(0, 229, 195, 0.1);
    --accent-glow: rgba(0, 229, 195, 0.25);

    --cat-language: #00e5c3;
    --cat-image: #a78bfa;
    --cat-video: #fbbf24;
    --cat-speech: #fb7185;
    --cat-music: #34d399;

    --active-cat: #00e5c3;

    --radius: 8px;
    --radius-lg: 12px;
    --radius-sm: 4px;
    --header-h: 72px;

    --font-display: 'Syne', sans-serif;
    --font-mono: 'DM Mono', 'Courier New', monospace;
}

/* ---- Atmosphere ---- */
.grain-overlay {
    position: fixed;
    inset: 0;
    z-index: 9999;
    pointer-events: none;
    opacity: 0.035;
    background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)'/%3E%3C/svg%3E");
    background-size: 256px 256px;
}

.top-glow {
    position: fixed;
    top: 0; left: 0; right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent 5%, #00e5c3 50%, transparent 95%);
    opacity: 0.4;
    z-index: 10001;
}

/* ---- Header ---- */
.site-header {
    position: sticky;
    top: 0;
    z-index: 100;
    background: rgba(7, 11, 20, 0.92);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border-bottom: 1px solid #1a2744;
}

.header-content {
    max-width: 1400px;
    margin: 0 auto;
    padding: 0 32px;
    height: 72px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 24px;
}

.brand {
    display: flex;
    align-items: center;
    gap: 14px;
}

.brand-mark {
    width: 42px;
    height: 42px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(0, 229, 195, 0.1);
    border: 1px solid #00e5c3;
    border-radius: 8px;
    font-size: 1.3rem;
    color: #00e5c3;
    flex-shrink: 0;
}

.brand-text h1 {
    font-family: 'Syne', sans-serif;
    font-size: 1.25rem;
    font-weight: 700;
    letter-spacing: -0.02em;
    line-height: 1.2;
    color: #e2e8f4;
}

.brand-sub {
    font-size: 0.68rem;
    color: #556784;
    letter-spacing: 0.08em;
    text-transform: uppercase;
}

.api-key-control {
    display: flex;
    align-items: center;
    gap: 16px;
}

.key-input-group {
    display: flex;
    align-items: center;
    gap: 8px;
}

.key-input-group input {
    width: 220px;
    padding: 8px 14px;
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 4px;
    color: #e2e8f4;
    font-family: 'DM Mono', monospace;
    font-size: 0.78rem;
    outline: none;
    transition: border-color 0.2s ease;
}
.key-input-group input:focus {
    border-color: #00e5c3;
}

.key-status {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 0.72rem;
    color: #556784;
    white-space: nowrap;
}

.status-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #556784;
    transition: background 0.3s ease, box-shadow 0.3s ease;
    flex-shrink: 0;
}
.status-dot.connected {
    background: #00e5c3;
    box-shadow: 0 0 8px rgba(0, 229, 195, 0.4);
}

/* ---- Buttons ---- */
.btn-primary {
    padding: 8px 18px;
    background: #00e5c3;
    color: #070b14;
    border: none;
    border-radius: 4px;
    font-family: 'DM Mono', monospace;
    font-size: 0.78rem;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.2s ease, transform 0.15s ease;
    letter-spacing: 0.02em;
    white-space: nowrap;
}
.btn-primary:hover {
    background: #00d4b5;
    transform: translateY(-1px);
}
.btn-primary:active {
    transform: translateY(0);
}

.btn-large {
    padding: 12px 28px;
    font-size: 0.88rem;
}

/* ---- Category Navigation ---- */
.category-nav {
    position: sticky;
    top: 72px;
    z-index: 90;
    background: rgba(7, 11, 20, 0.92);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border-bottom: 1px solid #1a2744;
}

.nav-scroll {
    display: flex;
    max-width: 1400px;
    margin: 0 auto;
    padding: 0 32px;
    gap: 2px;
    overflow-x: auto;
    -ms-overflow-style: none;
    scrollbar-width: none;
}
.nav-scroll::-webkit-scrollbar {
    display: none;
}

.nav-btn {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 16px 20px;
    background: transparent;
    border: none;
    border-bottom: 2px solid transparent;
    color: #556784;
    font-family: 'DM Mono', monospace;
    font-size: 0.82rem;
    cursor: pointer;
    transition: color 0.2s ease, border-color 0.2s ease;
    white-space: nowrap;
    flex-shrink: 0;
}
.nav-btn:hover {
    color: #8899b4;
}
.nav-btn.active {
    color: var(--active-cat);
    border-bottom-color: var(--active-cat);
}

.nav-icon {
    font-size: 1rem;
    opacity: 0.7;
}
.nav-btn.active .nav-icon {
    opacity: 1;
}

/* ---- Sub Navigation ---- */
.sub-nav-bar {
    background: #0b1120;
    border-bottom: 1px solid #121d33;
}

.sub-nav-bar .nav-scroll {
    padding-top: 0;
    padding-bottom: 0;
}

.sub-tabs {
    display: flex;
    gap: 8px;
    padding: 12px 0;
}

.sub-tab {
    padding: 6px 18px;
    background: transparent;
    border: 1px solid #1a2744;
    border-radius: 20px;
    color: #556784;
    font-family: 'DM Mono', monospace;
    font-size: 0.72rem;
    cursor: pointer;
    transition: all 0.2s ease;
    white-space: nowrap;
}
.sub-tab:hover {
    border-color: #556784;
    color: #8899b4;
}
.sub-tab.active {
    border-color: var(--active-cat);
    color: var(--active-cat);
    background: rgba(0, 229, 195, 0.06);
}

/* ---- Main Content ---- */
.main-content {
    max-width: 1400px;
    margin: 0 auto;
    padding: 32px;
    min-height: calc(100vh - 72px - 52px - 60px);
}

.main-content > * {
    animation: fadeUp 0.4s ease forwards;
}

@keyframes fadeUp {
    from { opacity: 0; transform: translateY(14px); }
    to { opacity: 1; transform: translateY(0); }
}

/* ---- Welcome Screen ---- */
.welcome-screen {
    display: flex;
    align-items: center;
    justify-content: center;
    min-height: 55vh;
    padding: 48px 24px;
}

.welcome-inner {
    text-align: center;
    max-width: 520px;
}

.welcome-glyph {
    font-size: 3.5rem;
    color: #00e5c3;
    margin-bottom: 28px;
    animation: pulseGlow 3s ease-in-out infinite;
    line-height: 1;
}

@keyframes pulseGlow {
    0%, 100% { text-shadow: 0 0 20px rgba(0, 229, 195, 0.15); }
    50% { text-shadow: 0 0 48px rgba(0, 229, 195, 0.35); }
}

.welcome-inner h2 {
    font-family: 'Syne', sans-serif;
    font-size: 2rem;
    font-weight: 700;
    margin-bottom: 12px;
    letter-spacing: -0.02em;
    color: #e2e8f4;
}

.welcome-inner p {
    color: #8899b4;
    margin-bottom: 32px;
    line-height: 1.75;
    font-size: 0.88rem;
}

.welcome-input-group {
    display: flex;
    gap: 10px;
    margin-bottom: 20px;
}

.welcome-input-group input {
    flex: 1;
    padding: 12px 16px;
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 8px;
    color: #e2e8f4;
    font-family: 'DM Mono', monospace;
    font-size: 0.85rem;
    outline: none;
    transition: border-color 0.2s ease;
}
.welcome-input-group input:focus {
    border-color: #00e5c3;
}

.welcome-link {
    font-size: 0.82rem;
    color: #556784;
    transition: color 0.2s ease;
}
.welcome-link:hover {
    color: #00e5c3;
}

.initial-loading {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-height: 50vh;
    gap: 16px;
    color: #556784;
}

/* ---- Section Header ---- */
.section-header {
    margin-bottom: 28px;
}

.section-title-row {
    display: flex;
    align-items: center;
    gap: 14px;
    flex-wrap: wrap;
    margin-bottom: 6px;
}

.section-header h2 {
    font-family: 'Syne', sans-serif;
    font-size: 1.65rem;
    font-weight: 700;
    letter-spacing: -0.02em;
    color: #e2e8f4;
}

.endpoint-badge {
    padding: 3px 10px;
    background: rgba(0, 229, 195, 0.06);
    border: 1px solid #1a2744;
    border-radius: 4px;
    font-size: 0.65rem;
    color: #556784;
    letter-spacing: 0.03em;
}

.section-sub {
    font-size: 0.8rem;
    color: #556784;
}

/* ---- Search Bar ---- */
.search-bar {
    margin-bottom: 24px;
}

.search-bar input {
    width: 100%;
    max-width: 400px;
    padding: 10px 16px;
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 6px;
    color: #e2e8f4;
    font-family: 'DM Mono', monospace;
    font-size: 0.82rem;
    outline: none;
    transition: border-color 0.2s ease;
}
.search-bar input:focus {
    border-color: #00e5c3;
}
.search-bar input::placeholder {
    color: #556784;
}

/* ---- Arena Leaderboard ---- */
.arena-list {
    display: flex;
    flex-direction: column;
    gap: 2px;
}

.arena-row {
    display: grid;
    grid-template-columns: 48px 1fr 180px 110px;
    align-items: center;
    gap: 16px;
    padding: 14px 16px;
    background: #0f1729;
    border: 1px solid transparent;
    border-radius: 6px;
    transition: background 0.2s ease, border-color 0.2s ease;
    animation: fadeUp 0.35s ease both;
}
.arena-row:hover {
    background: #141f35;
    border-color: #1a2744;
}

.arena-rank {
    font-family: 'Syne', sans-serif;
    font-size: 1.15rem;
    font-weight: 700;
    color: var(--active-cat);
    text-align: center;
    opacity: 0.8;
}

.arena-info {
    min-width: 0;
}

.arena-name {
    font-family: 'DM Mono', monospace;
    font-size: 0.88rem;
    font-weight: 500;
    color: #e2e8f4;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.arena-creator {
    font-size: 0.72rem;
    color: #556784;
    margin-top: 2px;
}

.arena-bar {
    height: 6px;
    background: #1a2744;
    border-radius: 3px;
    overflow: hidden;
}

.arena-bar-fill {
    height: 100%;
    width: 0;
    background: linear-gradient(90deg, var(--active-cat), rgba(255, 255, 255, 0.08));
    border-radius: 3px;
    transition: width 0.7s cubic-bezier(0.22, 1, 0.36, 1);
}
.arena-bar-fill.animated {
    width: var(--bar-width);
}

.arena-score {
    text-align: right;
    white-space: nowrap;
}

.elo-value {
    font-family: 'DM Mono', monospace;
    font-size: 1.15rem;
    font-weight: 500;
    color: #e2e8f4;
}

.ci-value {
    display: block;
    font-size: 0.68rem;
    color: #556784;
    margin-top: 1px;
}

/* ---- Language Model Cards ---- */
.models-grid {
    display: flex;
    flex-direction: column;
    gap: 16px;
}

.model-card {
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 10px;
    padding: 24px;
    transition: border-color 0.25s ease, box-shadow 0.25s ease;
    animation: fadeUp 0.4s ease both;
}
.model-card:hover {
    border-color: var(--active-cat);
    box-shadow: 0 0 24px rgba(0, 229, 195, 0.04);
}

.model-card-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    margin-bottom: 18px;
    gap: 12px;
}

.model-name {
    font-family: 'Syne', sans-serif;
    font-size: 1.15rem;
    font-weight: 700;
    color: #e2e8f4;
    letter-spacing: -0.01em;
}

.model-creator {
    display: inline-block;
    font-size: 0.72rem;
    color: var(--active-cat);
    margin-top: 3px;
    opacity: 0.8;
}

.model-date {
    font-size: 0.72rem;
    color: #556784;
    white-space: nowrap;
    padding-top: 4px;
}

/* Intelligence highlight row */
.intel-row {
    display: flex;
    gap: 24px;
    margin-bottom: 20px;
    flex-wrap: wrap;
}

.intel-block {
    display: flex;
    flex-direction: column;
    gap: 2px;
}

.intel-label {
    font-size: 0.68rem;
    color: #556784;
    text-transform: uppercase;
    letter-spacing: 0.06em;
}

.intel-value {
    font-family: 'DM Mono', monospace;
    font-size: 2.25rem;
    font-weight: 500;
    color: var(--active-cat);
    line-height: 1.1;
    text-shadow: 0 0 24px rgba(0, 229, 195, 0.15);
}

.intel-value.small {
    font-size: 1.5rem;
    text-shadow: none;
}

/* Capability bars */
.capability-bars {
    display: flex;
    flex-direction: column;
    gap: 8px;
    margin-bottom: 20px;
}

.cap-row {
    display: grid;
    grid-template-columns: 170px 1fr 48px;
    align-items: center;
    gap: 12px;
}

.cap-label {
    font-size: 0.72rem;
    color: #8899b4;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.cap-bar {
    height: 8px;
    background: #1a2744;
    border-radius: 4px;
    overflow: hidden;
}

.cap-fill {
    height: 100%;
    width: 0;
    background: linear-gradient(90deg, var(--active-cat), rgba(255, 255, 255, 0.06));
    border-radius: 4px;
    transition: width 0.6s cubic-bezier(0.22, 1, 0.36, 1);
}
.cap-fill.animated {
    width: var(--fill-w);
}

.cap-value {
    font-family: 'DM Mono', monospace;
    font-size: 0.78rem;
    color: #e2e8f4;
    text-align: right;
}

/* Model details row */
.model-details {
    display: flex;
    flex-wrap: wrap;
    gap: 20px;
    padding-top: 16px;
    border-top: 1px solid #121d33;
}

.detail-item {
    display: flex;
    flex-direction: column;
    gap: 2px;
    min-width: 80px;
}

.detail-label {
    font-size: 0.65rem;
    color: #556784;
    text-transform: uppercase;
    letter-spacing: 0.06em;
}

.detail-value {
    font-family: 'DM Mono', monospace;
    font-size: 0.85rem;
    color: #e2e8f4;
}

/* ---- Speech Cards ---- */
.speech-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
    gap: 16px;
}

.speech-card {
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 10px;
    padding: 22px;
    transition: border-color 0.25s ease;
    animation: fadeUp 0.4s ease both;
}
.speech-card:hover {
    border-color: var(--active-cat);
}

.speech-name {
    font-family: 'Syne', sans-serif;
    font-size: 1.05rem;
    font-weight: 700;
    color: #e2e8f4;
    margin-bottom: 4px;
}

.speech-creator {
    display: block;
    font-size: 0.72rem;
    color: var(--active-cat);
    margin-bottom: 16px;
    opacity: 0.8;
}

.metric-chips {
    display: flex;
    gap: 10px;
    flex-wrap: wrap;
}

.metric-chip {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 2px;
    padding: 10px 16px;
    background: rgba(0, 229, 195, 0.04);
    border: 1px solid #1a2744;
    border-radius: 8px;
    min-width: 72px;
}

.metric-chip.highlight {
    background: rgba(0, 229, 195, 0.08);
    border-color: var(--active-cat);
}

.chip-label {
    font-size: 0.62rem;
    color: #556784;
    text-transform: uppercase;
    letter-spacing: 0.06em;
}

.chip-value {
    font-family: 'DM Mono', monospace;
    font-size: 1.15rem;
    font-weight: 500;
    color: #e2e8f4;
}

/* ---- Loading State ---- */
.loading-container {
    padding: 24px 0;
}

.loading-bars {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.skeleton-row {
    height: 72px;
    border-radius: 8px;
}

.shimmer {
    background: linear-gradient(90deg, #0f1729 25%, #141f35 50%, #0f1729 75%);
    background-size: 200% 100%;
    animation: shimmer 1.5s ease-in-out infinite;
}

@keyframes shimmer {
    0% { background-position: 200% 0; }
    100% { background-position: -200% 0; }
}

/* ---- Error State ---- */
.error-container {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-height: 40vh;
    text-align: center;
    gap: 12px;
}

.error-icon {
    font-size: 2.5rem;
    margin-bottom: 8px;
}

.error-container h3 {
    font-family: 'Syne', sans-serif;
    font-size: 1.35rem;
    font-weight: 700;
    color: #e2e8f4;
}

.error-container p {
    color: #8899b4;
    font-size: 0.88rem;
    max-width: 420px;
}

/* ---- Empty State ---- */
.empty-state {
    text-align: center;
    padding: 64px 24px;
    color: #556784;
    font-size: 0.9rem;
}

/* ---- Load More ---- */
.load-more-container {
    text-align: center;
    padding: 32px 0;
}

/* ---- Footer ---- */
.site-footer {
    border-top: 1px solid #121d33;
    padding: 24px 32px;
    text-align: center;
}

.footer-content p {
    font-size: 0.75rem;
    color: #556784;
}

.footer-content a {
    color: #8899b4;
}
.footer-content a:hover {
    color: #00e5c3;
}

/* ---- Scrollbar ---- */
::-webkit-scrollbar {
    width: 7px;
    height: 7px;
}
::-webkit-scrollbar-track {
    background: #070b14;
}
::-webkit-scrollbar-thumb {
    background: #1a2744;
    border-radius: 4px;
}
::-webkit-scrollbar-thumb:hover {
    background: #556784;
}

::selection {
    background: rgba(0, 229, 195, 0.15);
    color: #00e5c3;
}

/* ---- Responsive ---- */
@media (max-width: 900px) {
    .header-content {
        padding: 0 16px;
        gap: 12px;
    }

    .key-input-group input {
        width: 150px;
    }

    .brand-sub {
        display: none;
    }

    .nav-scroll {
        padding: 0 16px;
    }

    .main-content {
        padding: 20px 16px;
    }

    .arena-row {
        grid-template-columns: 36px 1fr 90px;
        gap: 10px;
    }

    .arena-bar {
        display: none;
    }

    .cap-row {
        grid-template-columns: 120px 1fr 40px;
    }

    .intel-value {
        font-size: 1.75rem;
    }

    .welcome-input-group {
        flex-direction: column;
    }
}

@media (max-width: 560px) {
    .api-key-control {
        flex-direction: column;
        gap: 6px;
        align-items: flex-end;
    }

    .key-input-group {
        width: 100%;
    }

    .key-input-group input {
        flex: 1;
        width: auto;
        min-width: 0;
    }

    .arena-row {
        grid-template-columns: 28px 1fr 80px;
        padding: 10px 12px;
    }

    .elo-value {
        font-size: 0.95rem;
    }

    .model-card {
        padding: 16px;
    }

    .model-details {
        gap: 12px;
    }

    .speech-grid {
        grid-template-columns: 1fr;
    }
}
""")

# =====================================================
# FILE 3: js/config.js  <-- PASTE YOUR API KEY HERE
# =====================================================
create("js/config.js", r"""// ============================================================
//  AA Explorer — Configuration
// ============================================================
//
//  >>> PASTE YOUR ARTIFICIAL ANALYSIS API KEY BELOW <<<
//
//  Replace the value of API_KEY with your actual key.
//  Get a free key at: https://artificialanalysis.ai/api
//
//  Alternatively, you can enter the key in the browser UI;
//  it will be saved to localStorage automatically.
// ============================================================

const AA_CONFIG = {
    API_KEY: 'YOUR_ARTIFICIAL_ANALYSIS_API_KEY_HERE',
    BASE_URL: 'https://artificialanalysis.ai/api/v2'
};
""")

# =====================================================
# FILE 4: js/app.js
# =====================================================
create("js/app.js", r"""(function () {
    'use strict';

    // ===== Category & Endpoint Definitions =====
    var CATEGORIES = {
        language: {
            label: 'Language Models',
            color: '#00e5c3',
            icon: '\u2B21',
            tabs: [
                { id: 'models', label: 'All Models', endpoint: '/language/models/free', type: 'language' }
            ]
        },
        image: {
            label: 'Image Arena',
            color: '#a78bfa',
            icon: '\u25C8',
            tabs: [
                { id: 't2i', label: 'Text-to-Image', endpoint: '/media/text-to-image/models/free', type: 'arena' },
                { id: 'editing', label: 'Image Editing', endpoint: '/media/image-editing/models/free', type: 'arena' }
            ]
        },
        video: {
            label: 'Video Arena',
            color: '#fbbf24',
            icon: '\u25C9',
            tabs: [
                { id: 't2v-silent', label: 'T2V Silent', endpoint: '/media/text-to-video/models/free', type: 'arena' },
                { id: 'i2v-silent', label: 'I2V Silent', endpoint: '/media/image-to-video/models/free', type: 'arena' },
                { id: 't2v-audio', label: 'T2V + Audio', endpoint: '/media/text-to-video-audio/models/free', type: 'arena' },
                { id: 'i2v-audio', label: 'I2V + Audio', endpoint: '/media/image-to-video-audio/models/free', type: 'arena' }
            ]
        },
        speech: {
            label: 'Speech',
            color: '#fb7185',
            icon: '\u25CE',
            tabs: [
                { id: 'tts', label: 'Text-to-Speech', endpoint: '/media/text-to-speech/models/free', type: 'arena' },
                { id: 's2s', label: 'Speech-to-Speech', endpoint: '/media/speech-to-speech/models/free', type: 's2s' },
                { id: 'stt', label: 'Speech-to-Text', endpoint: '/media/speech-to-text/models/free', type: 'stt' }
            ]
        },
        music: {
            label: 'Music',
            color: '#34d399',
            icon: '\u266B',
            tabs: [
                { id: 'instrumental', label: 'Instrumental', endpoint: '/media/music/instrumental/models/free', type: 'arena' },
                { id: 'vocal', label: 'With Vocals', endpoint: '/media/music/with-vocals/models/free', type: 'arena' }
            ]
        }
    };

    // ===== State =====
    var state = {
        apiKey: '',
        activeCategory: 'language',
        activeTab: 'models',
        cache: {},
        languagePage: 1
    };

    // ===== DOM References =====
    var els = {};

    function cacheDom() {
        els.categoryNav = document.getElementById('category-nav');
        els.subNavContainer = document.getElementById('sub-nav-container');
        els.mainContent = document.getElementById('main-content');
        els.apiKeyInput = document.getElementById('api-key-input');
        els.connectBtn = document.getElementById('connect-btn');
        els.keyStatus = document.getElementById('key-status');
    }

    // ===== API Layer =====
    function apiFetch(endpoint) {
        var url = AA_CONFIG.BASE_URL + endpoint;
        return fetch(url, {
            headers: { 'x-api-key': state.apiKey }
        }).then(function (res) {
            if (res.status === 401) throw new Error('Invalid API key. Please check and try again.');
            if (res.status === 429) throw new Error('Rate limited. Please wait a moment and retry.');
            if (res.status === 403) throw new Error('Access denied. This endpoint may require a higher tier.');
            if (!res.ok) throw new Error('API error (' + res.status + '). Please try again.');
            return res.json();
        });
    }

    // ===== Key Management =====
    function handleConnect() {
        var key = '';
        if (els.apiKeyInput && els.apiKeyInput.value) key = els.apiKeyInput.value.trim();
        if (!key) {
            var wInput = document.getElementById('welcome-api-input');
            if (wInput && wInput.value) key = wInput.value.trim();
        }
        if (!key) return;
        state.apiKey = key;
        try { localStorage.setItem('aa_api_key', key); } catch (e) {}
        updateStatus(true);
        state.cache = {};
        state.languagePage = 1;
        loadData();
    }

    function loadSavedKey() {
        var saved = null;
        try { saved = localStorage.getItem('aa_api_key'); } catch (e) {}
        if (saved) {
            state.apiKey = saved;
            return true;
        }
        if (AA_CONFIG.API_KEY && AA_CONFIG.API_KEY !== 'YOUR_ARTIFICIAL_ANALYSIS_API_KEY_HERE') {
            state.apiKey = AA_CONFIG.API_KEY;
            return true;
        }
        return false;
    }

    function updateStatus(connected) {
        if (!els.keyStatus) return;
        var dot = els.keyStatus.querySelector('.status-dot');
        var text = els.keyStatus.querySelector('.status-text');
        if (connected) {
            dot.classList.add('connected');
            text.textContent = 'Connected';
        } else {
            dot.classList.remove('connected');
            text.textContent = 'Not connected';
        }
    }

    // ===== Navigation =====
    function renderCategoryNav() {
        var html = '';
        Object.keys(CATEGORIES).forEach(function (id) {
            var cat = CATEGORIES[id];
            var active = id === state.activeCategory ? ' active' : '';
            html += '<button class="nav-btn' + active + '" data-category="' + id + '" role="tab">';
            html += '<span class="nav-icon">' + cat.icon + '</span>';
            html += '<span class="nav-label">' + cat.label + '</span>';
            html += '</button>';
        });
        els.categoryNav.innerHTML = html;
    }

    function renderSubNav() {
        var cat = CATEGORIES[state.activeCategory];
        var html = '<div class="sub-tabs">';
        cat.tabs.forEach(function (tab) {
            var active = tab.id === state.activeTab ? ' active' : '';
            html += '<button class="sub-tab' + active + '" data-tab="' + tab.id + '">' + tab.label + '</button>';
        });
        html += '</div>';
        els.subNavContainer.innerHTML = html;
    }

    function switchCategory(catId) {
        if (!CATEGORIES[catId]) return;
        state.activeCategory = catId;
        state.activeTab = CATEGORIES[catId].tabs[0].id;
        document.documentElement.style.setProperty('--active-cat', CATEGORIES[catId].color);
        renderCategoryNav();
        renderSubNav();
        if (state.apiKey) loadData();
    }

    function switchTab(tabId) {
        state.activeTab = tabId;
        renderSubNav();
        if (state.apiKey) loadData();
    }

    // ===== Data Loading =====
    function loadData() {
        var cat = CATEGORIES[state.activeCategory];
        var tab = null;
        for (var i = 0; i < cat.tabs.length; i++) {
            if (cat.tabs[i].id === state.activeTab) { tab = cat.tabs[i]; break; }
        }
        if (!tab) return;

        var cacheKey = state.activeCategory + ':' + state.activeTab;
        if (state.cache[cacheKey]) {
            renderContent(state.cache[cacheKey], tab.type, tab.endpoint);
            return;
        }

        showLoading();

        apiFetch(tab.endpoint).then(function (data) {
            state.cache[cacheKey] = data;
            renderContent(data, tab.type, tab.endpoint);
        }).catch(function (err) {
            showError(err.message);
        });
    }

    // ===== Render Helpers =====
    function showLoading() {
        var rows = '';
        for (var i = 0; i < 5; i++) rows += '<div class="shimmer skeleton-row"></div>';
        els.mainContent.innerHTML = '<div class="loading-container"><div class="loading-bars">' + rows + '</div></div>';
    }

    function showError(message) {
        els.mainContent.innerHTML =
            '<div class="error-container">' +
            '<div class="error-icon">&#9888;</div>' +
            '<h3>Something went wrong</h3>' +
            '<p>' + message + '</p>' +
            '<button class="btn-primary" id="retry-btn">Retry</button>' +
            '</div>';
        var retryBtn = document.getElementById('retry-btn');
        if (retryBtn) retryBtn.addEventListener('click', function () { loadData(); });
    }

    function showWelcome() {
        els.mainContent.innerHTML =
            '<div class="welcome-screen"><div class="welcome-inner">' +
            '<div class="welcome-glyph">&#x2B21;</div>' +
            '<h2>Explore AI Model Benchmarks</h2>' +
            '<p>Enter your Artificial Analysis API key to access live benchmark data across language models, image, video, speech, and music generation.</p>' +
            '<div class="welcome-input-group">' +
            '<input type="password" id="welcome-api-input" placeholder="Paste your API key..." autocomplete="off" spellcheck="false">' +
            '<button id="welcome-connect-btn" class="btn-primary btn-large">Connect</button>' +
            '</div>' +
            '<a class="welcome-link" href="https://artificialanalysis.ai/api" target="_blank" rel="noopener">Get a free API key &rarr;</a>' +
            '</div></div>';

        var wBtn = document.getElementById('welcome-connect-btn');
        var wInput = document.getElementById('welcome-api-input');
        if (wBtn) wBtn.addEventListener('click', handleConnect);
        if (wInput) wInput.addEventListener('keydown', function (e) { if (e.key === 'Enter') handleConnect(); });
    }

    function animateBars() {
        requestAnimationFrame(function () {
            requestAnimationFrame(function () {
                var fills = document.querySelectorAll('.cap-fill, .arena-bar-fill');
                for (var i = 0; i < fills.length; i++) fills[i].classList.add('animated');
            });
        });
    }

    function setupSearch() {
        var input = document.getElementById('search-input');
        if (!input) return;
        input.addEventListener('input', function () {
            var q = this.value.toLowerCase();
            var items = document.querySelectorAll('[data-name]');
            for (var i = 0; i < items.length; i++) {
                var name = items[i].getAttribute('data-name') || '';
                items[i].style.display = name.indexOf(q) !== -1 ? '' : 'none';
            }
        });
    }

    function esc(str) {
        if (str == null) return '';
        return String(str).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    function fmtNum(val, decimals) {
        if (val == null) return '\u2014';
        return Number(val).toFixed(decimals);
    }

    // ===== Content Router =====
    function renderContent(data, type, endpoint) {
        switch (type) {
            case 'language': renderLanguageModels(data, endpoint); break;
            case 'arena': renderArena(data, endpoint); break;
            case 's2s': renderS2S(data, endpoint); break;
            case 'stt': renderSTT(data, endpoint); break;
        }
    }

    // ===== Language Models =====
    function renderLanguageModels(data, endpoint) {
        var models = data.data || [];
        var pagination = data.pagination || {};

        var html = '<div class="section-header">';
        html += '<div class="section-title-row"><h2>Language Models</h2>';
        html += '<span class="endpoint-badge">GET ' + esc(endpoint) + '</span></div>';
        html += '<p class="section-sub">' + models.length + ' models \u00B7 Intelligence Index v' + (data.intelligence_index_version || '?') + '</p>';
        html += '</div>';

        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += '<div class="models-grid">';

        for (var i = 0; i < models.length; i++) {
            var m = models[i];
            var evals = m.evaluations || {};
            var pricing = m.pricing || {};
            var perf = m.performance || {};
            var intel = evals.artificial_analysis_intelligence_index;

            var caps = [
                { label: 'Finance & Accounting', value: evals.artificial_analysis_finance_and_accounting_index },
                { label: 'Strategy & Ops', value: evals.artificial_analysis_strategy_and_ops_index },
                { label: 'Legal', value: evals.artificial_analysis_legal_index },
                { label: 'Healthcare & Medical', value: evals.artificial_analysis_healthcare_and_medical_index },
                { label: 'Engineering', value: evals.artificial_analysis_engineering_index },
                { label: 'Economics', value: evals.artificial_analysis_economics_index }
            ];

            html += '<div class="model-card" data-name="' + esc((m.name || '').toLowerCase()) + '" style="animation-delay:' + (i * 0.05) + 's">';
            html += '<div class="model-card-header"><div>';
            html += '<h3 class="model-name">' + esc(m.name) + '</h3>';
            html += '<span class="model-creator">' + esc(m.model_creator ? m.model_creator.name : '') + '</span>';
            html += '</div><div class="model-date">' + esc(m.release_date || '') + '</div></div>';

            html += '<div class="intel-row">';
            html += '<div class="intel-block"><span class="intel-label">Intelligence Index</span>';
            html += '<span class="intel-value">' + fmtNum(intel, 1) + '</span></div>';
            html += '<div class="intel-block"><span class="intel-label">Coding Index</span>';
            html += '<span class="intel-value small">' + fmtNum(evals.artificial_analysis_coding_index, 1) + '</span></div>';
            html += '<div class="intel-block"><span class="intel-label">Agentic Index</span>';
            html += '<span class="intel-value small">' + fmtNum(evals.artificial_analysis_agentic_index, 1) + '</span></div>';
            html += '</div>';

            html += '<div class="capability-bars">';
            for (var c = 0; c < caps.length; c++) {
                var cap = caps[c];
                if (cap.value == null) continue;
                var pct = Math.min(cap.value, 100);
                html += '<div class="cap-row">';
                html += '<span class="cap-label">' + esc(cap.label) + '</span>';
                html += '<div class="cap-bar"><div class="cap-fill" style="--fill-w:' + pct + '%"></div></div>';
                html += '<span class="cap-value">' + fmtNum(cap.value, 1) + '</span>';
                html += '</div>';
            }
            html += '</div>';

            html += '<div class="model-details">';
            html += '<div class="detail-item"><span class="detail-label">Input</span><span class="detail-value">$' + fmtNum(pricing.price_1m_input_tokens, 2) + '/M</span></div>';
            html += '<div class="detail-item"><span class="detail-label">Output</span><span class="detail-value">$' + fmtNum(pricing.price_1m_output_tokens, 2) + '/M</span></div>';
            html += '<div class="detail-item"><span class="detail-label">Cache Hit</span><span class="detail-value">$' + fmtNum(pricing.price_1m_cache_hit_tokens, 2) + '/M</span></div>';
            html += '<div class="detail-item"><span class="detail-label">Speed</span><span class="detail-value">' + fmtNum(perf.median_output_tokens_per_second, 1) + ' tok/s</span></div>';
            html += '<div class="detail-item"><span class="detail-label">TTFT</span><span class="detail-value">' + fmtNum(perf.median_time_to_first_token_seconds, 2) + 's</span></div>';
            html += '<div class="detail-item"><span class="detail-label">TTFAT</span><span class="detail-value">' + fmtNum(perf.median_time_to_first_answer_token_seconds, 1) + 's</span></div>';
            html += '<div class="detail-item"><span class="detail-label">E2E</span><span class="detail-value">' + fmtNum(perf.median_end_to_end_response_time_seconds, 1) + 's</span></div>';
            html += '</div>';

            html += '</div>';
        }

        html += '</div>';

        if (pagination.has_more) {
            html += '<div class="load-more-container"><button class="btn-primary" id="load-more-btn">Load More Models</button></div>';
        }

        els.mainContent.innerHTML = html;
        animateBars();
        setupSearch();

        var loadBtn = document.getElementById('load-more-btn');
        if (loadBtn) {
            loadBtn.addEventListener('click', function () {
                loadBtn.textContent = 'Loading...';
                state.languagePage++;
                apiFetch('/language/models/free?page=' + state.languagePage).then(function (more) {
                    var ck = 'language:models';
                    if (state.cache[ck]) {
                        state.cache[ck].data = state.cache[ck].data.concat(more.data || []);
                        state.cache[ck].pagination = more.pagination || {};
                    }
                    renderLanguageModels(state.cache[ck], endpoint);
                }).catch(function (err) {
                    loadBtn.textContent = 'Load More Models';
                    showError(err.message);
                });
            });
        }
    }

    // ===== Arena Rankings (Image, Video, Music, TTS) =====
    function renderArena(data, endpoint) {
        var models = data.data || [];

        if (models.length === 0) {
            els.mainContent.innerHTML = '<div class="empty-state"><p>No ranked models available.</p></div>';
            return;
        }

        var elos = [];
        for (var i = 0; i < models.length; i++) {
            if (models[i].elo != null) elos.push(models[i].elo);
        }
        var minElo = elos.length ? Math.min.apply(null, elos) : 0;
        var maxElo = elos.length ? Math.max.apply(null, elos) : 100;
        var range = maxElo - minElo || 1;

        var tab = null;
        var cat = CATEGORIES[state.activeCategory];
        for (var t = 0; t < cat.tabs.length; t++) {
            if (cat.tabs[t].id === state.activeTab) { tab = cat.tabs[t]; break; }
        }

        var html = '<div class="section-header">';
        html += '<div class="section-title-row"><h2>' + esc(tab ? tab.label : 'Arena Rankings') + '</h2>';
        html += '<span class="endpoint-badge">GET ' + esc(endpoint) + '</span></div>';
        html += '<p class="section-sub">' + models.length + ' ranked models</p>';
        html += '</div>';

        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += '<div class="arena-list">';

        for (var j = 0; j < models.length; j++) {
            var m = models[j];
            var barPct = m.elo != null ? Math.max(5, 30 + ((m.elo - minElo) / range) * 70) : 0;

            html += '<div class="arena-row" data-name="' + esc((m.name || '').toLowerCase()) + '" style="animation-delay:' + (j * 0.04) + 's">';
            html += '<div class="arena-rank">' + (j + 1) + '</div>';
            html += '<div class="arena-info">';
            html += '<div class="arena-name">' + esc(m.name) + '</div>';
            html += '<div class="arena-creator">' + esc(m.model_creator ? m.model_creator.name : '') + '</div>';
            html += '</div>';
            html += '<div class="arena-bar"><div class="arena-bar-fill" style="--bar-width:' + barPct + '%"></div></div>';
            html += '<div class="arena-score">';
            html += '<span class="elo-value">' + (m.elo != null ? m.elo : '\u2014') + '</span>';
            html += '<span class="ci-value">' + (m.ci_95 != null ? '\u00B1' + m.ci_95 : '') + '</span>';
            html += '</div>';
            html += '</div>';
        }

        html += '</div>';
        els.mainContent.innerHTML = html;
        animateBars();
        setupSearch();
    }

    // ===== Speech-to-Speech =====
    function renderS2S(data, endpoint) {
        var models = data.data || [];

        var html = '<div class="section-header">';
        html += '<div class="section-title-row"><h2>Speech-to-Speech Models</h2>';
        html += '<span class="endpoint-badge">GET ' + esc(endpoint) + '</span></div>';
        html += '<p class="section-sub">' + models.length + ' models</p>';
        html += '</div>';
        html += '<div class="speech-grid">';

        for (var i = 0; i < models.length; i++) {
            var m = models[i];
            html += '<div class="speech-card" style="animation-delay:' + (i * 0.05) + 's">';
            html += '<h3 class="speech-name">' + esc(m.name) + '</h3>';
            html += '<span class="speech-creator">' + esc(m.model_creator ? m.model_creator.name : '') + '</span>';
            html += '<div class="metric-chips">';
            html += '<div class="metric-chip"><span class="chip-label">BBA</span><span class="chip-value">' + fmtNum(m.bba_score, 2) + '</span></div>';
            html += '<div class="metric-chip"><span class="chip-label">FDB</span><span class="chip-value">' + fmtNum(m.fdb_score, 2) + '</span></div>';
            html += '<div class="metric-chip"><span class="chip-label">\u03C4-Voice</span><span class="chip-value">' + fmtNum(m.tau_voice_score, 2) + '</span></div>';
            html += '</div></div>';
        }

        html += '</div>';
        els.mainContent.innerHTML = html;
    }

    // ===== Speech-to-Text =====
    function renderSTT(data, endpoint) {
        var models = data.data || [];

        var html = '<div class="section-header">';
        html += '<div class="section-title-row"><h2>Speech-to-Text Models</h2>';
        html += '<span class="endpoint-badge">GET ' + esc(endpoint) + '</span></div>';
        html += '<p class="section-sub">' + models.length + ' models</p>';
        html += '</div>';
        html += '<div class="speech-grid">';

        for (var i = 0; i < models.length; i++) {
            var m = models[i];
            html += '<div class="speech-card" style="animation-delay:' + (i * 0.05) + 's">';
            html += '<h3 class="speech-name">' + esc(m.name) + '</h3>';
            html += '<span class="speech-creator">' + esc(m.model_creator ? m.model_creator.name : '') + '</span>';
            html += '<div class="metric-chips">';
            html += '<div class="metric-chip highlight"><span class="chip-label">WER Index</span><span class="chip-value">' + fmtNum(m.aa_wer_index, 3) + '</span></div>';
            html += '</div></div>';
        }

        html += '</div>';
        els.mainContent.innerHTML = html;
    }

    // ===== Event Binding =====
    function bindEvents() {
        els.categoryNav.addEventListener('click', function (e) {
            var btn = e.target.closest('.nav-btn');
            if (btn) switchCategory(btn.getAttribute('data-category'));
        });

        els.subNavContainer.addEventListener('click', function (e) {
            var btn = e.target.closest('.sub-tab');
            if (btn) switchTab(btn.getAttribute('data-tab'));
        });

        els.connectBtn.addEventListener('click', handleConnect);
        els.apiKeyInput.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') handleConnect();
        });
    }

    // ===== Init =====
    function init() {
        cacheDom();
        renderCategoryNav();
        renderSubNav();
        document.documentElement.style.setProperty('--active-cat', CATEGORIES[state.activeCategory].color);
        bindEvents();

        if (loadSavedKey()) {
            updateStatus(true);
            if (els.apiKeyInput) els.apiKeyInput.value = state.apiKey;
            loadData();
        } else {
            updateStatus(false);
            showWelcome();
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();
""")

print("")
print("All files created. Project structure:")
print("  index.html")
print("  css/styles.css")
print("  js/config.js   <-- PASTE YOUR API KEY HERE")
print("  js/app.js")
print("")
print("Run with:  python3 -m http.server 8000")
print("Then open: http://localhost:8000")
PYEOF