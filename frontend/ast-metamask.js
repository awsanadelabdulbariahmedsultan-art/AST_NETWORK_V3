(function () {
  const AST_TOKEN = {
    address: "0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd",
    symbol: "AST",
    decimals: 18,
    image: `${window.location.origin}/assets/icon-256.png`,
    chainIdHex: "0xaa36a7" // Ethereum Sepolia (11155111)
  };

  function isArabic() {
    const lang = (document.documentElement.lang || "ar").toLowerCase();
    return lang.startsWith("ar");
  }

  async function addAstToMetaMask(btn, msg) {
    if (!window.ethereum) {
      msg.textContent = isArabic()
        ? "افتح الموقع داخل متصفح محفظة MetaMask لإضافة AST."
        : "Open this site inside the MetaMask browser to add AST.";
      return;
    }
    btn.disabled = true;
    try {
      const currentChain = await window.ethereum.request({ method: "eth_chainId" });
      if (currentChain !== AST_TOKEN.chainIdHex) {
        try {
          await window.ethereum.request({
            method: "wallet_switchEthereumChain",
            params: [{ chainId: AST_TOKEN.chainIdHex }]
          });
        } catch (switchErr) {
          msg.textContent = isArabic()
            ? "بدّل المحفظة إلى شبكة Sepolia ثم أعد المحاولة."
            : "Please switch your wallet to Sepolia and try again.";
          btn.disabled = false;
          return;
        }
      }

      const added = await window.ethereum.request({
        method: "wallet_watchAsset",
        params: {
          type: "ERC20",
          options: {
            address: AST_TOKEN.address,
            symbol: AST_TOKEN.symbol,
            decimals: AST_TOKEN.decimals,
            image: AST_TOKEN.image
          }
        }
      });

      msg.textContent = added
        ? (isArabic() ? "تمت إضافة AST مع الشعار داخل MetaMask ✅" : "AST token & logo added to MetaMask ✅")
        : (isArabic() ? "تم إلغاء الإضافة من المحفظة." : "Token addition was cancelled.");
    } catch (err) {
      msg.textContent = err?.message || (isArabic() ? "تعذّرت الإضافة، حاول مجدداً." : "Failed to add token.");
    } finally {
      btn.disabled = false;
    }
  }

  function mountButton() {
    if (document.getElementById("ast-mm-widget")) return;

    const wrap = document.createElement("div");
    wrap.id = "ast-mm-widget";
    wrap.style.cssText =
      "position:fixed;bottom:84px;left:14px;z-index:900;display:flex;flex-direction:column;gap:6px;max-width:220px;";

    const btn = document.createElement("button");
    btn.type = "button";
    btn.style.cssText =
      "display:flex;align-items:center;gap:8px;padding:10px 14px;border-radius:999px;" +
      "border:1px solid rgba(212,175,55,0.55);background:linear-gradient(135deg,#111827,#080c14);" +
      "color:#f8fafc;font-size:12px;font-weight:700;cursor:pointer;" +
      "box-shadow:0 8px 24px rgba(0,0,0,0.45);";

    const icon = document.createElement("img");
    icon.src = AST_TOKEN.image;
    icon.alt = "AST";
    icon.style.cssText = "width:20px;height:20px;border-radius:50%;object-fit:cover;";

    const label = document.createElement("span");
    label.textContent = isArabic() ? "إضافة AST لـ MetaMask" : "Add AST to MetaMask";

    const msg = document.createElement("div");
    msg.style.cssText =
      "font-size:11px;color:#d4af37;background:rgba(8,12,20,0.92);padding:4px 8px;" +
      "border-radius:8px;display:none;";

    btn.appendChild(icon);
    btn.appendChild(label);
    btn.addEventListener("click", () => {
      msg.style.display = "block";
      msg.textContent = isArabic() ? "جارٍ فتح MetaMask..." : "Opening MetaMask...";
      addAstToMetaMask(btn, msg);
    });

    wrap.appendChild(btn);
    wrap.appendChild(msg);
    document.body.appendChild(wrap);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", mountButton);
  } else {
    mountButton();
  }
})();
