(() => {
    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'gem_shops';
    const EWE_IMG_BASE = 'https://cfx-nui-ewe-inventory/web/images/';

    const ICONS = {
        apple: '<path d="M12 20.94c1.5 0 2.75 1.06 4 1.06 3 0 6-8 6-12.22A4.91 4.91 0 0 0 17 5c-2.22 0-4 1.44-5 2-1-.56-2.78-2-5-2a4.9 4.9 0 0 0-5 4.78C2 14 5 22 8 22c1.25 0 2.5-1.06 4-1.06Z"/><path d="M10 2c1 .5 2 2 2 5"/>',
        droplet: '<path d="M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5s-3.5-4-4-6.5c-.5 2.5-2 4.9-4 6.5C6 11.1 5 13 5 15a7 7 0 0 0 7 7z"/>',
        utensils: '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>',
        'cup-soda': '<path d="m6 8 1.75 12.28a2 2 0 0 0 2 1.72h4.54a2 2 0 0 0 2-1.72L18 8"/><path d="M5 8h14"/><path d="M7 15a6.47 6.47 0 0 1 5 0 6.47 6.47 0 0 0 5 0"/><path d="m12 8 1-6h2"/>',
        coffee: '<path d="M17 8h1a4 4 0 1 1 0 8h-1"/><path d="M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4Z"/><line x1="6" x2="6" y1="2" y2="4"/><line x1="10" x2="10" y1="2" y2="4"/><line x1="14" x2="14" y1="2" y2="4"/>',
        candy: '<path d="m9.5 7.5-2 2a4.95 4.95 0 1 0 7 7l2-2a4.95 4.95 0 1 0-7-7Z"/><path d="M14 6.5v10"/><path d="M10 7.5v10"/>',
        wine: '<path d="M8 22h8"/><path d="M7 10h10"/><path d="M12 15v7"/><path d="M12 15a5 5 0 0 0 5-5c0-2-.5-4-2-8H9c-1.5 4-2 6-2 8a5 5 0 0 0 5 5Z"/>',
        'heart-pulse': '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/><path d="M3.22 12H9.5l.5-1 2 4.5 2-7 1.5 3.5h5.27"/>',
        'plus-square': '<rect width="18" height="18" x="3" y="3" rx="2"/><path d="M8 12h8"/><path d="M12 8v8"/>',
        flame: '<path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.072-2.143-.224-4.054 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.153.433-2.294 1-3a2.5 2.5 0 0 0 2.5 2.5z"/>',
        'file-text': '<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="M10 9H8"/><path d="M16 13H8"/><path d="M16 17H8"/>',
        key: '<circle cx="7.5" cy="15.5" r="5.5"/><path d="m21 2-9.6 9.6"/><path d="m15.5 7.5 3 3L22 7l-3-3"/>',
        link: '<path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>',
        radio: '<path d="M4.9 19.1C1 15.2 1 8.8 4.9 4.9"/><path d="M7.8 16.2c-2.3-2.3-2.3-6.1 0-8.5"/><circle cx="12" cy="12" r="2"/><path d="M16.2 7.8c2.3 2.3 2.3 6.1 0 8.5"/><path d="M19.1 4.9C23 8.8 23 15.1 19.1 19"/>',
        eye: '<path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>',
        'eye-off': '<path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"/><path d="M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61"/><line x1="2" x2="22" y1="2" y2="22"/>',
        wrench: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
        sparkles: '<path d="m12 3-1.912 5.813a2 2 0 0 1-1.275 1.275L3 12l5.813 1.912a2 2 0 0 1 1.275 1.275L12 21l1.912-5.813a2 2 0 0 1 1.275-1.275L21 12l-5.813-1.912a2 2 0 0 1-1.275-1.275L12 3Z"/>',
        waves: '<path d="M2 6c.6.5 1.2 1 2.5 1C7 7 7 5 9.5 5c2.6 0 2.4 2 5 2 2.5 0 2.5-2 5-2 1.3 0 1.9.5 2.5 1"/><path d="M2 12c.6.5 1.2 1 2.5 1 2.5 0 2.5-2 5-2 2.6 0 2.4 2 5 2 2.5 0 2.5-2 5-2 1.3 0 1.9.5 2.5 1"/><path d="M2 18c.6.5 1.2 1 2.5 1 2.5 0 2.5-2 5-2 2.6 0 2.4 2 5 2 2.5 0 2.5-2 5-2 1.3 0 1.9.5 2.5 1"/>',
        fuel: '<line x1="3" x2="15" y1="22" y2="22"/><line x1="4" x2="14" y1="9" y2="9"/><path d="M14 22V4a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v18"/><path d="M14 13h2a2 2 0 0 1 2 2v2a2 2 0 0 0 2 2h0a2 2 0 0 0 2-2V9.83a2 2 0 0 0-.59-1.42L18 5"/>',
        wind: '<path d="M17.7 7.7a2.5 2.5 0 1 1 1.8 4.3H2"/><path d="M9.6 4.6A2 2 0 1 1 11 8H2"/><path d="M12.6 19.4A2 2 0 1 0 14 16H2"/>',
        smartphone: '<rect width="14" height="20" x="5" y="2" rx="2" ry="2"/><path d="M12 18h.01"/>',
        cpu: '<rect width="16" height="16" x="4" y="4" rx="2"/><rect width="6" height="6" x="9" y="9" rx="1"/>',
        laptop: '<path d="M20 16V7a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v9m16 0H4m16 0 1.28 2.55a1 1 0 0 1-.9 1.45H3.62a1 1 0 0 1-.9-1.45L4 16"/>',
        crosshair: '<circle cx="12" cy="12" r="10"/><line x1="22" x2="18" y1="12" y2="12"/><line x1="6" x2="2" y1="12" y2="12"/><line x1="12" x2="12" y1="6" y2="2"/><line x1="12" x2="12" y1="22" y2="18"/>',
        'volume-x': '<polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="22" x2="16" y1="9" y2="15"/><line x1="16" x2="22" y1="9" y2="15"/>',
        zap: '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
        shield: '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>',
        sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/>',
        award: '<circle cx="12" cy="8" r="6"/><path d="M15.477 12.89 17 22l-5-3-5 3 1.523-9.11"/>',
        clock: '<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
        briefcase: '<rect width="20" height="14" x="2" y="7" rx="2" ry="2"/><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>',
        package: '<path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>',
    };

    const mainPanel  = document.querySelector('main');
    const shopTitle  = document.getElementById('shop-title');
    const shopSub    = document.getElementById('shop-sub');
    const searchEl   = document.getElementById('search');
    const closeBtn   = document.getElementById('close');
    const catPills   = document.getElementById('cat-pills');
    const stockGrid  = document.getElementById('stock-grid');
    const stockEmpty = document.getElementById('stock-empty');
    const stockCount = document.getElementById('stock-count');
    const cartList   = document.getElementById('cart-list');
    const cartEmpty  = document.getElementById('cart-empty');
    const cartCount  = document.getElementById('cart-count');
    const spaceBox   = document.getElementById('space-box');
    const spaceLabel = document.getElementById('space-label');
    const spaceVal   = document.getElementById('space-val');
    const spaceBase  = document.getElementById('space-base');
    const spaceCart  = document.getElementById('space-cart');
    const cashVal    = document.getElementById('cash-val');
    const totalVal   = document.getElementById('total-val');
    const totalRow   = totalVal.closest('.total-row');
    const statusMsg  = document.getElementById('status-msg');
    const btnClear   = document.getElementById('btn-clear');
    const btnPay     = document.getElementById('btn-pay');
    const tipEl      = document.getElementById('tip');

    let state = {
        open: false,
        shopId: null,
        label: 'Shop',
        cash: 0,
        items: [],
        invSpace: null,
        category: 'All',
        query: '',
        cart: new Map(), // name -> qty
        busy: false,
    };

    // =========================================================================
    // LIVE 2D INVENTORY BIN-PACKER (MIRRORS ewe-inventory & gem_shops SERVER)
    // =========================================================================
    function cloneGrid(g) {
        if (!g) return null;
        return {
            w: Number(g.w) || 4,
            h: Number(g.h) || 2,
            label: g.label || '',
            items: (g.items || []).map((it) => ({
                name: it.name,
                x: Number(it.x) || 1,
                y: Number(it.y) || 1,
                w: Number(it.w) || 1,
                h: Number(it.h) || 1,
                qty: Number(it.qty) || 1,
                canMerge: Boolean(it.canMerge),
            })),
        };
    }

    function gridUsedCells(g) {
        if (!g) return 0;
        let used = 0;
        for (const it of g.items) used += (it.w * it.h);
        return used;
    }

    function gridOverlaps(g, x, y, w, h) {
        if (x < 1 || y < 1 || (x + w - 1) > g.w || (y + h - 1) > g.h) return true;
        for (const o of g.items) {
            if (x < (o.x + o.w) && (x + w) > o.x && y < (o.y + o.h) && (y + h) > o.y) {
                return true;
            }
        }
        return false;
    }

    function placeInGrid(g, item, qty) {
        let rem = qty;
        const maxStack = Math.max(1, Number(item.maxStack) || 1);
        const w = Math.max(1, Number(item.w) || 1);
        const h = Math.max(1, Number(item.h) || 1);
        const rotatable = item.rotatable !== false;

        if (maxStack > 1) {
            for (const o of g.items) {
                if (o.name === item.name && o.canMerge && o.qty < maxStack) {
                    const add = Math.min(rem, maxStack - o.qty);
                    o.qty += add;
                    rem -= add;
                    if (rem <= 0) return 0;
                }
            }
        }

        const orientations = [[w, h]];
        if (rotatable && w !== h) orientations.push([h, w]);

        while (rem > 0) {
            const chunk = Math.min(rem, maxStack);
            let placed = false;
            for (const [rw, rh] of orientations) {
                for (let y = 1; y <= g.h && !placed; y++) {
                    for (let x = 1; x <= g.w && !placed; x++) {
                        if (!gridOverlaps(g, x, y, rw, rh)) {
                            g.items.push({
                                name: item.name,
                                x,
                                y,
                                w: rw,
                                h: rh,
                                qty: chunk,
                                canMerge: maxStack > 1,
                            });
                            placed = true;
                        }
                    }
                }
                if (placed) break;
            }
            if (!placed) return rem;
            rem -= chunk;
        }
        return 0;
    }

    function placeAcrossContainers(pockets, bag, item, qty) {
        let rem = placeInGrid(pockets, item, qty);
        if (rem > 0 && bag && !item.isBag) {
            rem = placeInGrid(bag, item, rem);
        }
        return rem;
    }

    function simulateCart(cartMap) {
        if (!state.invSpace || !state.invSpace.pockets) return null;
        const byName = new Map(state.items.map((it) => [it.name, it]));
        const pockets = cloneGrid(state.invSpace.pockets);
        const bag = state.invSpace.bag ? cloneGrid(state.invSpace.bag) : null;

        const baseUsed = gridUsedCells(pockets) + gridUsedCells(bag);
        const totalCells = (pockets.w * pockets.h) + (bag ? (bag.w * bag.h) : 0);

        let ok = true;
        cartMap.forEach((qty, name) => {
            if (!ok || qty <= 0) return;
            const it = byName.get(name);
            if (!it) return;
            const rem = placeAcrossContainers(pockets, bag, it, qty);
            if (rem > 0) ok = false;
        });

        const totalUsed = gridUsedCells(pockets) + gridUsedCells(bag);
        return {
            ok,
            pockets,
            bag,
            baseUsed,
            totalUsed,
            totalCells,
            freeCells: Math.max(0, totalCells - totalUsed),
            bagLabel: state.invSpace.bag ? state.invSpace.bag.label : null,
        };
    }

    function canFitOnSim(sim, item, qty) {
        if (!sim) return true;
        const p = cloneGrid(sim.pockets);
        const b = sim.bag ? cloneGrid(sim.bag) : null;
        return placeAcrossContainers(p, b, item, qty) === 0;
    }

    function maxAddableUnits(item, wantDelta) {
        if (!state.invSpace || wantDelta <= 0) return wantDelta;
        const sim = simulateCart(state.cart);
        if (!sim) return wantDelta;
        const p = cloneGrid(sim.pockets);
        const b = sim.bag ? cloneGrid(sim.bag) : null;
        const rem = placeAcrossContainers(p, b, item, wantDelta);
        return Math.max(0, wantDelta - rem);
    }

    function flashSpaceBox() {
        if (!spaceBox) return;
        spaceBox.classList.remove('flash');
        void spaceBox.offsetWidth;
        spaceBox.classList.add('flash');
        setTimeout(() => spaceBox.classList.remove('flash'), 550);
    }

    function fmtMoney(n) {
        return '$' + Math.max(0, Math.floor(Number(n) || 0)).toLocaleString('en-US');
    }

    function iconSvg(name, cls) {
        const path = ICONS[name] || ICONS.package;
        return `<svg class="${cls || ''}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">${path}</svg>`;
    }

    function postNui(endpoint, data) {
        return fetch(`https://${RES}/${endpoint}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data || {}),
        }).then((r) => r.json()).catch(() => ({}));
    }

    function showStatus(text, ok) {
        if (!text) {
            statusMsg.hidden = true;
            return;
        }
        statusMsg.hidden = false;
        statusMsg.textContent = text;
        statusMsg.className = 'status-msg ' + (ok ? 'ok' : 'err');
    }

    function renderCategories() {
        const cats = ['All'];
        state.items.forEach((it) => {
            if (it.cat && !cats.includes(it.cat)) cats.push(it.cat);
        });
        catPills.innerHTML = '';
        if (cats.length <= 2) {
            catPills.hidden = true;
            return;
        }
        catPills.hidden = false;
        cats.forEach((c) => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'cat-pill' + (state.category === c ? ' active' : '');
            btn.textContent = c;
            btn.addEventListener('click', () => {
                state.category = c;
                renderCategories();
                renderStock();
            });
            catPills.appendChild(btn);
        });
    }

    function addCart(name, delta) {
        const it = state.items.find((x) => x.name === name);
        const cur = state.cart.get(name) || 0;
        if (delta > 0 && it) {
            const roomToCap = Math.max(0, 99 - cur);
            const want = Math.min(delta, roomToCap);
            if (want <= 0) return;

            const fit = maxAddableUnits(it, want);
            if (fit <= 0) {
                const bagHint = (it.isBag && state.invSpace && state.invSpace.bag)
                    ? ' (bags only fit in pockets)'
                    : '';
                showStatus(`Inventory full — no room for ${it.label} (${it.w || 1}×${it.h || 1})${bagHint}.`, false);
                flashSpaceBox();
                return;
            }
            state.cart.set(name, cur + fit);
            if (fit < want) {
                showStatus(`Added ${fit}× ${it.label} — inventory space limit reached.`, false);
                flashSpaceBox();
            } else {
                showStatus('');
            }
            renderStock();
            renderCart();
            return;
        }

        const next = Math.max(0, Math.min(99, cur + delta));
        if (next <= 0) state.cart.delete(name);
        else state.cart.set(name, next);
        showStatus('');
        renderStock();
        renderCart();
    }

    function clearCartItem(name) {
        if (!state.cart.has(name)) return;
        state.cart.delete(name);
        showStatus('');
        renderStock();
        renderCart();
    }

    function renderItemVisual(it, iconClass) {
        const src = it.imgUrl || (it.img ? (EWE_IMG_BASE + it.img) : null);
        if (src) {
            const img = document.createElement('img');
            img.src = src;
            img.alt = '';
            img.onerror = () => {
                const holder = img.parentElement;
                if (holder) {
                    img.remove();
                    holder.insertAdjacentHTML('afterbegin', iconSvg(it.icon, iconClass));
                }
            };
            return img;
        }
        const tpl = document.createElement('template');
        tpl.innerHTML = iconSvg(it.icon, iconClass);
        return tpl.content.firstChild;
    }

    function showTip(it, ev, canFit) {
        const spaceText = canFit === false
            ? '<span style="color:#ff747d">No space left</span>'
            : (it.isBag ? 'Pockets only' : 'Fits');
        tipEl.innerHTML = `
            <div class="itemTitle">
                <strong>${it.label}</strong>
                <small>${it.w || 1}×${it.h || 1}</small>
            </div>
            <p>${it.desc || ''}</p>
            <dl class="itemMeta">
                <dt>Category</dt><dd>${it.cat || 'General'}</dd>
                <dt>Unit Price</dt><dd>${fmtMoney(it.price)}</dd>
                <dt>Inventory</dt><dd>${spaceText}</dd>
            </dl>
        `;
        tipEl.hidden = false;
        positionTip(ev);
    }

    function positionTip(ev) {
        if (tipEl.hidden) return;
        const pad = 14;
        const rect = tipEl.getBoundingClientRect();
        let x = ev.clientX + 16;
        let y = ev.clientY + 14;
        if (x + rect.width + pad > window.innerWidth) x = ev.clientX - rect.width - 16;
        if (y + rect.height + pad > window.innerHeight) y = window.innerHeight - rect.height - pad;
        tipEl.style.left = Math.max(pad, x) + 'px';
        tipEl.style.top  = Math.max(pad, y) + 'px';
    }

    function hideTip() {
        tipEl.hidden = true;
    }

    function renderStock() {
        const q = state.query.trim().toLowerCase();
        const filtered = state.items.filter((it) => {
            if (state.category !== 'All' && it.cat !== state.category) return false;
            if (q && !it.label.toLowerCase().includes(q) && !it.name.toLowerCase().includes(q) && !(it.cat || '').toLowerCase().includes(q)) {
                return false;
            }
            return true;
        });

        stockCount.textContent = `${filtered.length} item${filtered.length === 1 ? '' : 's'}`;
        stockGrid.innerHTML = '';
        stockGrid.hidden = filtered.length === 0;
        stockEmpty.hidden = filtered.length > 0;
        if (filtered.length === 0) return;

        const COLS = 5;
        const MIN_CELLS = 15;
        const totalCells = Math.max(MIN_CELLS, Math.ceil(filtered.length / COLS) * COLS);
        const sim = simulateCart(state.cart);

        filtered.forEach((it) => {
            const cell = document.createElement('div');
            cell.className = 'cell';

            const qty = state.cart.get(it.name) || 0;
            const fitsMore = canFitOnSim(sim, it, 1);
            const tile = document.createElement('div');
            tile.className = 'tile'
                + (qty > 0 ? ' in-cart' : '')
                + (!fitsMore ? ' no-space' : '');
            tile.style.setProperty('--tone', it.tone || '#795cf5');

            tile.appendChild(renderItemVisual(it, 'tile-icon'));

            if (qty > 0) {
                const qEl = document.createElement('em');
                qEl.className = 'qty-pill';
                qEl.textContent = '×' + qty;
                tile.appendChild(qEl);
            } else if (!fitsMore) {
                const fEl = document.createElement('em');
                fEl.className = 'full-pill';
                fEl.textContent = 'FULL';
                tile.appendChild(fEl);
            }

            const pEl = document.createElement('em');
            pEl.className = 'price';
            pEl.textContent = fmtMoney(it.price);
            tile.appendChild(pEl);

            const bEl = document.createElement('b');
            bEl.textContent = it.label;
            tile.appendChild(bEl);

            tile.appendChild(document.createElement('u'));

            tile.addEventListener('click', (ev) => {
                if (state.busy) return;
                addCart(it.name, ev.shiftKey ? 5 : 1);
            });
            tile.addEventListener('contextmenu', (ev) => {
                ev.preventDefault();
                if (state.busy) return;
                addCart(it.name, -1);
            });
            tile.addEventListener('mouseenter', (ev) => showTip(it, ev, fitsMore));
            tile.addEventListener('mousemove', positionTip);
            tile.addEventListener('mouseleave', hideTip);

            cell.appendChild(tile);
            stockGrid.appendChild(cell);
        });

        for (let i = filtered.length; i < totalCells; i++) {
            const emptyCell = document.createElement('div');
            emptyCell.className = 'cell empty';
            emptyCell.setAttribute('aria-hidden', 'true');
            stockGrid.appendChild(emptyCell);
        }
    }

    function renderCart() {
        const byName = new Map(state.items.map((it) => [it.name, it]));
        const sim = simulateCart(state.cart);
        let total = 0;
        let totalQty = 0;

        cartList.innerHTML = '';
        state.cart.forEach((qty, name) => {
            const it = byName.get(name);
            if (!it || qty <= 0) return;
            const line = it.price * qty;
            total += line;
            totalQty += qty;

            const row = document.createElement('div');
            row.className = 'cart-row';

            const thumb = document.createElement('div');
            thumb.className = 'cart-thumb';
            thumb.style.setProperty('--tone', it.tone || '#795cf5');
            thumb.appendChild(renderItemVisual(it, ''));
            row.appendChild(thumb);

            const info = document.createElement('div');
            info.className = 'cart-info';
            info.innerHTML = `<span class="cart-name">${it.label}</span><span class="cart-sub">${fmtMoney(it.price)} each • ${fmtMoney(line)}</span>`;
            row.appendChild(info);

            const ctrl = document.createElement('div');
            ctrl.className = 'cart-ctrl';
            const minus = document.createElement('button');
            minus.type = 'button';
            minus.title = 'Remove 1';
            minus.textContent = '−';
            minus.addEventListener('click', () => addCart(name, -1));

            const num = document.createElement('span');
            num.textContent = String(qty);

            const plus = document.createElement('button');
            plus.type = 'button';
            const canAddMore = qty < 99 && canFitOnSim(sim, it, 1);
            plus.disabled = !canAddMore || state.busy;
            plus.title = canAddMore ? 'Add 1' : 'No space left';
            plus.textContent = '+';
            plus.addEventListener('click', () => addCart(name, 1));

            const remove = document.createElement('button');
            remove.type = 'button';
            remove.className = 'cart-remove';
            remove.title = 'Clear line';
            remove.setAttribute('aria-label', `Remove ${it.label}`);
            remove.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M18 6 6 18"/><path d="m6 6 12 12"/></svg>';
            remove.addEventListener('click', () => clearCartItem(name));

            ctrl.append(minus, num, plus, remove);
            row.appendChild(ctrl);
            cartList.appendChild(row);
        });

        cartEmpty.hidden = totalQty > 0;
        cartCount.textContent = `${totalQty} selected`;
        cashVal.textContent = fmtMoney(state.cash);

        if (sim && sim.totalCells > 0) {
            spaceBox.hidden = false;
            const addedCells = Math.max(0, sim.totalUsed - sim.baseUsed);
            const basePct = Math.min(100, (sim.baseUsed / sim.totalCells) * 100);
            const cartPct = Math.min(100 - basePct, (addedCells / sim.totalCells) * 100);
            const ratio = sim.totalUsed / sim.totalCells;

            spaceLabel.textContent = sim.bagLabel ? `Pockets + ${sim.bagLabel}` : 'Pockets space';
            spaceVal.textContent = `${sim.totalUsed} / ${sim.totalCells} cells`;
            spaceBase.style.width = `${basePct.toFixed(1)}%`;
            spaceCart.style.width = `${cartPct.toFixed(1)}%`;
            spaceBox.classList.toggle('is-full', sim.freeCells <= 0);
            spaceBox.classList.toggle('near-full', sim.freeCells > 0 && ratio >= 0.85);
            shopSub.textContent = `Cash: ${fmtMoney(state.cash)} • ${sim.freeCells} / ${sim.totalCells} cells free`;
        } else {
            spaceBox.hidden = true;
            shopSub.textContent = `Cash on hand: ${fmtMoney(state.cash)}`;
        }

        totalVal.textContent = fmtMoney(total);

        const overBudget = total > state.cash;
        totalRow.classList.toggle('over', overBudget);
        btnClear.disabled = totalQty === 0 || state.busy;
        btnPay.disabled   = totalQty === 0 || overBudget || state.busy;
        btnPay.textContent = overBudget
            ? `Need ${fmtMoney(total - state.cash)} more`
            : (total > 0 ? `Pay ${fmtMoney(total)}` : 'Pay with Cash');
    }

    function closeShop() {
        if (!state.open) return;
        state.open = false;
        hideTip();
        mainPanel.hidden = true;
        document.body.hidden = true;
        postNui('close', {});
    }

    // =========================================================================
    // CURATED GTA 6-STYLE CLOTHING STORE, OWNED WARDROBE & SAVED OUTFITS UI
    // =========================================================================
    const clShell    = document.getElementById('clothing-shell');
    const clStage    = document.getElementById('clothing-stage');
    const clTitle    = document.getElementById('cl-title');
    const clSub      = document.getElementById('cl-sub');
    const clClose    = document.getElementById('cl-close');
    const clTabs     = document.getElementById('cl-tabs');
    const clSubcats  = document.getElementById('cl-subcats');
    const clBody     = document.getElementById('cl-body');
    const clCash     = document.getElementById('cl-cash');
    const clChanged  = document.getElementById('cl-changed');
    const clTotal    = document.getElementById('cl-total');
    const clTotalRow = document.getElementById('cl-total-row');
    const clStatus   = document.getElementById('cl-status');
    const clReset    = document.getElementById('cl-reset');
    const clBuy      = document.getElementById('cl-buy');

    function emptySelection() {
        return { top: null, shirt: null, pants: null, shoes: null, hat: null, glasses: null, watch: null, accessory: null, gloves: null };
    }

    let clState = {
        open: false,
        storeId: null,
        brand: 'binco',
        brandMeta: null,
        cash: 0,
        catalogue: { tops: [], shirts: [], pants: [], shoes: [], hats: [], glasses: [], watches: [], accessories: [], outfits: [], gloves: [] },
        owned: {},            // { [itemId]: { [texStr]: true } }
        carriedWearables: {}, // { [itemId]: { [texStr]: 'equipped' | 'carried' } }
        outfits: [],          // saved outfits from SQL
        tab: 'shop',          // 'shop' | 'wardrobe' | 'outfits'
        subcat: 'outfits',
        cam: 'full',
        sel: emptySelection(),
        busy: false,
    };

    const INV_WEARABLE_SLOTS = new Set(['hats', 'glasses', 'watches', 'accessories']);

    function isInvWearableSlot(slotKey) {
        return INV_WEARABLE_SLOTS.has(slotKey);
    }

    function wearableInvStatus(itemId, tex) {
        const m = clState.carriedWearables && clState.carriedWearables[itemId];
        return (m && m[String(Math.max(0, Number(tex) || 0))]) || null;
    }

    function hasAnyCarriedWearable(itemId) {
        const m = clState.carriedWearables && clState.carriedWearables[itemId];
        return Boolean(m && Object.keys(m).length > 0);
    }

    function showClStatus(text, ok) {
        if (!text) {
            clStatus.hidden = true;
            return;
        }
        clStatus.hidden = false;
        clStatus.textContent = text;
        clStatus.className = 'status-msg ' + (ok ? 'ok' : 'err');
    }

    function isOwnedTex(itemId, tex) {
        const m = clState.owned && clState.owned[itemId];
        return Boolean(m && m[String(Math.max(0, Number(tex) || 0))]);
    }

    function hasAnyOwnedTex(itemId) {
        const m = clState.owned && clState.owned[itemId];
        return Boolean(m && Object.keys(m).length > 0);
    }

    function firstOwnedTex(itemId) {
        const m = clState.owned && clState.owned[itemId];
        if (!m) return 0;
        const keys = Object.keys(m).map(Number).filter((n) => !Number.isNaN(n)).sort((a, b) => a - b);
        return keys.length > 0 ? keys[0] : 0;
    }

    function findCatItem(slot, id) {
        const arr = (clState.catalogue && clState.catalogue[slot]) || [];
        return arr.find((x) => x.id === id) || null;
    }

    function itemInBrand(item) {
        return Array.isArray(item.brands) && item.brands.includes(clState.brand);
    }

    function selectedTopItem() {
        return clState.sel.top ? findCatItem('tops', clState.sel.top.id) : null;
    }

    function setClothingCam(preset) {
        if (clState.cam === preset) return;
        clState.cam = preset;
        postNui('clothingCam', { preset });
    }

    function autoCamForCurrentView() {
        if (clState.tab === 'outfits') {
            setClothingCam('full');
            return;
        }
        const map = {
            outfits:     'full',
            hats:        'head',
            glasses:     'head',
            tops:        'upper',
            shirts:      'upper',
            watches:     'upper',
            accessories: 'upper',
            gloves:      'upper',
            pants:       'lower',
            shoes:       'shoes',
        };
        setClothingCam(map[clState.subcat] || 'full');
    }

    function pushCuratedPreview() {
        postNui('clothingPreviewSelection', clState.sel);
    }

    function computeClothingTotals() {
        let newCount = 0;
        let ownedCount = 0;
        let total = 0;

        const checkSlot = (slotKey, selObj) => {
            if (!selObj || !selObj.id) return;
            const item = findCatItem(slotKey, selObj.id);
            if (!item) return;
            const isFree = (Number(item.price) || 0) <= 0;
            const owned = isInvWearableSlot(slotKey)
                ? (isFree || Boolean(wearableInvStatus(item.id, selObj.tex)))
                : (isFree || isOwnedTex(item.id, selObj.tex));
            if (owned) {
                ownedCount += 1;
            } else {
                newCount += 1;
                total += Number(item.price) || 0;
            }
        };

        checkSlot('tops', clState.sel.top);
        const topItem = selectedTopItem();
        if (topItem && topItem.open) {
            checkSlot('shirts', clState.sel.shirt);
        }
        checkSlot('pants', clState.sel.pants);
        checkSlot('shoes', clState.sel.shoes);
        checkSlot('hats', clState.sel.hat);
        checkSlot('glasses', clState.sel.glasses);
        checkSlot('watches', clState.sel.watch);
        checkSlot('accessories', clState.sel.accessory);

        if (clState.sel.gloves) {
            const gDef = (clState.catalogue.gloves || []).find((g) => g.id === clState.sel.gloves);
            if (gDef) {
                if (gDef.id === 'none' || isOwnedTex('glove_' + gDef.id, 0)) {
                    ownedCount += 1;
                } else {
                    newCount += 1;
                    total += Number(gDef.price) || 0;
                }
            }
        }

        return { newCount, ownedCount, total, any: (newCount + ownedCount) > 0 };
    }

    function renderClothingSummary() {
        const { newCount, ownedCount, total, any } = computeClothingTotals();
        clCash.textContent = fmtMoney(clState.cash);

        if (!any) {
            clChanged.textContent = 'No changes selected';
        } else if (newCount > 0 && ownedCount > 0) {
            clChanged.textContent = `${newCount} new • ${ownedCount} owned`;
        } else if (newCount > 0) {
            clChanged.textContent = `${newCount} new item${newCount === 1 ? '' : 's'}`;
        } else {
            clChanged.textContent = `${ownedCount} owned item${ownedCount === 1 ? '' : 's'} (Free)`;
        }

        clTotal.textContent = total > 0 ? fmtMoney(total) : 'Free';
        const over = total > clState.cash;
        clTotalRow.classList.toggle('over', over);
        clReset.disabled = !any || clState.busy;
        clBuy.disabled   = !any || over || clState.busy;

        if (over) {
            clBuy.textContent = `Need ${fmtMoney(total - clState.cash)} more`;
        } else if (!any) {
            clBuy.textContent = 'Select Clothing';
        } else if (total > 0) {
            clBuy.textContent = `Buy & Wear (${fmtMoney(total)})`;
        } else {
            clBuy.textContent = 'Wear Outfit (Free)';
        }
    }

    function renderClothingTabs() {
        clTabs.querySelectorAll('button').forEach((b) => {
            b.classList.toggle('active', b.dataset.tab === clState.tab);
        });

        if (clState.tab === 'outfits') {
            clSubcats.hidden = true;
            return;
        }

        clSubcats.hidden = false;
        clSubcats.innerHTML = '';

        const topItem = selectedTopItem();
        const pills = clState.tab === 'shop'
            ? [
                { id: 'outfits',     label: 'Outfits'     },
                { id: 'tops',        label: 'Tops'        },
                ...(topItem && topItem.open ? [{ id: 'shirts', label: 'Layer' }] : []),
                { id: 'pants',       label: 'Pants'       },
                { id: 'shoes',       label: 'Shoes'       },
                { id: 'hats',        label: 'Hats'        },
                { id: 'glasses',     label: 'Glasses'     },
                { id: 'watches',     label: 'Watches'     },
                { id: 'accessories', label: 'Accessories' },
                { id: 'gloves',      label: 'Gloves'      },
            ]
            : [
                { id: 'tops',        label: 'Tops'        },
                ...(topItem && topItem.open ? [{ id: 'shirts', label: 'Layer' }] : []),
                { id: 'pants',       label: 'Pants'       },
                { id: 'shoes',       label: 'Shoes'       },
                { id: 'hats',        label: 'Hats'        },
                { id: 'glasses',     label: 'Glasses'     },
                { id: 'watches',     label: 'Watches'     },
                { id: 'accessories', label: 'Accessories' },
                { id: 'gloves',      label: 'Gloves'      },
            ];

        if (!pills.some((p) => p.id === clState.subcat)) {
            clState.subcat = pills[0].id;
        }

        pills.forEach((p) => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'cat-pill' + (clState.subcat === p.id ? ' active' : '');
            btn.textContent = p.label;
            btn.addEventListener('click', () => {
                clState.subcat = p.id;
                autoCamForCurrentView();
                renderClothingTabs();
                renderClothingBody();
            });
            clSubcats.appendChild(btn);
        });
    }

    function renderGarmentList(slotKey, selField, items, ownedOnly) {
        const invSlot = isInvWearableSlot(slotKey);
        const list = ownedOnly
            ? items.filter((it) => (invSlot ? hasAnyCarriedWearable(it.id) : hasAnyOwnedTex(it.id)) || (Number(it.price) || 0) <= 0)
            : items.filter((it) => itemInBrand(it));

        if (list.length === 0) {
            clBody.innerHTML = `<div class="empty-note">${ownedOnly
                ? (invSlot ? 'No items for this slot in your inventory right now. Buy one from the Store tab to equip or remove it via your inventory!' : 'No owned items in this category yet. Buy garments from any store to unlock them permanently!')
                : 'No items in this category at this store.'}</div>`;
            return;
        }

        list.forEach((item) => {
            const validTex = (Array.isArray(item.validTex) && item.validTex.length > 0) ? item.validTex : [0];
            const curSel = clState.sel[selField];
            const isSelected = curSel && curSel.id === item.id;

            const ownedTexList = ownedOnly
                ? validTex.filter((t) => (invSlot ? Boolean(wearableInvStatus(item.id, t)) : isOwnedTex(item.id, t)))
                : null;
            const texChoices = (ownedTexList && ownedTexList.length > 0) ? ownedTexList : validTex;

            const defaultTex = texChoices[0] ?? 0;
            const activeTex = isSelected ? curSel.tex : defaultTex;
            const isFreeRemove = (Number(item.price) || 0) <= 0;
            const invStatus = invSlot ? wearableInvStatus(item.id, activeTex) : null;
            const owned = isFreeRemove || (invSlot ? Boolean(invStatus) : isOwnedTex(item.id, activeTex));

            const card = document.createElement('div');
            card.className = 'cl-item' + (isSelected ? ' selected' : '');

            const subMeta = invSlot
                ? (isFreeRemove ? `${item.cat} • Unequips inventory slot` : `${item.cat} • Inventory Item (equip/remove anytime)`)
                : (item.open ? `${item.cat} • Open (supports layer)` : item.cat);

            const tagClass = owned ? 'cl-tag owned' : (isSelected ? 'cl-tag price-buy' : 'cl-tag');
            const tagText  = isFreeRemove
                ? (invSlot ? 'UNEQUIP' : 'FREE')
                : (invSlot
                    ? (invStatus === 'equipped' ? 'EQUIPPED' : (invStatus === 'carried' ? 'IN BAG' : fmtMoney(item.price)))
                    : (owned ? 'OWNED' : fmtMoney(item.price)));

            const head = document.createElement('div');
            head.className = 'cl-item-head';
            head.innerHTML = `
                <div class="cl-item-title">
                    <strong>${item.label}</strong>
                    <small>${subMeta}</small>
                </div>
                <span class="${tagClass}">${tagText}</span>
            `;
            card.appendChild(head);

            card.addEventListener('click', (ev) => {
                if (ev.target.closest('.cl-colour-bar')) return;
                if (isSelected) return;
                clState.sel[selField] = { id: item.id, tex: defaultTex };
                if (selField === 'top' && !item.open) {
                    clState.sel.shirt = null;
                }
                showClStatus('');
                pushCuratedPreview();
                renderClothingTabs();
                renderClothingBody();
                renderClothingSummary();
            });

            if (isSelected && texChoices.length > 1) {
                const bar = document.createElement('div');
                bar.className = 'cl-colour-bar';

                const lbl = document.createElement('span');
                lbl.className = 'lbl';
                lbl.textContent = ownedOnly ? 'Owned Colour' : 'Colour / Variant';

                const prev = document.createElement('button');
                prev.type = 'button';
                prev.className = 'cl-step';
                prev.textContent = '‹';

                const curIdx = Math.max(0, texChoices.indexOf(activeTex));
                const val = document.createElement('span');
                val.className = 'cl-val';
                val.textContent = `${curIdx + 1} / ${texChoices.length}`;

                const next = document.createElement('button');
                next.type = 'button';
                next.className = 'cl-step';
                next.textContent = '›';

                const stepTex = (dir) => {
                    const idx = Math.max(0, texChoices.indexOf(activeTex));
                    const nextTex = texChoices[(idx + dir + texChoices.length) % texChoices.length];
                    clState.sel[selField] = { id: item.id, tex: nextTex };
                    showClStatus('');
                    pushCuratedPreview();
                    renderClothingBody();
                    renderClothingSummary();
                };

                prev.addEventListener('click', (e) => { e.stopPropagation(); stepTex(-1); });
                next.addEventListener('click', (e) => { e.stopPropagation(); stepTex(1); });

                bar.append(lbl, prev, val, next);
                card.appendChild(bar);
            }

            clBody.appendChild(card);
        });
    }

    function renderGlovesList(ownedOnly) {
        const list = (clState.catalogue.gloves || []).filter((g) => {
            if (!ownedOnly) return true;
            return g.id === 'none' || isOwnedTex('glove_' + g.id, 0);
        });
        list.forEach((g) => {
            const isSelected = clState.sel.gloves === g.id;
            const owned = g.id === 'none' || isOwnedTex('glove_' + g.id, 0);
            const card = document.createElement('div');
            card.className = 'cl-item' + (isSelected ? ' selected' : '');
            card.innerHTML = `
                <div class="cl-item-head">
                    <div class="cl-item-title">
                        <strong>${g.label}</strong>
                        <small>Auto-matched to current sleeves</small>
                    </div>
                    <span class="cl-tag ${owned ? 'owned' : (isSelected ? 'price-buy' : '')}">${owned ? (g.id === 'none' ? 'FREE' : 'OWNED') : fmtMoney(g.price)}</span>
                </div>
            `;
            card.addEventListener('click', () => {
                clState.sel.gloves = g.id;
                showClStatus('');
                pushCuratedPreview();
                renderClothingBody();
                renderClothingSummary();
            });
            clBody.appendChild(card);
        });
    }

    function renderPresetOutfits() {
        const list = (clState.catalogue.outfits || []).filter((o) => o.brand === clState.brand);
        if (list.length === 0) {
            clBody.innerHTML = '<div class="empty-note">No preset outfits at this store.</div>';
            return;
        }
        list.forEach((fit) => {
            const top = findCatItem('tops', fit.top);
            const shirt = fit.shirt ? findCatItem('shirts', fit.shirt) : null;
            const pants = findCatItem('pants', fit.pants);
            const shoes = findCatItem('shoes', fit.shoes);

            let price = 0;
            if (top && !isOwnedTex(top.id, fit.topTex || 0)) price += Number(top.price) || 0;
            if (shirt && !isOwnedTex(shirt.id, fit.shirtTex || 0)) price += Number(shirt.price) || 0;
            if (pants && !isOwnedTex(pants.id, fit.pantsTex || 0)) price += Number(pants.price) || 0;
            if (shoes && !isOwnedTex(shoes.id, fit.shoesTex || 0)) price += Number(shoes.price) || 0;

            const isSelected = clState.sel.top?.id === fit.top && clState.sel.pants?.id === fit.pants && clState.sel.shoes?.id === fit.shoes;
            const card = document.createElement('div');
            card.className = 'cl-item' + (isSelected ? ' selected' : '');
            const pieces = [top?.label, pants?.label, shoes?.label].filter(Boolean).join(' • ');
            card.innerHTML = `
                <div class="cl-item-head">
                    <div class="cl-item-title">
                        <strong>${fit.label}</strong>
                        <small>${pieces}</small>
                    </div>
                    <span class="cl-tag ${price === 0 ? 'owned' : (isSelected ? 'price-buy' : '')}">${price === 0 ? 'OWNED' : fmtMoney(price)}</span>
                </div>
            `;
            card.addEventListener('click', () => {
                clState.sel.top   = top   ? { id: top.id,   tex: fit.topTex   || 0 } : null;
                clState.sel.shirt = shirt ? { id: shirt.id, tex: fit.shirtTex || 0 } : null;
                clState.sel.pants = pants ? { id: pants.id, tex: fit.pantsTex || 0 } : null;
                clState.sel.shoes = shoes ? { id: shoes.id, tex: fit.shoesTex || 0 } : null;
                showClStatus('');
                setClothingCam('full');
                pushCuratedPreview();
                renderClothingTabs();
                renderClothingBody();
                renderClothingSummary();
            });
            clBody.appendChild(card);
        });
    }

    function renderSavedOutfitsTab() {
        const saveBox = document.createElement('div');
        saveBox.className = 'cl-save-box';
        const inp = document.createElement('input');
        inp.type = 'text';
        inp.maxLength = 32;
        inp.placeholder = 'Name your current worn outfit...';

        const submitSave = (pack) => {
            if (clState.busy) return;
            const name = (inp.value || '').trim();
            if (name.length < 2) {
                showClStatus('Enter a name (2–32 characters) for your current worn outfit.', false);
                return;
            }
            clState.busy = true;
            postNui('outfitSave', { name, pack }).then((res) => {
                clState.busy = false;
                if (res && Array.isArray(res.outfits)) clState.outfits = res.outfits;
                showClStatus((res && res.message) || 'Could not save outfit.', Boolean(res && res.ok));
                renderClothingBody();
            });
        };

        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'btn-ghost';
        btn.style.flex = '0 0 auto';
        btn.textContent = 'Save';
        btn.addEventListener('click', () => submitSave(false));

        const packSaveBtn = document.createElement('button');
        packSaveBtn.type = 'button';
        packSaveBtn.className = 'btn-primary';
        packSaveBtn.style.flex = '0 0 auto';
        packSaveBtn.title = 'Save outfit & pack a 1-slot item into your inventory';
        packSaveBtn.textContent = 'Save + Pack';
        packSaveBtn.addEventListener('click', () => submitSave(true));

        saveBox.append(inp, btn, packSaveBtn);
        clBody.appendChild(saveBox);

        const tipNote = document.createElement('div');
        tipNote.className = 'cl-outfit-tip';
        tipNote.textContent = 'Pack any outfit into a 1-slot inventory item to swap on the go or stash in a vehicle trunk.';
        clBody.appendChild(tipNote);

        if (!clState.outfits || clState.outfits.length === 0) {
            const note = document.createElement('div');
            note.className = 'empty-note';
            note.textContent = 'No saved outfits yet. Buy & wear a look first, then save or pack it here!';
            clBody.appendChild(note);
            return;
        }

        clState.outfits.forEach((o) => {
            const card = document.createElement('div');
            card.className = 'cl-item';
            card.innerHTML = `
                <div class="cl-item-head">
                    <div class="cl-item-title">
                        <strong>${o.name}</strong>
                        <small>Saved Outfit • 1-slot packable item</small>
                    </div>
                    <span class="cl-tag owned">SAVED</span>
                </div>
            `;
            const actions = document.createElement('div');
            actions.className = 'cl-outfit-actions';

            const previewBtn = document.createElement('button');
            previewBtn.type = 'button';
            previewBtn.textContent = 'Preview';
            previewBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                setClothingCam('full');
                postNui('clothingPreviewOutfitPatch', { appearance: o.appearance });
            });

            const wearBtn = document.createElement('button');
            wearBtn.type = 'button';
            wearBtn.textContent = 'Wear';
            wearBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                if (clState.busy) return;
                clState.busy = true;
                postNui('outfitWear', { id: o.id }).then((res) => {
                    clState.busy = false;
                    if (res && res.ok) {
                        clState.sel = emptySelection();
                        renderClothingSummary();
                    }
                    showClStatus((res && res.message) || 'Could not equip outfit.', Boolean(res && res.ok));
                });
            });

            const packBtn = document.createElement('button');
            packBtn.type = 'button';
            packBtn.className = 'btn-pack';
            packBtn.title = 'Add a 1-slot Outfit item to your inventory';
            packBtn.textContent = 'Pack (1×1)';
            packBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                if (clState.busy) return;
                clState.busy = true;
                postNui('outfitPack', { id: o.id }).then((res) => {
                    clState.busy = false;
                    showClStatus((res && res.message) || 'Could not pack outfit.', Boolean(res && res.ok));
                });
            });

            const delBtn = document.createElement('button');
            delBtn.type = 'button';
            delBtn.className = 'btn-del';
            delBtn.textContent = 'Del';
            delBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                if (clState.busy) return;
                clState.busy = true;
                postNui('outfitDelete', { id: o.id }).then((res) => {
                    clState.busy = false;
                    if (res && Array.isArray(res.outfits)) clState.outfits = res.outfits;
                    showClStatus((res && res.message) || 'Deleted.', Boolean(res && res.ok));
                    renderClothingBody();
                });
            });

            actions.append(previewBtn, wearBtn, packBtn, delBtn);
            card.appendChild(actions);
            clBody.appendChild(card);
        });
    }

    function renderClothingBody() {
        clBody.innerHTML = '';
        if (clState.tab === 'outfits') {
            renderSavedOutfitsTab();
            return;
        }
        const ownedOnly = (clState.tab === 'wardrobe');
        if (clState.subcat === 'outfits') {
            renderPresetOutfits();
        } else if (clState.subcat === 'tops') {
            renderGarmentList('tops', 'top', clState.catalogue.tops || [], ownedOnly);
        } else if (clState.subcat === 'shirts') {
            renderGarmentList('shirts', 'shirt', clState.catalogue.shirts || [], ownedOnly);
        } else if (clState.subcat === 'pants') {
            renderGarmentList('pants', 'pants', clState.catalogue.pants || [], ownedOnly);
        } else if (clState.subcat === 'shoes') {
            renderGarmentList('shoes', 'shoes', clState.catalogue.shoes || [], ownedOnly);
        } else if (clState.subcat === 'hats') {
            renderGarmentList('hats', 'hat', clState.catalogue.hats || [], ownedOnly);
        } else if (clState.subcat === 'glasses') {
            renderGarmentList('glasses', 'glasses', clState.catalogue.glasses || [], ownedOnly);
        } else if (clState.subcat === 'watches') {
            renderGarmentList('watches', 'watch', clState.catalogue.watches || [], ownedOnly);
        } else if (clState.subcat === 'accessories') {
            renderGarmentList('accessories', 'accessory', clState.catalogue.accessories || [], ownedOnly);
        } else if (clState.subcat === 'gloves') {
            renderGlovesList(ownedOnly);
        }
    }

    function closeClothing() {
        if (!clState.open) return;
        clState.open = false;
        clShell.hidden = true;
        document.body.classList.remove('clothing-mode');
        document.body.hidden = true;
        postNui('clothingClose', {});
    }

    clTabs.addEventListener('click', (ev) => {
        const btn = ev.target.closest('button[data-tab]');
        if (!btn) return;
        clState.tab = btn.dataset.tab;
        if (clState.tab === 'shop') clState.subcat = 'outfits';
        if (clState.tab === 'wardrobe') clState.subcat = 'tops';
        renderClothingTabs();
        autoCamForCurrentView();
        renderClothingBody();
    });

    let draggingStage = false;
    let lastDragX = 0;
    clStage.addEventListener('mousedown', (ev) => {
        draggingStage = true;
        lastDragX = ev.clientX;
    });
    window.addEventListener('mousemove', (ev) => {
        if (!draggingStage || !clState.open) return;
        const dx = ev.clientX - lastDragX;
        lastDragX = ev.clientX;
        if (Math.abs(dx) > 0.5) {
            postNui('clothingRotate', { delta: dx * 0.55 });
        }
    });
    window.addEventListener('mouseup', () => { draggingStage = false; });

    clClose.addEventListener('click', closeClothing);

    clReset.addEventListener('click', () => {
        if (clState.busy) return;
        clState.sel = emptySelection();
        showClStatus('');
        postNui('clothingReset', {});
        renderClothingTabs();
        renderClothingBody();
        renderClothingSummary();
    });

    clBuy.addEventListener('click', () => {
        if (clState.busy) return;
        const totals = computeClothingTotals();
        if (!totals.any) return;

        clState.busy = true;
        renderClothingSummary();
        postNui('clothingBuyCurated', { selection: clState.sel }).then((res) => {
            clState.busy = false;
            if (res && typeof res.cash === 'number') clState.cash = res.cash;
            if (res && res.owned && typeof res.owned === 'object') clState.owned = res.owned;
            if (res && res.carriedWearables && typeof res.carriedWearables === 'object') clState.carriedWearables = res.carriedWearables;
            if (res && res.ok) {
                clState.sel = emptySelection();
                showClStatus(res.message || 'Outfit saved!', true);
            } else {
                showClStatus((res && res.message) || 'Could not complete purchase.', false);
            }
            renderClothingTabs();
            renderClothingBody();
            renderClothingSummary();
        });
    });

    searchEl.addEventListener('input', () => {
        state.query = searchEl.value || '';
        renderStock();
    });

    closeBtn.addEventListener('click', closeShop);

    btnClear.addEventListener('click', () => {
        state.cart.clear();
        showStatus('');
        renderStock();
        renderCart();
    });

    btnPay.addEventListener('click', () => {
        if (state.busy || state.cart.size === 0) return;
        const basket = [];
        state.cart.forEach((qty, name) => basket.push({ name, qty }));
        state.busy = true;
        renderCart();

        postNui('purchase', { shopId: state.shopId, basket }).then((res) => {
            state.busy = false;
            if (res && typeof res.cash === 'number') {
                state.cash = res.cash;
            }
            if (res && res.invSpace) {
                state.invSpace = res.invSpace;
            }
            if (res && res.ok) {
                state.cart.clear();
                const simAfter = simulateCart(state.cart);
                const anyFit = !simAfter || state.items.some((it) => canFitOnSim(simAfter, it, 1));
                const baseMsg = res.message || 'Purchase complete.';
                showStatus(anyFit ? baseMsg : `${baseMsg} Inventory is now full.`, true);
            } else {
                showStatus((res && res.message) || 'Could not complete purchase.', false);
            }
            renderStock();
            renderCart();
        });
    });

    window.addEventListener('keydown', (ev) => {
        if (ev.key === 'Escape') {
            if (clState.open) {
                ev.preventDefault();
                closeClothing();
            } else if (state.open) {
                ev.preventDefault();
                closeShop();
            }
        }
    });

    window.addEventListener('message', (ev) => {
        const d = ev.data;
        if (!d) return;
        if (d.action === 'open') {
            if (d.accent) {
                document.documentElement.style.setProperty('--accent', d.accent);
            }
            clState.open = false;
            clShell.hidden = true;
            document.body.classList.remove('clothing-mode');
            mainPanel.hidden = false;

            state.open     = true;
            state.shopId   = d.shopId;
            state.label    = d.label || 'Shop';
            state.cash     = Number(d.cash) || 0;
            state.items    = Array.isArray(d.items) ? d.items : [];
            state.invSpace = d.invSpace || null;
            state.category = 'All';
            state.query    = '';
            state.busy     = false;
            state.cart.clear();

            shopTitle.textContent = state.label;
            searchEl.value = '';
            showStatus('');
            renderCategories();
            renderStock();
            renderCart();
            document.body.hidden = false;
        } else if (d.action === 'close') {
            state.open = false;
            hideTip();
            mainPanel.hidden = true;
            if (!clState.open) document.body.hidden = true;
        } else if (d.action === 'openClothing') {
            if (d.accent) {
                document.documentElement.style.setProperty('--accent', d.accent);
            }
            state.open = false;
            hideTip();
            mainPanel.hidden = true;

            clState.open      = true;
            clState.storeId   = d.storeId;
            clState.brand     = d.brand || 'binco';
            clState.brandMeta = d.brandMeta || { name: d.label || 'Clothing Store', tagline: '' };
            clState.cash      = Number(d.cash) || 0;
            clState.catalogue        = d.catalogue || { tops: [], shirts: [], pants: [], shoes: [], hats: [], glasses: [], watches: [], accessories: [], outfits: [], gloves: [] };
            clState.owned            = d.owned || {};
            clState.carriedWearables = d.carriedWearables || {};
            clState.outfits          = Array.isArray(d.outfits) ? d.outfits : [];
            clState.tab       = 'shop';
            clState.subcat    = 'outfits';
            clState.cam       = 'full';
            clState.sel       = emptySelection();
            clState.busy      = false;

            clTitle.textContent = d.label || clState.brandMeta.name || 'Clothing Store';
            clSub.textContent   = clState.brandMeta.tagline || 'Curated Clothing';
            showClStatus('');
            renderClothingTabs();
            autoCamForCurrentView();
            renderClothingBody();
            renderClothingSummary();
            document.body.classList.add('clothing-mode');
            clShell.hidden = false;
            document.body.hidden = false;
        } else if (d.action === 'closeClothing') {
            clState.open = false;
            clShell.hidden = true;
            document.body.classList.remove('clothing-mode');
            if (!state.open) document.body.hidden = true;
        } else if (d.action === 'cash' && typeof d.cash === 'number') {
            state.cash = d.cash;
            renderCart();
        }
    });
})();
