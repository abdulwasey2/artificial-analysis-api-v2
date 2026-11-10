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
        print(f"OK INSERTED: {path}")
    elif new_code in t:
        print(f"ALREADY: {path}")
    else:
        print(f"FAILED ANCHOR NOT FOUND: {path}")

# =====================================================
# 1. CSS: Theme toggle + sort control + full light theme
# =====================================================
edit("css/styles.css",
    r"""/* ---- Responsive ---- */""",
    r"""/* ---- Theme Toggle ---- */
.theme-toggle {
    width: 38px;
    height: 38px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 8px;
    color: #8899b4;
    font-size: 1.15rem;
    cursor: pointer;
    transition: all 0.2s ease;
    flex-shrink: 0;
    line-height: 1;
}
.theme-toggle:hover {
    border-color: #00e5c3;
    color: #00e5c3;
}

/* ---- Sort Control ---- */
.sort-control {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 16px;
}
.sort-control label {
    font-size: 0.72rem;
    color: #556784;
    text-transform: uppercase;
    letter-spacing: 0.06em;
}
.sort-control select {
    padding: 6px 12px;
    background: #0f1729;
    border: 1px solid #1a2744;
    border-radius: 6px;
    color: #e2e8f4;
    font-family: 'DM Mono', monospace;
    font-size: 0.75rem;
    outline: none;
    cursor: pointer;
    transition: border-color 0.2s ease;
}
.sort-control select:focus {
    border-color: #00e5c3;
}
.sort-control select option {
    background: #0f1729;
    color: #e2e8f4;
}

/* ---- Light Theme ---- */
body[data-theme="light"] {
    color: #1e293b;
    background: #f0f2f8;
}
body[data-theme="light"] .grain-overlay { opacity: 0.018; }
body[data-theme="light"] .top-glow {
    background: linear-gradient(90deg, transparent 5%, #0891b2 50%, transparent 95%);
    opacity: 0.25;
}
body[data-theme="light"] .site-header {
    background: rgba(255, 255, 255, 0.92);
    border-bottom-color: #d1d5e8;
}
body[data-theme="light"] .brand-text h1 { color: #1e293b; }
body[data-theme="light"] .brand-sub { color: #7c8db5; }
body[data-theme="light"] .brand-mark {
    background: rgba(8, 145, 178, 0.08);
    border-color: #0891b2;
    color: #0891b2;
}
body[data-theme="light"] .key-input-group input {
    background: #e8ecf5;
    border-color: #c5cde5;
    color: #1e293b;
}
body[data-theme="light"] .key-input-group input:focus { border-color: #0891b2; }
body[data-theme="light"] .key-status { color: #7c8db5; }
body[data-theme="light"] .status-dot { background: #c5cde5; }
body[data-theme="light"] .status-dot.connected {
    background: #0891b2;
    box-shadow: 0 0 8px rgba(8, 145, 178, 0.3);
}
body[data-theme="light"] .btn-primary {
    background: #0891b2;
    color: #ffffff;
}
body[data-theme="light"] .btn-primary:hover { background: #0e7490; }
body[data-theme="light"] .category-nav {
    background: rgba(255, 255, 255, 0.92);
    border-bottom-color: #d1d5e8;
}
body[data-theme="light"] .nav-btn { color: #7c8db5; }
body[data-theme="light"] .nav-btn:hover { color: #1e293b; }
body[data-theme="light"] .sub-nav-bar {
    background: #e8ecf5;
    border-bottom-color: #d1d5e8;
}
body[data-theme="light"] .sub-tab {
    border-color: #c5cde5;
    color: #7c8db5;
}
body[data-theme="light"] .sub-tab:hover {
    border-color: #7c8db5;
    color: #1e293b;
}
body[data-theme="light"] .sub-tab.active {
    background: rgba(8, 145, 178, 0.08);
}
body[data-theme="light"] .welcome-inner h2 { color: #1e293b; }
body[data-theme="light"] .welcome-inner p { color: #5a6d94; }
body[data-theme="light"] .welcome-glyph {
    color: #0891b2;
    text-shadow: none;
    animation: none;
}
body[data-theme="light"] .welcome-input-group input {
    background: #e8ecf5;
    border-color: #c5cde5;
    color: #1e293b;
}
body[data-theme="light"] .welcome-input-group input:focus { border-color: #0891b2; }
body[data-theme="light"] .welcome-link { color: #7c8db5; }
body[data-theme="light"] .welcome-link:hover { color: #0891b2; }
body[data-theme="light"] .initial-loading { color: #7c8db5; }
body[data-theme="light"] .section-header h2 { color: #1e293b; }
body[data-theme="light"] .endpoint-badge {
    background: rgba(8, 145, 178, 0.06);
    border-color: #c5cde5;
    color: #7c8db5;
}
body[data-theme="light"] .section-sub { color: #7c8db5; }
body[data-theme="light"] .search-bar input {
    background: #e8ecf5;
    border-color: #c5cde5;
    color: #1e293b;
}
body[data-theme="light"] .search-bar input::placeholder { color: #7c8db5; }
body[data-theme="light"] .arena-row {
    background: #ffffff;
    border-color: transparent;
}
body[data-theme="light"] .arena-row:hover {
    background: #e8ecf5;
    border-color: #d1d5e8;
}
body[data-theme="light"] .arena-name { color: #1e293b; }
body[data-theme="light"] .arena-creator { color: #7c8db5; }
body[data-theme="light"] .arena-bar { background: #d1d5e8; }
body[data-theme="light"] .elo-value { color: #1e293b; }
body[data-theme="light"] .ci-value { color: #7c8db5; }
body[data-theme="light"] .model-card {
    background: #ffffff;
    border-color: #d1d5e8;
}
body[data-theme="light"] .model-card:hover {
    border-color: #0891b2;
    box-shadow: 0 2px 16px rgba(8, 145, 178, 0.08);
}
body[data-theme="light"] .model-name { color: #1e293b; }
body[data-theme="light"] .model-date { color: #7c8db5; }
body[data-theme="light"] .intel-label { color: #7c8db5; }
body[data-theme="light"] .intel-value { text-shadow: none; }
body[data-theme="light"] .cap-label { color: #5a6d94; }
body[data-theme="light"] .cap-bar { background: #d1d5e8; }
body[data-theme="light"] .cap-value { color: #1e293b; }
body[data-theme="light"] .model-details { border-top-color: #e8ecf5; }
body[data-theme="light"] .detail-label { color: #7c8db5; }
body[data-theme="light"] .detail-value { color: #1e293b; }
body[data-theme="light"] .speech-card {
    background: #ffffff;
    border-color: #d1d5e8;
}
body[data-theme="light"] .speech-card:hover { border-color: #0891b2; }
body[data-theme="light"] .speech-name { color: #1e293b; }
body[data-theme="light"] .metric-chip {
    background: rgba(8, 145, 178, 0.04);
    border-color: #d1d5e8;
}
body[data-theme="light"] .metric-chip.highlight {
    background: rgba(8, 145, 178, 0.08);
}
body[data-theme="light"] .chip-label { color: #7c8db5; }
body[data-theme="light"] .chip-value { color: #1e293b; }
body[data-theme="light"] .shimmer {
    background: linear-gradient(90deg, #e8ecf5 25%, #f0f2f8 50%, #e8ecf5 75%);
    background-size: 200% 100%;
}
body[data-theme="light"] .error-container h3 { color: #1e293b; }
body[data-theme="light"] .error-container p { color: #5a6d94; }
body[data-theme="light"] .empty-state { color: #7c8db5; }
body[data-theme="light"] .site-footer { border-top-color: #e8ecf5; }
body[data-theme="light"] .footer-content p { color: #7c8db5; }
body[data-theme="light"] .footer-content a { color: #5a6d94; }
body[data-theme="light"] .footer-content a:hover { color: #0891b2; }
body[data-theme="light"] ::selection {
    background: rgba(8, 145, 178, 0.15);
    color: #0891b2;
}
body[data-theme="light"] .theme-toggle {
    background: #e8ecf5;
    border-color: #c5cde5;
    color: #7c8db5;
}
body[data-theme="light"] .theme-toggle:hover {
    border-color: #0891b2;
    color: #0891b2;
}
body[data-theme="light"] .sort-control label { color: #7c8db5; }
body[data-theme="light"] .sort-control select {
    background: #e8ecf5;
    border-color: #c5cde5;
    color: #1e293b;
}
body[data-theme="light"] .sort-control select option {
    background: #ffffff;
    color: #1e293b;
}
body[data-theme="light"] .sort-control select:focus { border-color: #0891b2; }

/* ---- Responsive ---- */""")

