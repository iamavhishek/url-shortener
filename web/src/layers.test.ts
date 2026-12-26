import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.dirname(fileURLToPath(import.meta.url));

function walk(dir: string): string[] {
  const files: string[] = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) files.push(...walk(full));
    else if (/\.(ts|tsx)$/.test(entry.name)) files.push(full);
  }
  return files;
}

const patterns = [
  /\bimport\s+(?:type\s+)?(?:[^;'"]*?\s+from\s+)?["']([^"']+)["']/g,
  /\bexport\s+(?:type\s+)?(?:[^;'"]*?\s+from\s+)["']([^"']+)["']/g,
  /\bimport\s*\(\s*["']([^"']+)["']\s*\)/g,
];

function specifiers(source: string): string[] {
  const found: string[] = [];
  for (const pattern of patterns) {
    for (const match of source.matchAll(pattern)) found.push(match[1]);
  }
  return found;
}

function layerOf(file: string): string | null {
  const relative = path.relative(root, file).split(path.sep)[0];
  return ["repo", "state", "ui"].includes(relative) ? relative : null;
}

const violations: string[] = [];
let layered = 0;
for (const file of walk(root)) {
  const layer = layerOf(file);
  if (!layer) continue;
  layered++;
  const source = fs.readFileSync(file, "utf8");
  for (const specifier of specifiers(source)) {
    const where = path.relative(root, file);
    if (specifier.startsWith(".")) {
      const target = path.resolve(path.dirname(file), specifier);
      const targetLayer = layerOf(target);
      if (!targetLayer) continue;
      if (layer === "repo" && (targetLayer === "state" || targetLayer === "ui"))
        violations.push(`${where} imports ${specifier} (${targetLayer})`);
      if (layer === "state" && targetLayer === "ui")
        violations.push(`${where} imports ${specifier} (ui)`);
      if (layer === "ui" && targetLayer === "repo")
        violations.push(`${where} imports ${specifier} (repo)`);
    } else if (
      layer === "repo" &&
      /^(react|react-dom|zustand)(\/|$)/.test(specifier)
    ) {
      violations.push(`${where} imports ${specifier}`);
    }
  }
}

test("layers only depend in one direction: ui -> state -> repo", () => {
  assert.ok(layered > 20, `scanned ${layered} layered files`);
  assert.deepEqual(violations, []);
});
