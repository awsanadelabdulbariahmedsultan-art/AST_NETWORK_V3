/* AST Network V3.3 - Supabase Auth & Cloud Favorites Sync (Zero-Dependency) */
(() => {
  const SESSION_KEY = "ast_supabase_session";
  const state = {
    enabled: false,
    url: "",
    anonKey: "",
    session: null,
    user: null,
    ready: false
  };

  function emitChange() {
    window.dispatchEvent(new CustomEvent("ast:auth-change", { detail: { ...state } }));
  }

  function loadStoredSession() {
    try {
      const raw = localStorage.getItem(SESSION_KEY);
      if (!raw) return null;
      const parsed = JSON.parse(raw);
      return parsed && parsed.access_token ? parsed : null;
    } catch {
      return null;
    }
  }

  function saveSession(session) {
    state.session = session;
    state.user = session ? session.user || null : null;
    try {
      if (session) {
        localStorage.setItem(SESSION_KEY, JSON.stringify(session));
      } else {
        localStorage.removeItem(SESSION_KEY);
      }
    } catch {
      /* ignore storage errors */
    }
    emitChange();
  }

  function parseHashSession() {
    if (!window.location.hash || !window.location.hash.includes("access_token=")) return null;
    const params = new URLSearchParams(window.location.hash.replace(/^#/, ""));
    const accessToken = params.get("access_token");
    if (!accessToken) return null;
    const session = {
      access_token: accessToken,
      refresh_token: params.get("refresh_token") || "",
      expires_in: Number(params.get("expires_in") || 3600),
      token_type: params.get("token_type") || "bearer",
      expires_at: Math.floor(Date.now() / 1000) + Number(params.get("expires_in") || 3600),
      user: null
    };
    try {
      history.replaceState(null, "", window.location.pathname + window.location.search);
    } catch {
      /* ignore */
    }
    return session;
  }

  function headers(extra = {}) {
    const h = {
      apikey: state.anonKey,
      "Content-Type": "application/json",
      ...extra
    };
    if (state.session && state.session.access_token) {
      h.Authorization = `Bearer ${state.session.access_token}`;
    }
    return h;
  }

  async function fetchUser() {
    if (!state.enabled || !state.session?.access_token) return null;
    const res = await fetch(`${state.url}/auth/v1/user`, {
      headers: headers()
    });
    if (!res.ok) {
      saveSession(null);
      return null;
    }
    const user = await res.json();
    state.user = user;
    state.session.user = user;
    saveSession(state.session);
    return user;
  }

  async function refreshIfNeeded() {
    if (!state.enabled || !state.session?.refresh_token) return;
    const now = Math.floor(Date.now() / 1000);
    if (state.session.expires_at && state.session.expires_at - now > 120) return;
    try {
      const res = await fetch(`${state.url}/auth/v1/token?grant_type=refresh_token`, {
        method: "POST",
        headers: { apikey: state.anonKey, "Content-Type": "application/json" },
        body: JSON.stringify({ refresh_token: state.session.refresh_token })
      });
      if (!res.ok) {
        saveSession(null);
        return;
      }
      const data = await res.json();
      if (data.access_token) {
        data.expires_at = now + Number(data.expires_in || 3600);
        saveSession(data);
      }
    } catch {
      /* keep offline state */
    }
  }

  async function init() {
    try {
      const res = await fetch("/api/v1/auth/config");
      if (res.ok) {
        const cfg = await res.json();
        state.enabled = Boolean(cfg.enabled && cfg.url && cfg.anonKey);
        state.url = cfg.url || "";
        state.anonKey = cfg.anonKey || "";
      }
    } catch {
      state.enabled = false;
    }

    if (state.enabled) {
      const hashSession = parseHashSession();
      if (hashSession) {
        saveSession(hashSession);
        await fetchUser();
      } else {
        const stored = loadStoredSession();
        if (stored) {
          state.session = stored;
          state.user = stored.user || null;
          await refreshIfNeeded();
          if (state.session) await fetchUser();
        }
      }
    }

    state.ready = true;
    emitChange();
    return state;
  }

  async function signUp(email, password) {
    if (!state.enabled) throw new Error("SUPABASE_NOT_CONFIGURED");
    const res = await fetch(`${state.url}/auth/v1/signup`, {
      method: "POST",
      headers: { apikey: state.anonKey, "Content-Type": "application/json" },
      body: JSON.stringify({ email, password })
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.msg || data.error_description || data.error || "Sign up failed");
    if (data.access_token) {
      data.expires_at = Math.floor(Date.now() / 1000) + Number(data.expires_in || 3600);
      saveSession(data);
    }
    return data;
  }

  async function signIn(email, password) {
    if (!state.enabled) throw new Error("SUPABASE_NOT_CONFIGURED");
    const res = await fetch(`${state.url}/auth/v1/token?grant_type=password`, {
      method: "POST",
      headers: { apikey: state.anonKey, "Content-Type": "application/json" },
      body: JSON.stringify({ email, password })
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.msg || data.error_description || data.error || "Sign in failed");
    data.expires_at = Math.floor(Date.now() / 1000) + Number(data.expires_in || 3600);
    saveSession(data);
    return data;
  }

  async function sendMagicLink(email) {
    if (!state.enabled) throw new Error("SUPABASE_NOT_CONFIGURED");
    const res = await fetch(`${state.url}/auth/v1/otp`, {
      method: "POST",
      headers: { apikey: state.anonKey, "Content-Type": "application/json" },
      body: JSON.stringify({
        email,
        create_user: true,
        options: { email_redirect_to: window.location.origin }
      })
    });
    if (!res.ok) {
      const data = await res.json().catch(() => ({}));
      throw new Error(data.msg || data.error_description || "Magic link failed");
    }
    return true;
  }

  function signInWithGoogle() {
    if (!state.enabled) throw new Error("SUPABASE_NOT_CONFIGURED");
    const redirectTo = encodeURIComponent(window.location.origin);
    window.location.href = `${state.url}/auth/v1/authorize?provider=google&redirect_to=${redirectTo}`;
  }

  async function signOut() {
    if (state.enabled && state.session?.access_token) {
      try {
        await fetch(`${state.url}/auth/v1/logout`, {
          method: "POST",
          headers: headers()
        });
      } catch {
        /* ignore network error */
      }
    }
    saveSession(null);
  }

  // Cloud favorites sync (user_favorites table)
  async function loadCloudFavorites() {
    if (!state.enabled || !state.user?.id || !state.session?.access_token) return null;
    try {
      const res = await fetch(
        `${state.url}/rest/v1/user_favorites?select=symbol&user_id=eq.${encodeURIComponent(state.user.id)}`,
        { headers: headers() }
      );
      if (!res.ok) return null;
      const rows = await res.json();
      return Array.isArray(rows) ? rows.map((r) => String(r.symbol).toUpperCase()) : null;
    } catch {
      return null;
    }
  }

  async function addCloudFavorite(symbol) {
    if (!state.enabled || !state.user?.id || !state.session?.access_token) return false;
    try {
      const res = await fetch(`${state.url}/rest/v1/user_favorites`, {
        method: "POST",
        headers: headers({ Prefer: "resolution=ignore-duplicates" }),
        body: JSON.stringify({ user_id: state.user.id, symbol: String(symbol).toUpperCase() })
      });
      return res.ok;
    } catch {
      return false;
    }
  }

  async function removeCloudFavorite(symbol) {
    if (!state.enabled || !state.user?.id || !state.session?.access_token) return false;
    try {
      const res = await fetch(
        `${state.url}/rest/v1/user_favorites?user_id=eq.${encodeURIComponent(state.user.id)}&symbol=eq.${encodeURIComponent(String(symbol).toUpperCase())}`,
        { method: "DELETE", headers: headers() }
      );
      return res.ok;
    } catch {
      return false;
    }
  }

  window.ASTAuth = {
    getState: () => ({ ...state }),
    init,
    signUp,
    signIn,
    sendMagicLink,
    signInWithGoogle,
    signOut,
    loadCloudFavorites,
    addCloudFavorite,
    removeCloudFavorite
  };
})();
