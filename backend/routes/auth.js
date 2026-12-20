const express = require("express");
const config = require("../config");

const router = express.Router();

/**
 * Exposes ONLY public client configuration for Supabase Auth.
 * NEVER expose SUPABASE_SERVICE_ROLE_KEY or any private secret here.
 */
router.get("/config", (_req, res) => {
  const enabled = Boolean(config.supabase.url && config.supabase.anonKey);
  res.json({
    provider: "supabase",
    enabled,
    url: enabled ? config.supabase.url : "",
    anonKey: enabled ? config.supabase.anonKey : ""
  });
});

module.exports = router;