# =====================================================
# 2. HTML: Add theme toggle button in header
# =====================================================
edit("index.html",
    r"""            <div class="api-key-control">
                <div class="key-input-group">""",
    r"""            <div class="api-key-control">
                <button class="theme-toggle" id="theme-toggle" aria-label="Toggle theme">&#9728;</button>
                <div class="key-input-group">""")

# =====================================================
# 3. JS: Add sortBy to state
# =====================================================
edit("js/app.js",
    r"""        cache: {},
        languagePage: 1
    };""",
    r"""        cache: {},
        languagePage: 1,
        sortBy: 'default'
    };""")

# =====================================================
# 4. JS: Add theme + sort functions after fmtNum
# =====================================================
insert_after("js/app.js",
    r"""        return Number(val).toFixed(decimals);
    }""",
    r"""
    // ===== Theme Management =====
    var CAT_COLORS_LIGHT = {
        language: '#0891b2',
        image: '#7c3aed',
        video: '#d97706',
        speech: '#e11d48',
        music: '#059669'
    };

    function initTheme() {
        var saved = null;
        try { saved = localStorage.getItem('aa_theme'); } catch (e) {}
        if (saved === 'light') {
            document.body.setAttribute('data-theme', 'light');
        }
        updateThemeIcon();
    }

    function toggleTheme() {
        var isLight = document.body.getAttribute('data-theme') === 'light';
        if (isLight) {
            document.body.removeAttribute('data-theme');
            try { localStorage.setItem('aa_theme', 'dark'); } catch (e) {}
        } else {
            document.body.setAttribute('data-theme', 'light');
            try { localStorage.setItem('aa_theme', 'light'); } catch (e) {}
        }
        updateThemeIcon();
        updateActiveCatColor();
    }

    function updateThemeIcon() {
        var btn = document.getElementById('theme-toggle');
        if (!btn) return;
        var isLight = document.body.getAttribute('data-theme') === 'light';
        btn.innerHTML = isLight ? '\u263E' : '\u2600';
    }

    function updateActiveCatColor() {
        var isLight = document.body.getAttribute('data-theme') === 'light';
        var cat = CATEGORIES[state.activeCategory];
        var color = isLight ? (CAT_COLORS_LIGHT[state.activeCategory] || cat.color) : cat.color;
        document.documentElement.style.setProperty('--active-cat', color);
    }

    // ===== Sort Management =====
    function getSortedModels(models, type) {
        if (state.sortBy === 'default') return models.slice();
        var sorted = models.slice();
        if (state.sortBy === 'name-asc') {
            sorted.sort(function(a, b) { return (a.name || '').localeCompare(b.name || ''); });
        } else if (state.sortBy === 'name-desc') {
            sorted.sort(function(a, b) { return (b.name || '').localeCompare(a.name || ''); });
        } else if (state.sortBy === 'newest') {
            sorted.sort(function(a, b) { return (b.release_date || '').localeCompare(a.release_date || ''); });
        } else if (state.sortBy === 'oldest') {
            sorted.sort(function(a, b) { return (a.release_date || '').localeCompare(b.release_date || ''); });
        } else if (state.sortBy === 'score-desc') {
            sorted.sort(function(a, b) {
                var sa = type === 'arena' ? (a.elo || 0) : ((a.evaluations || {}).artificial_analysis_intelligence_index || 0);
                var sb = type === 'arena' ? (b.elo || 0) : ((b.evaluations || {}).artificial_analysis_intelligence_index || 0);
                return sb - sa;
            });
        } else if (state.sortBy === 'score-asc') {
            sorted.sort(function(a, b) {
                var sa = type === 'arena' ? (a.elo || 0) : ((a.evaluations || {}).artificial_analysis_intelligence_index || 0);
                var sb = type === 'arena' ? (b.elo || 0) : ((b.evaluations || {}).artificial_analysis_intelligence_index || 0);
                return sa - sb;
            });
        }
        return sorted;
    }

    function getSortControlHTML() {
        return '<div class="sort-control">' +
            '<label for="sort-select">Sort by</label>' +
            '<select id="sort-select">' +
            '<option value="default"' + (state.sortBy === 'default' ? ' selected' : '') + '>Default</option>' +
            '<option value="newest"' + (state.sortBy === 'newest' ? ' selected' : '') + '>Newest First</option>' +
            '<option value="oldest"' + (state.sortBy === 'oldest' ? ' selected' : '') + '>Oldest First</option>' +
            '<option value="score-desc"' + (state.sortBy === 'score-desc' ? ' selected' : '') + '>Score: High to Low</option>' +
            '<option value="score-asc"' + (state.sortBy === 'score-asc' ? ' selected' : '') + '>Score: Low to High</option>' +
            '<option value="name-asc"' + (state.sortBy === 'name-asc' ? ' selected' : '') + '>Name: A to Z</option>' +
            '<option value="name-desc"' + (state.sortBy === 'name-desc' ? ' selected' : '') + '>Name: Z to A</option>' +
            '</select>' +
            '</div>';
    }

    function setupSort(type) {
        var sel = document.getElementById('sort-select');
        if (!sel) return;
        sel.addEventListener('change', function () {
            state.sortBy = this.value;
            var cat = CATEGORIES[state.activeCategory];
            var tab = null;
            for (var i = 0; i < cat.tabs.length; i++) {
                if (cat.tabs[i].id === state.activeTab) { tab = cat.tabs[i]; break; }
            }
            if (!tab) return;
            var cacheKey = state.activeCategory + ':' + state.activeTab;
            if (state.cache[cacheKey]) {
                renderContent(state.cache[cacheKey], tab.type, tab.endpoint);
            }
        });
    }""")

