#!/usr/bin/env node
// Regenerates the generated data from the sibling repositories:
//   library-dominican-republic-map  -> provinces + municipal boundary polygons
//   dominican-republic-geodata      -> the municipality list (names, ids, cabecera)
//
//   node tool/sync_data.mjs <web-repo> <geodata-repo>           # write
//   node tool/sync_data.mjs <web-repo> <geodata-repo> --check   # fail on drift

import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";

const args = process.argv.slice(2);
const check = args.includes("--check");
const [webRepo, geoRepo] = args.filter((a) => !a.startsWith("--"));
if (!webRepo || !geoRepo) {
  console.error("Usage: node tool/sync_data.mjs <web-repo> <geodata-repo> [--check]");
  process.exit(2);
}
const dir = fileURLToPath(new URL("../lib/src/data/", import.meta.url));
const json = (p) => JSON.parse(readFileSync(p, "utf8"));
const str = (v) => {
  if (typeof v !== "string" || /[\r\n]/.test(v)) throw new TypeError(`Bad string: ${JSON.stringify(v)}`);
  return `'${v.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$")}'`;
};
const num = (v) => {
  if (typeof v !== "number" || !Number.isFinite(v)) throw new TypeError(`Bad number: ${JSON.stringify(v)}`);
  return String(v);
};

// --- provinces ---------------------------------------------------------------
const provinces = json(resolve(webRepo, "src/data/provinces.json"));
const viewBox = provinces.viewBox.trim().split(/\s+/).map(Number);
if (viewBox.length !== 4) throw new Error(`Unexpected viewBox`);
const provinceRows = provinces.provinces.map((p) => {
  if (!/^DO-\d{2}$/.test(p.id)) throw new Error(`Unexpected id: ${p.id}`);
  if (!/^[MmLlHhVvCcSsQqTtAaZz0-9eE\s,.+-]+$/.test(p.path)) throw new Error(`Unexpected path: ${p.id}`);
  return `  Province(
    id: ${str(p.id)},
    name: ${str(p.name)},
    code: ${str(p.code)},
    iso: ${str(p.iso)},
    region: ${str(p.region)},
    capital: ${str(p.capital)},
    abbr: ${str(p.abbr)},
    labelX: ${num(p.labelX)},
    labelY: ${num(p.labelY)},
    path: ${str(p.path)},
  ),`;
});
const provincesDart = `// GENERATED FILE - DO NOT EDIT. Source: library-dominican-republic-map.
// Regenerate with: node tool/sync_data.mjs <web-repo> <geodata-repo>

import '../models/models.dart';

const String mapName = ${str(provinces.name)};
const String mapNameEs = ${str(provinces.nameEs)};

/// SVG viewBox of the map: minX, minY, width, height.
const List<double> mapViewBox = <double>[${viewBox.map(num).join(", ")}];
const double mapWidth = ${num(provinces.width)};
const double mapHeight = ${num(provinces.height)};

const List<Province> provinces = <Province>[
${provinceRows.join("\n")}
];
`;

// --- municipality list (from geodata) ---------------------------------------
const geoSrc = readFileSync(resolve(geoRepo, "src/municipalities.ts"), "utf8");
const startIdx = geoSrc.indexOf("MUNICIPALITY_GROUPS = ");
const literal = geoSrc.slice(geoSrc.indexOf("[", startIdx), geoSrc.indexOf("] as const", startIdx) + 1);
const groups = Function(`"use strict"; return (${literal});`)();
const municipalities = groups.flatMap(([provinceId, list]) =>
  list.map((entry, index) => ({
    id: `${provinceId}-${String(index + 1).padStart(2, "0")}`,
    provinceId,
    name: Array.isArray(entry) ? entry[0] : entry,
    isMain: index === 0,
  })),
);
const municipalitiesDart = `// GENERATED FILE - DO NOT EDIT. Source: dominican-republic-geodata.
// Regenerate with: node tool/sync_data.mjs <web-repo> <geodata-repo>

import '../models/models.dart';

const List<Municipality> municipalities = <Municipality>[
${municipalities
  .map((m) => `  Municipality(id: ${str(m.id)}, provinceId: ${str(m.provinceId)}, name: ${str(m.name)}, isMain: ${m.isMain}),`)
  .join("\n")}
];
`;

// --- municipality boundary polygons (from the web repo) ----------------------
const boundaries = json(resolve(webRepo, "src/data/municipality-boundaries.json"));
const peravia = json(resolve(webRepo, "src/data/peravia-boundaries.json"));
const merged = [
  ...boundaries.municipalities.filter((m) => m.provinceId !== "DO-17"),
  ...peravia.municipalities,
].sort((a, b) => a.id.localeCompare(b.id));
for (const m of merged) {
  if (!/^DO-\d{2}-\d{2}$/.test(m.id)) throw new Error(`Unexpected boundary id: ${m.id}`);
  if (!/^[MLZ0-9eE.,\s+-]+$/.test(m.path)) throw new Error(`Unexpected boundary path: ${m.id}`);
  if (!Array.isArray(m.bounds) || m.bounds.length !== 4) throw new Error(`Bad bounds: ${m.id}`);
}
const boundaryRows = merged.map(
  (m) => `  MunicipalityBoundary(id: ${str(m.id)}, provinceId: ${str(m.provinceId)}, name: ${str(m.name)}, bounds: <double>[${m.bounds.map(num).join(", ")}], path: ${str(m.path)}),`,
);
const boundariesDart = `// GENERATED FILE - DO NOT EDIT.
// Source: geoBoundaries DOM-ADM2 (2020, CC BY 4.0) and, for Peravia, HDX / OCHA
// COD-AB DOM v01 (CC BY-IGO). Display geometry, not current legal boundaries.
// Regenerate with: node tool/sync_data.mjs <web-repo> <geodata-repo>

import '../models/models.dart';

const List<MunicipalityBoundary> municipalityBoundaries = <MunicipalityBoundary>[
${boundaryRows.join("\n")}
];
`;

const outputs = [
  ["provinces_data.dart", provincesDart],
  ["municipalities_data.dart", municipalitiesDart],
  ["municipality_boundaries_data.dart", boundariesDart],
];

if (check) {
  let stale = false;
  for (const [name, content] of outputs) {
    if (readFileSync(resolve(dir, name), "utf8") !== content) {
      console.error(`${name} is out of date. Run tool/sync_data.mjs without --check.`);
      stale = true;
    }
  }
  if (stale) process.exit(1);
  console.log(`Data is up to date (${municipalities.length} municipalities, ${merged.length} polygons).`);
} else {
  for (const [name, content] of outputs) writeFileSync(resolve(dir, name), content);
  console.log(`Wrote ${provinces.provinces.length} provinces, ${municipalities.length} municipalities, ${merged.length} polygons.`);
}
