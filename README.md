# XploitScan MCP server and plugins

This repository holds the XploitScan MCP server, the same server published on npm as [`xploitscan-mcp`](https://www.npmjs.com/package/xploitscan-mcp), plus plugin manifests for Cursor and Claude Code.

XploitScan is a static security scanner for AI-generated code. The MCP server gives your AI coding agent three tools: `scan_code`, `explain_rule` and `grade_code`. It runs locally over stdio, scans only the file contents your agent passes to it, and sends no telemetry. Without an API key it runs the 30 free rules and makes no network calls. With `XPLOITSCAN_API_KEY` from a paid plan it runs all 223 rules: it sends the key to xploitscan.com to check your plan, then downloads the paid rules and caches them in `~/.xploitscan/`. The server does not upload your code.

The CLI and MCP server packages on npm are MIT-licensed; the source repo is private, and the paid rules and hosted service are proprietary. This repository holds the built server file (dist/index.js, the same file as the npm package), not its TypeScript source. The paid rules are not in this repository and are not part of the MIT license.

## Use the MCP server

Most users don't need this repository. Add the npm package to your MCP client:

```json
{
  "mcpServers": {
    "xploitscan": {
      "command": "npx",
      "args": ["-y", "xploitscan-mcp@latest"]
    }
  }
}
```

To run it from this repository instead (Node.js 20 or later):

```
npm install --omit=dev
node dist/index.js
```

## Cursor plugin

The repository root is a Cursor plugin: `rules/xploitscan-security.mdc` (security rules for the agent) and `mcp.json` (the MCP server above).

## Claude Code plugin

The repository root is also a Claude Code plugin: `.claude-plugin/plugin.json`, the skill in `skills/xploitscan-security/`, and `.mcp.json`. To install it from this repository as a marketplace:

```
claude plugin marketplace add bgage72590/xploitscan-mcp
claude plugin install xploitscan@xploitscan
```

Both plugins start the server with `npx -y xploitscan-mcp@1.9.4`, so the first start downloads that package and its dependencies from the npm registry. After that, without an API key, the server makes no network calls.

## Full MCP server documentation

Tools, input schemas, paid-plan setup and privacy details are in the npm README: https://www.npmjs.com/package/xploitscan-mcp

Website: https://xploitscan.com

## Security, license and privacy

Report a security issue privately to admin@xploitscan.com (policy: https://xploitscan.com/security). Please don't open a public issue.

Copyright (c) 2026 Cipherline LLC. MIT License (see LICENSE). The MIT license does not grant rights to the XploitScan name. Cursor, Claude and Claude Code are names of their respective owners; XploitScan is not affiliated with or endorsed by them.

Privacy: https://xploitscan.com/privacy

## License

MIT (see LICENSE), Copyright (c) 2026 Cipherline LLC. The MIT license covers the files in this repository, the 30 free rules built into dist/index.js, and the public rule information in it (rule IDs, OWASP and CWE mappings, impact text). It does not cover the paid rules. They are not in this repository. When you set XPLOITSCAN_API_KEY on a paid plan, the server downloads them and saves a copy in ~/.xploitscan/. They remain proprietary to Cipherline LLC and are not part of the MIT license. Third-party packages bundled in this repository are listed, with their license texts, in THIRD_PARTY_NOTICES.
