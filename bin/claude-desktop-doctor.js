#!/usr/bin/env node
"use strict";

const { spawnSync } = require("node:child_process");
const path = require("node:path");
const os = require("node:os");

const root = path.resolve(__dirname, "..");
const platform = os.platform();

console.log("=== Claude Desktop Doctor (Read-Only Diagnostics) ===");
console.log(`OS: ${platform} (${os.arch()})\n`);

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
console.log("- Appeal / KYC Generator: https://m8500321.github.io/claude-desktop-cn-toolkit/");
console.log("- Cowork CN Workflows:    https://m8500321.github.io/claude-cowork-cn-workflows/");
console.log("- Token Billing Checker:  https://m8500321.github.io/token-bill-check/");

process.exit(res.status ?? 0);
