# Tukido for Codex

Build an agent from a playbook, find one trained by an expert, or start work with one of your own in the [Tukido app](https://app.implexa.ai). This integration connects Codex to Tukido so it can run your agents. Review results, answer questions, and manage schedules in Tukido.

## Connect Codex on macOS

Open Tukido Desktop and sign in. To connect a separate Codex installation directly, run:

```bash
curl -fsSL https://core.implexa.ai/install-for-codex.sh | bash
```

This installs the plugin and its local connection to Tukido Desktop. Keep Tukido Desktop running while Codex uses the connection. If you installed from Codex’s plugin marketplace, the script also sets up the local connection.

Start in [Your agents](https://app.implexa.ai/workflows?tab=manage) or the [Expert Agents Marketplace](https://app.implexa.ai/workflows?tab=rent). Check progress and review results in [Work](https://app.implexa.ai/work).

## Existing Codex workflows

The [bundled commands](./skills/) support existing personal and team libraries, shared skill links, and schedules. The scheduled-run callback is invoked by existing schedules.

## How the connection works

- Codex connects through a local, same-user Unix socket. Tukido Desktop restricts which MCP methods it forwards and sends them only to the configured Tukido service.
- Tukido Desktop keeps the account key encrypted using macOS Keychain. The installer and Codex configuration require no account key.
- The connection is scoped by the private socket path, allowed MCP methods, the signed-in account, and the Desktop session. Other processes running as the same macOS user may be able to reach the socket during that session.

## Disconnect

Sign out of Tukido Desktop to revoke the local connection. To remove the connection from Codex, remove the `[mcp_servers.implexa]` block from `~/.codex/config.toml`. Remove `~/.implexa/bin/implexa-codex-mcp` if no other local installation uses it.

[Download Tukido](https://implexa.ai/install) · [Support](mailto:hello@implexa.ai) · [MIT license](./LICENSE)
