#!/usr/bin/env node
"use strict";

const { spawnSync } = require("node:child_process");
const path = require("node:path");
const os = require("node:os");

const root = path.resolve(__dirname, "..");
const platform = os.platform();

function checkClaude56Gate() {
  const probe = spawnSync("claude", ["--version"], { encoding: "utf8", timeout: 4000 });
  if (probe.error || probe.status !== 0) {
    console.log("[5.6 Gate] claude CLI not found on PATH (recommended Claude Code >= 2.1.358 / Desktop 20.3155.1).");
    return;
  }
  const raw = (probe.stdout || probe.stderr || "").trim();
  const m = raw.match(/(\d+)\.(\d+)\.(\d+)/);
  if (!m) {
    console.log(`[5.6 Gate] claude CLI detected: ${raw}`);
    return;
  }
  const [maj, min, pat] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const ok = maj > 2 || (maj === 2 && (min > 1 || (min === 1 && pat >= 354)));
  if (ok) {
    console.log(`[5.6 Gate] PASS — ${raw} meets Claude Opus 5.6 / Sonnet 5.6 minimum (>= 2.1.354).`);
  } else {
    console.log(`[5.6 Gate] WARN — ${raw} is below 2.1.354; Claude 5.6 endpoints return HTTP 403. Upgrade to 2.1.358+ / Desktop 20.3155.1.`);
  }
}

console.log("=== Claude Desktop Doctor v1.2.0 (Read-Only Diagnostics) ===");
console.log(`OS: ${platform} (${os.arch()})\n`);
checkClaude56Gate();
console.log("");

let res;
if (platform === "win32") {
  const script = path.join(root, "scripts", "doctor.ps1");
  res = spawnSync("powershell", ["-ExecutionPolicy", "Bypass", "-File", script], {
    stdio: "inherit",
  });
} else if (platform === "darwin") {
  const script = path.join(root, "scripts", "doctor.sh");
  res = spawnSync("bash", [script], { stdio: "inherit" });
} else {
  console.log("This diagnostic script targets official Claude Desktop on Windows and macOS.");
  console.log("Online appeal & KYC checklist: https://m8500321.github.io/claude-desktop-cn-toolkit/");
  process.exit(0);
}

console.log("\nMore guides & MIT tools:");
console.log("- Appeal / KYC Generator:   https://m8500321.github.io/claude-desktop-cn-toolkit/");
console.log("- Claude 5.6 Toolkit:       https://m8500321.github.io/claude-5-6-toolkit/");
console.log("- Cowork CN Workflows:      https://m8500321.github.io/claude-cowork-cn-workflows/");
console.log("- Token Billing Checker:    https://m8500321.github.io/token-bill-check/");

process.exit(res.status ?? 0);
