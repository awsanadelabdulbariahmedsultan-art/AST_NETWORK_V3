const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const path = require("path");
const config = require("./config");
const listingRoutes = require("./routes/listing");
const authRoutes = require("./routes/auth");

const app = express();

// Security headers
app.use(helmet({ contentSecurityPolicy: false }));

// Strict CORS configuration
app.use(
  cors({
    origin: (origin, callback) => {
      if (!origin || config.corsAllowedOrigins.includes(origin)) {
        return callback(null, true);
      }
      return callback(new Error("CORS origin not allowed"));
    }
  })
);

app.use(express.json({ limit: "100kb" }));

// Lightweight in-memory rate limiter (use Redis in multi-instance production)
const buckets = new Map();
app.use("/api/", (req, res, next) => {
  const ip = req.ip || req.socket.remoteAddress || "unknown";
  const now = Date.now();
  const entry = buckets.get(ip) || { count: 0, start: now };
  if (now - entry.start > config.rateLimit.windowMs) {
    entry.count = 0;
    entry.start = now;
  }
  entry.count += 1;
  buckets.set(ip, entry);
  if (entry.count > config.rateLimit.maxRequests) {
    return res.status(429).json({ error: "Rate limit exceeded. Try again shortly." });
  }
  return next();
});

// API routes
app.use("/api/v1/auth", authRoutes);
app.use("/api/v1", listingRoutes);

// Serve PWA frontend statically
const frontendDir = path.join(__dirname, "..", "frontend");
app.use(express.static(frontendDir));

app.get("*", (_req, res) => {
  res.sendFile(path.join(frontendDir, "index.html"));
});

if (require.main === module) {
  app.listen(config.port, () => {
    console.log(`AST Network V3 server running on http://localhost:${config.port}`);
  });
}

module.exports = app;
