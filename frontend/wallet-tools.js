/* AST Network V3.4 - Wallet Suite (Multi-Wallet Watchlist, Receive QR, Transfer, Scan QR, Swap History, Latency) */
(() => {
  const WALLETS_KEY = "ast_wallet_list_v1";
  const SWAP_HIST_KEY = "ast_swap_history_v1";
  const ACTIVE_WALLET_KEY = "ast_active_wallet_id";

  const EXPLORERS = {
    ethereum: { name: "Etherscan", url: "https://etherscan.io/address/" },
    bsc: { name: "BscScan", url: "https://bscscan.com/address/" },
    polygon: { name: "PolygonScan", url: "https://polygonscan.com/address/" },
    ast: { name: "AST Blockscout", url: "https://explorer.awsansultan.tech/address/" },
    blockscan: { name: "Blockscan", url: "https://blockscan.com/address/" }
  };

  const isEvmAddr = (v) => /^0x[a-fA-F0-9]{40}$/.test((v || "").trim());
  const shortAddr = (v) => (v && v.length >= 12 ? `${v.slice(0, 6)}...${v.slice(-4)}` : v || "غير مربوطة");

  function loadJSON(key, fallback) {
    try {
      const v = JSON.parse(localStorage.getItem(key) || "null");
      return v ?? fallback;
    } catch {
      return fallback;
    }
  }
  function saveJSON(key, val) {
    try {
      localStorage.setItem(key, JSON.stringify(val));
    } catch {
      /* ignore */
    }
  }

  let wallets = loadJSON(WALLETS_KEY, []);
  let activeId = localStorage.getItem(ACTIVE_WALLET_KEY) || "";
  let qrStream = null;

  function getActiveWallet() {
    if (!wallets.length) return null;
    return wallets.find((w) => w.id === activeId) || wallets[0];
  }

  function setActiveWallet(id) {
    activeId = id;
    try {
      localStorage.setItem(ACTIVE_WALLET_KEY, id);
    } catch {
      /* ignore */
    }
    renderWalletSummary();
    renderWalletListModal();
  }

  function addWallet(label, address) {
    const addr = address.trim();
    if (!isEvmAddr(addr)) throw new Error("أدخل عنوان EVM صحيح يبدأ بـ 0x وطوله 42 خانة.");
    if (wallets.some((w) => w.address.toLowerCase() === addr.toLowerCase())) {
      throw new Error("هذا العنوان مضاف مسبقاً.");
    }
    const item = {
      id: "w_" + Date.now().toString(36),
      label: (label || "").trim() || `Wallet ${addr.slice(-4)}`,
      address: addr,
      addedAt: new Date().toISOString()
    };
    wallets.unshift(item);
    saveJSON(WALLETS_KEY, wallets);
    setActiveWallet(item.id);
    return item;
  }

  function removeWallet(id) {
    wallets = wallets.filter((w) => w.id !== id);
    saveJSON(WALLETS_KEY, wallets);
    if (activeId === id) activeId = wallets[0]?.id || "";
    renderWalletSummary();
    renderWalletListModal();
  }

  // Latency ping to backend health endpoint
  async function updateLatency() {
    const el = document.getElementById("ast-latency-pill");
    if (!el) return;
    const t0 = performance.now();
    try {
      const res = await fetch("/api/v1/health", { cache: "no-store" });
      const ms = Math.max(1, Math.round(performance.now() - t0));
      el.innerHTML = `<span class="lat-dot ${res.ok ? "ok" : "warn"}"></span>${ms} ms`;
    } catch {
      el.innerHTML = `<span class="lat-dot off"></span>offline`;
    }
  }

  function getSelectedNetworkKey() {
    const sel = document.getElementById("network-select");
    const v = (sel?.value || "ethereum").toLowerCase();
    if (v.includes("bsc") || v.includes("56")) return "bsc";
    if (v.includes("poly") || v.includes("137")) return "polygon";
    if (v.includes("ast") || v.includes("9041993")) return "ast";
    return "ethereum";
  }

  function renderWalletSummary() {
    const w = getActiveWallet();
    const labelEl = document.getElementById("active-wallet-name");
    const addrEl = document.getElementById("active-wallet-short");
    const recvBtn = document.getElementById("v34-copy-active");
    if (labelEl) labelEl.textContent = w ? w.label : "إدارة المحافظ";
    if (addrEl) addrEl.textContent = w ? shortAddr(w.address) : "أضف أو اربط محفظة 0x...";
    if (recvBtn) recvBtn.hidden = !w;
    renderHistoryPanel();
  }

  function renderWalletListModal() {
    const listEl = document.getElementById("wl-list");
    if (!listEl) return;
    if (!wallets.length) {
      listEl.innerHTML = `<div class="empty-note muted small">لا توجد محافظ مضافة بعد. أضف عنوان محفظة للمراقبة أو اربط MetaMask.</div>`;
      return;
    }
    const netKey = getSelectedNetworkKey();
    const exp = EXPLORERS[netKey] || EXPLORERS.ethereum;
    listEl.innerHTML = wallets
      .map((w) => {
        const isAct = getActiveWallet()?.id === w.id;
        return `
        <div class="wl-row ${isAct ? "active" : ""}">
          <div class="wl-meta" data-select="${w.id}">
            <strong>${escapeHtml(w.label)} ${isAct ? '<span class="wl-badge">النشطة</span>' : ""}</strong>
            <div class="muted tiny mono">${shortAddr(w.address)}</div>
          </div>
          <div class="wl-actions">
            <a class="btn-outline-sm" href="${EXPLORERS.blockscan.url}${w.address}" target="_blank" rel="noopener">Blockscan</a>
            <a class="btn-outline-sm" href="${exp.url}${w.address}" target="_blank" rel="noopener">${exp.name}</a>
            <button class="icon-btn tiny-btn" type="button" data-del="${w.id}" aria-label="حذف">🗑</button>
          </div>
        </div>`;
      })
      .join("");

    listEl.querySelectorAll("[data-select]").forEach((el) => {
      el.addEventListener("click", () => setActiveWallet(el.dataset.select));
    });
    listEl.querySelectorAll("[data-del]").forEach((el) => {
      el.addEventListener("click", (e) => {
        e.stopPropagation();
        removeWallet(el.dataset.del);
      });
    });
  }

  function renderHistoryPanel() {
    const box = document.getElementById("v34-history-links");
    if (!box) return;
    const w = getActiveWallet();
    if (!w) {
      box.innerHTML = `<div class="empty-note muted small">أضف أو اختر محفظة لعرض سجل معاملاتها المباشر على المستكشفات.</div>`;
      return;
    }
    const netKey = getSelectedNetworkKey();
    const exp = EXPLORERS[netKey] || EXPLORERS.ethereum;
    box.innerHTML = `
      <div class="kv-row"><span>المحفظة النشطة</span><strong class="mono">${shortAddr(w.address)}</strong></div>
      <div class="inline-row" style="margin-top:10px;">
        <a class="btn-gold" href="${EXPLORERS.blockscan.url}${w.address}" target="_blank" rel="noopener">فتح في Blockscan</a>
        <a class="btn-outline-sm" href="${exp.url}${w.address}" target="_blank" rel="noopener">فتح في ${exp.name}</a>
      </div>`;
  }

  function renderSwapHistory() {
    const box = document.getElementById("v34-swap-history");
    if (!box) return;
    const items = loadJSON(SWAP_HIST_KEY, []);
    if (!items.length) {
      box.innerHTML = `<div class="empty-note muted small">لا توجد عمليات مبادلة مسجلة محلياً بعد. للمزيد راجع مستكشف الكتل.</div>`;
      return;
    }
    box.innerHTML = items
      .slice(0, 8)
      .map(
        (it) => `<div class="kv-row"><span>${escapeHtml(it.pair)}</span><strong class="tiny muted">${escapeHtml(it.time)}</strong></div>`
      )
      .join("");
  }

  function openModal(id) {
    const el = document.getElementById(id);
    if (el) el.classList.remove("hidden");
  }
  function closeModal(id) {
    const el = document.getElementById(id);
    if (el) el.classList.add("hidden");
    if (id === "v34-scan-modal") stopCamera();
  }

  function escapeHtml(s) {
    return String(s || "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  }

  function openReceiveModal() {
    const w = getActiveWallet();
    const netKey = getSelectedNetworkKey();
    const warnEl = document.getElementById("recv-net-warn");
    const addrEl = document.getElementById("recv-addr-full");
    const qrBox = document.getElementById("recv-qr-box");
    const labels = { ethereum: "Ethereum (ERC-20)", bsc: "BNB Smart Chain (BEP-20)", polygon: "Polygon", ast: "AST Network (9041993)" };
    if (warnEl) warnEl.textContent = `الشبكة الحالية: ${labels[netKey] || netKey} — تأكد من مطابقة الشبكة عند التحويل.`;
    if (!w) {
      if (addrEl) addrEl.textContent = "لم يتم تحديد محفظة بعد. أضف عنواناً أو اربط MetaMask أولاً.";
      if (qrBox) qrBox.innerHTML = `<div class="empty-note muted small">أضف محفظة لتوليد رمز QR</div>`;
    } else {
      if (addrEl) addrEl.textContent = w.address;
      if (qrBox && window.ASTQR) qrBox.innerHTML = window.ASTQR.renderSVG(w.address, 210);
    }
    openModal("v34-receive-modal");
  }

  async function startCamera() {
    const video = document.getElementById("scan-video");
    const status = document.getElementById("scan-status");
    if (!video || !navigator.mediaDevices?.getUserMedia) {
      if (status) status.textContent = "الكاميرا غير متاحة في هذا المتصفح — يمكنك لصق العنوان يدوياً أو رفع صورة QR.";
      return;
    }
    try {
      qrStream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "environment" } });
      video.srcObject = qrStream;
      await video.play();
      if ("BarcodeDetector" in window) {
        const detector = new window.BarcodeDetector({ formats: ["qr_code"] });
        if (status) status.textContent = "وجّه الكاميرا نحو رمز QR لعنوان محفظة 0x...";
        const loop = async () => {
          if (!qrStream) return;
          try {
            const codes = await detector.detect(video);
            if (codes.length && codes[0].rawValue) {
              handleScannedValue(codes[0].rawValue);
              return;
            }
          } catch {
            /* ignore frame error */
          }
          requestAnimationFrame(loop);
        };
        requestAnimationFrame(loop);
      } else if (status) {
        status.textContent = "المتصفح لا يدعم القراءة المباشرة للـ QR — استخدم «رفع صورة» أو الصق العنوان.";
      }
    } catch {
      if (status) status.textContent = "تعذر تشغيل الكاميرا. اسمح بإذن الكاميرا أو الصق العنوان يدوياً.";
    }
  }

  function stopCamera() {
    if (qrStream) {
      qrStream.getTracks().forEach((t) => t.stop());
      qrStream = null;
    }
  }

  function handleScannedValue(raw) {
    const cleaned = String(raw || "").replace(/^ethereum:/i, "").split("@")[0].split("?")[0].trim();
    const status = document.getElementById("scan-status");
    if (isEvmAddr(cleaned)) {
      stopCamera();
      closeModal("v34-scan-modal");
      const toInput = document.getElementById("tx-to");
      if (toInput) toInput.value = cleaned;
      openModal("v34-transfer-modal");
    } else if (status) {
      status.textContent = `تمت قراءة النص (${cleaned.slice(0, 28)}) — ليس عنوان محفظة EVM قياسياً.`;
    }
  }

  async function copyText(text, btn) {
    if (!text) return;
    try {
      await navigator.clipboard.writeText(text);
      if (btn) {
        const prev = btn.textContent;
        btn.textContent = "✓ تم النسخ";
        setTimeout(() => (btn.textContent = prev), 1400);
      }
    } catch {
      /* ignore */
    }
  }

  function bindUI() {
    // Open wallet switcher
    document.getElementById("v34-wallet-switcher")?.addEventListener("click", () => {
      renderWalletListModal();
      openModal("v34-wallets-modal");
    });

    // Copy active address
    document.getElementById("v34-copy-active")?.addEventListener("click", (e) => {
      const w = getActiveWallet();
      if (w) copyText(w.address, e.currentTarget);
    });

    // 5 circular wallet actions
    document.getElementById("v34-act-transfer")?.addEventListener("click", () => openModal("v34-transfer-modal"));
    document.getElementById("v34-act-receive")?.addEventListener("click", openReceiveModal);
    document.getElementById("v34-act-scan")?.addEventListener("click", () => {
      openModal("v34-scan-modal");
      startCamera();
    });
    document.getElementById("v34-act-invite")?.addEventListener("click", () => {
      const url = window.location.origin;
      copyText(url);
      alert("تم نسخ رابط التطبيق لمشاركته مع أصدقائك:\n" + url);
    });
    document.getElementById("v34-act-wealth")?.addEventListener("click", () => {
      document.querySelector('#assets-subtabs .subtab[data-asub="earn"]')?.click();
    });

    // Add wallet form
    document.getElementById("wl-add-form")?.addEventListener("submit", (e) => {
      e.preventDefault();
      const label = document.getElementById("wl-label")?.value || "";
      const addr = document.getElementById("wl-addr")?.value || "";
      const msg = document.getElementById("wl-msg");
      try {
        addWallet(label, addr);
        document.getElementById("wl-label").value = "";
        document.getElementById("wl-addr").value = "";
        if (msg) msg.textContent = "تمت إضافة المحفظة وحفظها بنجاح.";
      } catch (err) {
        if (msg) msg.textContent = err.message;
      }
    });

    // Receive copy button
    document.getElementById("recv-copy-btn")?.addEventListener("click", (e) => {
      const w = getActiveWallet();
      if (w) copyText(w.address, e.currentTarget);
    });

    // Scan modal helpers
    document.getElementById("scan-my-qr")?.addEventListener("click", () => {
      closeModal("v34-scan-modal");
      openReceiveModal();
    });
    document.getElementById("scan-supported-btn")?.addEventListener("click", () => {
      openModal("v34-supported-modal");
    });

    // Transfer modal helpers
    document.getElementById("tx-paste-btn")?.addEventListener("click", async () => {
      try {
        const txt = await navigator.clipboard.readText();
        const input = document.getElementById("tx-to");
        if (input && txt) input.value = txt.trim();
      } catch {
        /* ignore */
      }
    });
    document.getElementById("tx-scan-btn")?.addEventListener("click", () => {
      closeModal("v34-transfer-modal");
      openModal("v34-scan-modal");
      startCamera();
    });
    document.getElementById("tx-form")?.addEventListener("submit", async (e) => {
      e.preventDefault();
      const to = (document.getElementById("tx-to")?.value || "").trim();
      const amt = Number(document.getElementById("tx-amt")?.value || 0);
      const token = document.getElementById("tx-token")?.value || "ETH";
      const fb = document.getElementById("tx-feedback");
      if (!isEvmAddr(to)) {
        if (fb) fb.textContent = "عنوان المستلم غير صالح (يجب أن يبدأ بـ 0x).";
        return;
      }
      if (!(amt > 0)) {
        if (fb) fb.textContent = "أدخل مبلغاً أكبر من صفر.";
        return;
      }
      if (!window.ethereum) {
        if (fb) fb.textContent = "اربط محفظة Web3 (مثل MetaMask) لتوقيع وإرسال المعاملة بأمان من جهازك.";
        return;
      }
      try {
        const accounts = await window.ethereum.request({ method: "eth_requestAccounts" });
        const from = accounts[0];
        if (token === "AST") {
          if (fb) fb.textContent = "إرسال توكن AST يتطلب تعيين عنوان العقد الرسمي (AST_TOKEN_CONTRACT_ADDRESS) أولاً.";
          return;
        }
        const valueHex = "0x" + (BigInt(Math.round(amt * 1e9)) * BigInt(1e9)).toString(16);
        const hash = await window.ethereum.request({
          method: "eth_sendTransaction",
          params: [{ from, to, value: valueHex }]
        });
        if (fb) fb.textContent = `تم إرسال المعاملة! Hash: ${hash}`;
      } catch (err) {
        if (fb) fb.textContent = `تم إلغاء أو فشل الإرسال: ${err?.message || "خطأ"}`;
      }
    });

    // Contract checker shortcut
    document.getElementById("v34-check-contract")?.addEventListener("click", () => {
      const addr = (document.getElementById("v34-contract-input")?.value || "").trim();
      const msg = document.getElementById("v34-contract-msg");
      if (!isEvmAddr(addr)) {
        if (msg) msg.textContent = "أدخل عنوان عقد صحيح يبدأ بـ 0x.";
        return;
      }
      window.open(`${EXPLORERS.blockscan.url}${addr}`, "_blank", "noopener");
      if (msg) msg.textContent = "تم فتح العقد في Blockscan للتحقق الرسمي.";
    });

    // Close modal buttons
    document.querySelectorAll("[data-close-modal]").forEach((btn) => {
      btn.addEventListener("click", () => closeModal(btn.dataset.closeModal));
    });

    // Sync connected MetaMask account automatically into wallet list if user clicks connect
    if (window.ethereum?.on) {
      window.ethereum.on("accountsChanged", (accs) => {
        if (accs && accs[0] && !wallets.some((w) => w.address.toLowerCase() === accs[0].toLowerCase())) {
          try {
            addWallet("MetaMask", accs[0]);
          } catch {
            /* ignore */
          }
        }
      });
    }

    document.getElementById("network-select")?.addEventListener("change", () => {
      renderWalletSummary();
      renderWalletListModal();
    });

    renderWalletSummary();
    renderSwapHistory();
    updateLatency();
    setInterval(updateLatency, 30000);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", bindUI);
  } else {
    bindUI();
  }
})();