# =====================================================
# 5. JS: switchCategory uses updateActiveCatColor
# =====================================================
edit("js/app.js",
    r"""        document.documentElement.style.setProperty('--active-cat', CATEGORIES[catId].color);""",
    r"""        updateActiveCatColor();""")

# =====================================================
# 6. JS: init adds initTheme call
# =====================================================
edit("js/app.js",
    r"""    function init() {
        cacheDom();
        renderCategoryNav();""",
    r"""    function init() {
        cacheDom();
        initTheme();
        renderCategoryNav();""")

# =====================================================
# 7. JS: init uses updateActiveCatColor
# =====================================================
edit("js/app.js",
    r"""        document.documentElement.style.setProperty('--active-cat', CATEGORIES[state.activeCategory].color);""",
    r"""        updateActiveCatColor();""")

# =====================================================
# 8. JS: bindEvents adds theme toggle listener
# =====================================================
edit("js/app.js",
    r"""        els.connectBtn.addEventListener('click', handleConnect);""",
    r"""        els.connectBtn.addEventListener('click', handleConnect);
        var themeBtn = document.getElementById('theme-toggle');
        if (themeBtn) themeBtn.addEventListener('click', toggleTheme);""")

# =====================================================
# 9. JS: renderLanguageModels uses sorted models
# =====================================================
edit("js/app.js",
    r"""        var models = data.data || [];
        var pagination = data.pagination || {};""",
    r"""        var models = getSortedModels(data.data || [], 'language');
        var pagination = data.pagination || {};""")

