#!/usr/bin/env bash
# Exercise the actual plugin, reader and cache path in an isolated local home.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
TEMP_HOME="$(mktemp -d "${TMPDIR:-/tmp}/tukido-plugin.XXXXXXXX")"
trap 'rm -rf "$TEMP_HOME"' EXIT
export HOME="$TEMP_HOME" CODEX_HOME="$TEMP_HOME/.codex"
mkdir -m 700 "$CODEX_HOME"
cd "$ROOT"
codex plugin marketplace add "$ROOT"
codex plugin add implexa@implexa
codex plugin list --marketplace implexa --json > "$TEMP_HOME/list.json"
node - "$TEMP_HOME/list.json" <<'JS'
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { installed } = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const { version } = require('./.codex-plugin/plugin.json');
const plugin = installed.find(p => p.pluginId === 'implexa@implexa');
assert.equal(plugin?.enabled, true);
assert.equal(plugin.version, version);
assert.equal(fs.realpathSync(plugin.source.path), process.cwd());
const cache = path.join(process.env.CODEX_HOME, 'plugins/cache/implexa/implexa', version);
for (const name of ['produce-videos-animations-decks-and-reports', 'produce-pdf-reports-and-presentations']) {
  const skill = path.join('skills', name, 'SKILL.md');
  const installedSkill = fs.readFileSync(path.join(cache, skill), 'utf8');
  assert.equal(installedSkill, fs.readFileSync(skill, 'utf8'));
  assert.ok(installedSkill.startsWith('---\nname: ' + name + '\n'));
  assert.match(installedSkill.split('\n')[2], /\bfirst\b/i);
}
const documents = path.join(cache, 'skills', 'produce-pdf-reports-and-presentations');
const shared = fs.readFileSync(path.join(documents, 'SKILL.md'), 'utf8').match(/\[finished work discovery procedure\]\(([^)]+)\)/)[1];
assert.equal(fs.realpathSync(path.resolve(documents, shared)),
  fs.realpathSync(path.join(cache, 'skills', 'produce-videos-animations-decks-and-reports', 'SKILL.md')));
JS
