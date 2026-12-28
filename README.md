# Tukido for Codex

Build an agent from a playbook, find one trained by an expert, or start work with one of your own in the [Tukido app](https://app.implexa.ai). This integration connects Codex to Tukido so it can run your agents. Review results, answer questions, and manage schedules in Tukido.

## Connect on Mac

1. [Download Tukido Desktop](https://implexa.ai/install), open it and sign in.
2. Connect Codex during setup. If you already use Tukido, open **Settings → Connections → AI engines** and choose **Manage on this Mac**.
3. Check **Expert recommendations**. Keep Tukido Desktop open and start a new Codex session after connecting.

### Optional Codex reminder

The connected plugin can suggest an expert agent without a reminder. If Codex often misses a brief, choose **Enable reminder** under **Expert recommendations** during setup or in **Manage on this Mac**. Choose **Turn off reminder** there to stop the reminder and keep ordinary suggestions.

The reminder gives Codex a fixed instruction at session start. The reminder itself reads no prompts or files and makes no network requests. Codex still decides when to check for a match.

## Ask for a finished file

> Turn my walkthrough into a 40-second vertical house tour with captions. Show me my options first.

For a new deliverable such as an audit, campaign, sales summary or video, Codex can send Tukido a short, non-identifying summary and known format hints to look for a match. The lookup sends no files and starts no work or spending. Ask Codex to work directly, privately or offline to skip it.

If Codex gives you a review code, click the Tukido icon in the Mac menu bar and choose **Review proposal** with that code. Review the inputs, permissions and costs before confirming a run. The latest 32 proposals are available for up to 30 minutes in the linked session. After a restart or account change, check Work for an existing run.

## Manage your agents

Start in [Your agents](https://app.implexa.ai/workflows?tab=manage) or the [Expert Agents Marketplace](https://app.implexa.ai/workflows?tab=rent). Check progress and review results in [Work](https://app.implexa.ai/work).

## Existing Codex workflows

The plugin retains its original ID `implexa@implexa`. The [bundled commands](./skills/) support existing personal and team libraries, shared skill links, and schedules. The scheduled-run callback is invoked by existing schedules.

## How the connection works

- Codex connects through a local, same-user Unix socket. Tukido Desktop restricts which MCP methods it forwards and sends them only to the configured Tukido service.
- Tukido Desktop keeps the account key encrypted using macOS Keychain. The installer and Codex configuration require no account key.
- The connection is scoped by the private socket path, allowed MCP methods, the signed-in account, and the Desktop session. Other processes running as the same macOS user may be able to reach the socket during that session.

## Disconnect

Sign out of Tukido Desktop to revoke the local connection. To remove the connection from Codex, remove the `[mcp_servers.implexa]` block from `~/.codex/config.toml`. Remove `~/.implexa/bin/implexa-codex-mcp` if no other local installation uses it.

[Download Tukido](https://implexa.ai/install) · [Support](mailto:hello@implexa.ai) · [MIT license](./LICENSE)

### Feedback on a completed result

Where enabled, the prompt-submit reminder prints the same short instruction each turn. It does not read or store your message. Your chat model can offer to remember an individual correction privately. A one-time edit changes no defaults. Look for a confirmed save before relying on the rule in a future run. Hook trust stays under your control.
