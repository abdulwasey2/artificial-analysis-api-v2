(function () {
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
        viewData: null,   // sirf current view ka fresh response (cache nahi)
        requestSeq: 0,    // purane in-flight responses ignore karne ke liye
        languagePage: 1,
        sortBy: 'default'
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
        // Unique URL + no-store => browser/proxy cache kabhi use nahi hoga
        var sep = endpoint.indexOf('?') === -1 ? '?' : '&';
        var url = AA_CONFIG.BASE_URL + endpoint + sep + '_aa_ts=' +
            Date.now() + '-' + Math.random().toString(36).slice(2, 8);
        return fetch(url, {
            cache: 'no-store',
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
        try { localStorage.setItem('aa_api_key', key); } catch (e) { }
        updateStatus(true);
        state.viewData = null;
        state.requestSeq++;   // purani request ka response discard ho jayega
        state.languagePage = 1;
        loadData();
    }

    function loadSavedKey() {
        var saved = null;
        try { saved = localStorage.getItem('aa_api_key'); } catch (e) { }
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
        updateActiveCatColor();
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

        // Koi cache lookup nahi — har baar nayi API call
        state.languagePage = 1;
        state.viewData = null;
        var seq = ++state.requestSeq;

        showLoading();

        apiFetch(tab.endpoint).then(function (data) {
            if (seq !== state.requestSeq) return;   // view badal chuka, response purana hai
            state.viewData = data;                  // sirf abhi ka fetched data
            renderContent(data, tab.type, tab.endpoint);
        }).catch(function (err) {
            if (seq !== state.requestSeq) return;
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
        try { saved = localStorage.getItem('aa_theme'); } catch (e) { }
        if (saved === 'light') {
            document.body.setAttribute('data-theme', 'light');
        }
        updateThemeIcon();
    }

    function toggleTheme() {
        var isLight = document.body.getAttribute('data-theme') === 'light';
        if (isLight) {
            document.body.removeAttribute('data-theme');
            try { localStorage.setItem('aa_theme', 'dark'); } catch (e) { }
        } else {
            document.body.setAttribute('data-theme', 'light');
            try { localStorage.setItem('aa_theme', 'light'); } catch (e) { }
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
            sorted.sort(function (a, b) { return (a.name || '').localeCompare(b.name || ''); });
        } else if (state.sortBy === 'name-desc') {
            sorted.sort(function (a, b) { return (b.name || '').localeCompare(a.name || ''); });
        } else if (state.sortBy === 'newest') {
            sorted.sort(function (a, b) { return (b.release_date || '').localeCompare(a.release_date || ''); });
        } else if (state.sortBy === 'oldest') {
            sorted.sort(function (a, b) { return (a.release_date || '').localeCompare(b.release_date || ''); });
        } else if (state.sortBy === 'score-desc') {
            sorted.sort(function (a, b) {
                var sa = type === 'arena' ? (a.elo || 0) : ((a.evaluations || {}).artificial_analysis_intelligence_index || 0);
                var sb = type === 'arena' ? (b.elo || 0) : ((b.evaluations || {}).artificial_analysis_intelligence_index || 0);
                return sb - sa;
            });
        } else if (state.sortBy === 'score-asc') {
            sorted.sort(function (a, b) {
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
            loadData();   // sort badalne par bhi server se taaza data
        });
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
        var models = getSortedModels(data.data || [], 'language');
        var pagination = data.pagination || {};

        var html = '<div class="section-header">';
        html += '<div class="section-title-row"><h2>Language Models</h2>';
        html += '<span class="endpoint-badge">GET ' + esc(endpoint) + '</span></div>';
        html += '<p class="section-sub">' + models.length + ' models \u00B7 Intelligence Index v' + (data.intelligence_index_version || '?') + '</p>';
        html += '</div>';

        html += '<div class="search-bar"><input type="text" id="search-input" placeholder="Search models..."></div>';
        html += getSortControlHTML();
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
        setupSort('language');

        var loadBtn = document.getElementById('load-more-btn');
        if (loadBtn) {
            loadBtn.addEventListener('click', function () {
                loadBtn.textContent = 'Loading...';
                loadBtn.disabled = true;
                var nextPage = state.languagePage + 1;
                var seq = state.requestSeq;
                apiFetch('/language/models/free?page=' + nextPage).then(function (more) {
                    if (seq !== state.requestSeq) return;   // tab/category change ho chuka
                    state.languagePage = nextPage;
                    var base = state.viewData || { data: [] };
                    base.data = (base.data || []).concat(more.data || []);
                    base.pagination = more.pagination || {};
                    state.viewData = base;
                    renderLanguageModels(base, endpoint);
                }).catch(function (err) {
                    if (seq !== state.requestSeq) return;
                    loadBtn.textContent = 'Load More Models';
                    loadBtn.disabled = false;
                    showError(err.message);
                });
            });
        }
    }

    // ===== Arena Rankings (Image, Video, Music, TTS) =====
    function renderArena(data, endpoint) {
        var models = getSortedModels(data.data || [], 'arena');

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
        html += getSortControlHTML();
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
        setupSort('arena');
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
        var themeBtn = document.getElementById('theme-toggle');
        if (themeBtn) themeBtn.addEventListener('click', toggleTheme);
        els.apiKeyInput.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') handleConnect();
        });
    }

    // ===== Init =====
    function init() {
        cacheDom();
        initTheme();
        renderCategoryNav();
        renderSubNav();
        updateActiveCatColor();
        bindEvents();


        // bfcache se page restore ho to bhi nayi API call (purana rendered data nahi)
        window.addEventListener('pageshow', function (e) {
            if (e.persisted && state.apiKey) loadData();
        });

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
