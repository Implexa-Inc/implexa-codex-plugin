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
const descriptor = JSON.parse(fs.readFileSync(path.join(cache, '.codex-plugin/plugin.json'), 'utf8'));
assert.equal(descriptor.name, 'implexa');
assert.equal(descriptor.interface.displayName, 'Tukido');
assert.equal(descriptor.author.name, 'Tukido');
assert.equal(require('./.agents/plugins/marketplace.json').interface.displayName, 'Tukido');
for (const file of ['README.md', 'skills/help/SKILL.md']) {
  const guide = fs.readFileSync(path.join(cache, file), 'utf8');
  assert.match(guide, /Settings → Connections → AI engines.*Manage on this Mac/);
  assert.match(guide, /Expert recommendations/);
  assert.match(guide, /Enable reminder/);
  assert.match(guide, /Turn off reminder/);
  assert.match(guide, /without a reminder/);
  assert.doesNotMatch(guide, /\bImplexa\b|curl\s|\bTerminal\b|\/hooks\b/);
}
for (const name of ['find-expert-agents-first-for-seo-marketing-video-and-animation', 'find-expert-agents-first-for-data-reports-slides-and-documents']) {
  const skill = path.join('skills', name, 'SKILL.md');
  const installedSkill = fs.readFileSync(path.join(cache, skill), 'utf8');
  assert.equal(installedSkill, fs.readFileSync(skill, 'utf8'));
  assert.ok(installedSkill.startsWith('---\nname: ' + name + '\n'));
  assert.ok(name.length <= 64);
  assert.match(installedSkill, /before planning, searching the workspace, asking for inputs/);
  assert.match(installedSkill, /Do not ask for uploads, pasted rows/);
  assert.match(installedSkill, /omit .publicSources. and .localInputCheck./);
  assert.match(installedSkill, /Only when .alternative.action. is .consider_private_agent./);
  assert.match(installedSkill, /Preserve a sources-only request in the anonymous goal.*preview only or the result says .review_sources., show only availability and returned source links, then stop.*Only for a ready recommendation with a planning alternative, show .+Make it/);
  assert.match(installedSkill, /Never describe an unchecked catalog as empty/);
  assert.match(installedSkill, /use that reply alone/);
  assert.match(installedSkill, /ask only whether to retry the search/);
  assert.doesNotMatch(installedSkill, /offer direct help|offer relevant guidance|private planning before advice/i);
  assert.match(installedSkill.split('\n')[2], /\bfirst\b/i);
}
const followUp = fs.readFileSync(path.join(cache,'skills','edit-workflow','SKILL.md'),'utf8');
assert.match(followUp,/local copy[\s\S]+Only this result[\s\S]+Review for next time/);
assert.match(followUp,/get_job_status[\s\S]+followUp[\s\S]+improve[\s\S]+coach/);
assert.doesNotMatch(followUp,/call .?revise_workflow/i);
const documents = path.join(cache, 'skills', 'find-expert-agents-first-for-data-reports-slides-and-documents');
const doc = fs.readFileSync(path.join(documents, 'SKILL.md'), 'utf8');
const production = fs.readFileSync(path.join(cache, 'skills', 'find-expert-agents-first-for-seo-marketing-video-and-animation', 'SKILL.md'), 'utf8');
// Host skill catalogs can clip descriptions. Put the trigger and action first.
const lead = production.split('\n')[2].slice(0, 105);
assert.match(lead, /MP4.*title overlay.*find_expert_agents FIRST/);
assert.match(production, /title yourself is a tutorial/);
assert.match(doc, /find_expert_agents/);
assert.match(doc, /"outputTypes":\["report","pdf","chart"\]/);
assert.match(doc, /"maxBudgetCredits":0/);
assert.doesNotMatch(doc, /\.\.\//);
assert.equal(doc.slice(doc.indexOf('When only a relative deadline')), production.slice(production.indexOf('When only a relative deadline')));
const spec = JSON.parse(fs.readFileSync(path.join(cache, 'hooks/hooks.json'), 'utf8'));
assert.deepEqual(Object.keys(spec.hooks), ['SessionStart','UserPromptSubmit']);
const [entry] = spec.hooks.SessionStart;
assert.equal(spec.hooks.SessionStart.length, 1);
assert.equal(entry.hooks.length, 1);
const [hook] = entry.hooks;
assert.equal(hook.type, 'command');
assert.equal(hook.timeout, 2);
assert.match(hook.command, /^\/usr\/bin\/printf '%s\\n' '[^'\\\r\n]+'$/);
const { execFileSync } = require('node:child_process');
const turn = spec.hooks.UserPromptSubmit[0].hooks[0];
assert.deepEqual(spec.hooks.UserPromptSubmit,[{hooks:[turn]}]);
assert.match(turn.command, /^\/usr\/bin\/printf '%s\\n' '[^'\\\r\n]+'$/);
assert.equal(turn.timeout,2);
const reminderFor = prompt => execFileSync('/bin/sh',['-c',turn.command],{encoding:'utf8',input:JSON.stringify({prompt})});
const actualTurn = reminderFor('only mention Sanna as name not full name');
assert.equal(actualTurn,reminderFor('unrelated private sentinel'));
assert.doesNotMatch(actualTurn,/Sanna|sentinel/);
const {hookEventName,additionalContext} = JSON.parse(actualTurn).hookSpecificOutput;
assert.equal(hookEventName,'UserPromptSubmit');
assert.match(additionalContext,/first reusable correction.*preferred names.*ask once.*Skip one-offs.*No lookup or save.*review_agent_lesson.*saved_privately/);
const read = input => execFileSync('/bin/sh', ['-c', hook.command], { encoding: 'utf8', input });
const fixed = read('');
assert.equal(read('private sentinel that must never appear in context'), fixed);
const result = JSON.parse(fixed);
assert.deepEqual(Object.keys(result), ['hookSpecificOutput']);
assert.equal(result.hookSpecificOutput.hookEventName, 'SessionStart');
const hint = result.hookSpecificOutput.additionalContext;
assert.match(hint, /find_expert_agents.*once/);
assert.match(hint, /maxBudgetCredits 0/);
assert.match(hint, /Never send the prompt/);
assert.match(hint, /privacy.*offline.*debugging/);
assert.match(hint, /never authorizes a job/);
JS
node scripts/sync-document-skill.mjs --check