# =====================================================
# 10. JS: renderLanguageModels adds sort control
# =====================================================
edit("js/app.js",
    r"""        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += '<div class="models-grid">';""",
    r"""        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += getSortControlHTML();
        html += '<div class="models-grid">';""")

# =====================================================
# 11. JS: renderLanguageModels calls setupSort
# =====================================================
edit("js/app.js",
    r"""        setupSearch();

        var loadBtn = document.getElementById('load-more-btn');""",
    r"""        setupSearch();
        setupSort('language');

        var loadBtn = document.getElementById('load-more-btn');""")

# =====================================================
# 12. JS: renderArena uses sorted models
# =====================================================
edit("js/app.js",
    r"""        var models = data.data || [];

        if (models.length === 0) {""",
    r"""        var models = getSortedModels(data.data || [], 'arena');

        if (models.length === 0) {""")

# =====================================================
# 13. JS: renderArena adds sort control
# =====================================================
edit("js/app.js",
    r"""        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += '<div class="arena-list">';""",
    r"""        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += getSortControlHTML();
        html += '<div class="arena-list">';""")

# =====================================================
# 14. JS: renderArena calls setupSort
# =====================================================
edit("js/app.js",
    r"""        setupSearch();
    }

    // ===== Speech-to-Speech =====""",
    r"""        setupSearch();
        setupSort('arena');
    }

    // ===== Speech-to-Speech =====""")

print("")
print("All done. Restart server.py and hard-refresh the browser.")
PYEOF