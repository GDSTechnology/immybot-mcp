# @gdstechnology/node-immybot

GDS Technology's vendored copy of the ImmyBot API client that `immybot-mcp` uses.
The upstream README is kept as [README.upstream.md](README.upstream.md).

## Where this came from

- **Source:** [GDSTechnology/node-immybot](https://github.com/GDSTechnology/node-immybot) `main` at
  `f059dcf` (fork of `WYRE-AI/node-immybot`). `src/`, `tests/` and the build config are copied unchanged.
- **Same code as kvm1 ran:** every source file in the source map of `@wyre-ai/node-immybot` 1.1.0, the
  version inside the kvm1 image (`ghcr.io/wyre-ai/immybot-mcp@sha256:9ecf3837…`), is identical to the fork's
  `main` and to upstream `v1.1.0` and `main`. Only package metadata differs between those tags.
- **Licence:** Apache-2.0 (`LICENSE`, kept unchanged). No NOTICE file exists upstream.
- **Changed here:** package name (`@gdstechnology/node-immybot`), `private: true`, no GitHub Packages
  `publishConfig`, and the `exports` type paths now point at the files tsup really emits
  (`index.d.ts` / `index.d.cts`; upstream pointed at a missing `index.d.mts`).

See `../../CHANGELOG.GDS.md` for the full record. Build with `npm run build` (tsup, ESM + CJS); test with
`npm test` (vitest + msw).

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
