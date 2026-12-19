---
description: 'Show where to build, run, and review agents in Tukido, plus your current balance and existing Codex command reference. Manual-only via /implexa:help.'
disable-model-invocation: true
---

# Tukido help

When the user invokes `/implexa:help`, show their account balance and the Tukido links below. If they ask about a specific existing command, include its matching reference row.

## Step 1 — Fetch the credit balance (free, no-side-effect)

Call **`get_credits`**. The response shape:

```
{
  credits:        <remaining>,
  plan_display:   'Free' | 'Starter' | 'Growth' | 'Pro' | 'Scale',
  plan_status:    'active' | 'past_due' | 'canceled',
  plan_quota:     <total monthly credits>,
  usage_pct:      <0-100>,
  low_balance:    <bool — true if remaining < 100>,
  is_admin_bridge:<bool>,
  is_enterprise:  <bool>,
  billing_url:    'https://admin.implexa.ai/p2p/billing',
}
```

If the call errors (key missing / revoked / network), show the Tukido links and replace the balance block with: `> Account balance unavailable. Open Tukido Desktop and check your connection.`

## Step 2 — Render the page

Use this template, substituting the balance values from Step 1:

```
### 💳 Your account

**Plan**: <plan_display> · <plan_status>
**Credits**: <credits> / <plan_quota>  (<100 - usage_pct>% available)
```

If `low_balance: true`, append: `⚠️ Running low — top up at <billing_url>.`
If `is_admin_bridge: true` OR `is_enterprise: true`, replace the credits line with: `**Enterprise account** — org-level usage at https://admin.implexa.ai/analytics/usage-tool.`

Below the balance, show the following guidance and links.

### Expert recommendations

Connect Codex in Tukido Desktop during setup. To check the connection later, open **Settings → Connections → AI engines**, choose **Manage on this Mac** and look for **Expert recommendations**.

Codex can suggest expert agents without a reminder. Choose **Enable reminder** for a fixed session-start reminder or **Turn off reminder** to stop it and keep ordinary suggestions. The reminder itself reads no prompts or files. For a new brief, Codex can send a short, non-identifying summary and format hints to Tukido. Ask for direct or offline work to skip the lookup.

If Codex offers a code, click the Tukido icon in the Mac menu bar and choose **Review proposal** with that code. You choose the file and confirm any run in Tukido Desktop.

### Manage your agents

- [Build an agent](https://app.implexa.ai/create) from a description or playbook.
- [Your agents](https://app.implexa.ai/workflows?tab=manage) to start a run or manage schedules.
- [Expert Agents Marketplace](https://app.implexa.ai/workflows?tab=rent) to find a trained agent.
- [Work](https://app.implexa.ai/work) to answer questions and review results.

## Existing commands

Use this reference when the user asks for commands or supplies a matching name in `$ARGUMENTS`.

| Command | What it does |
|---|---|
| `/implexa:suggest [for X]` | Find reusable skills and agents. |
| `/implexa:run <what you want>` | Find and run the best match. |
| `/implexa:record` | Save an existing procedure or multi-step job. |
| `/implexa:my-skills [scope]` | Browse personal, team, public, or saved-job libraries. |
| `/implexa:schedule <thing> <cadence>` | Schedule work and set where results are delivered. |
| `/implexa:share-this` | Share an existing saved item. |
| `/implexa:help` | Show this help and check your balance. |
