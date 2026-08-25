# Contributing

You can submit a small isolated fix directly as a pull request. Discuss larger behavior changes in a GitHub Issue first.

## Contribution requirements

- Do not add private data, real replay or account identifiers, secrets, or absolute local paths.
- Use only materials with known compatible provenance and identify the source of adapted content.
- Preserve safe handling of missing BAR data.
- Add or update tests for changed behavior.
- Update user documentation when installation or usage changes.

The checks require Node.js, npm, and a Lua 5.1-compatible `lua` command:

```powershell
npm.cmd install
npm.cmd run check
```

Briefly describe the change and the checks you ran in the pull request.
