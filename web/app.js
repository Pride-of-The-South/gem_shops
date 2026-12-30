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
        category: 'All',
        query: '',
        cart: new Map(), // name -> qty
        busy: false,
    };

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
        const cur = state.cart.get(name) || 0;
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

    function showTip(it, ev) {
        tipEl.innerHTML = `
            <div class="itemTitle">
                <strong>${it.label}</strong>
                <small>${it.w || 1}×${it.h || 1}</small>
            </div>
            <p>${it.desc || ''}</p>
            <dl class="itemMeta">
                <dt>Category</dt><dd>${it.cat || 'General'}</dd>
                <dt>Unit Price</dt><dd>${fmtMoney(it.price)}</dd>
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

        filtered.forEach((it) => {
            const cell = document.createElement('div');
            cell.className = 'cell';

            const qty = state.cart.get(it.name) || 0;
            const tile = document.createElement('div');
            tile.className = 'tile' + (qty > 0 ? ' in-cart' : '');
            tile.style.setProperty('--tone', it.tone || '#795cf5');

            tile.appendChild(renderItemVisual(it, 'tile-icon'));

            if (qty > 0) {
                const qEl = document.createElement('em');
                qEl.className = 'qty-pill';
                qEl.textContent = '×' + qty;
                tile.appendChild(qEl);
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
            tile.addEventListener('mouseenter', (ev) => showTip(it, ev));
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
            plus.title = 'Add 1';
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
        shopSub.textContent = `Cash on hand: ${fmtMoney(state.cash)}`;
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
        document.body.hidden = true;
        postNui('close', {});
    }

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
            if (res && res.ok) {
                state.cart.clear();
                showStatus(res.message || 'Purchase complete.', true);
            } else {
                showStatus((res && res.message) || 'Could not complete purchase.', false);
            }
            renderStock();
            renderCart();
        });
    });

    window.addEventListener('keydown', (ev) => {
        if (!state.open) return;
        if (ev.key === 'Escape') {
            ev.preventDefault();
            closeShop();
        }
    });

    window.addEventListener('message', (ev) => {
        const d = ev.data;
        if (!d) return;
        if (d.action === 'open') {
            if (d.accent) {
                document.documentElement.style.setProperty('--accent', d.accent);
            }
            state.open     = true;
            state.shopId   = d.shopId;
            state.label    = d.label || 'Shop';
            state.cash     = Number(d.cash) || 0;
            state.items    = Array.isArray(d.items) ? d.items : [];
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
            document.body.hidden = true;
        } else if (d.action === 'cash' && typeof d.cash === 'number') {
            state.cash = d.cash;
            renderCart();
        }
    });
})();
