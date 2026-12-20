# GDS immybot-mcp — Fork Changelog

This file records how GDS Technology's fork diverges from upstream
(`WYRE-AI/immybot-mcp`). It is kept by hand (the automated `CHANGELOG.md` is
managed by semantic-release), like `CHANGELOG.GDS.md` in GDSTechnology/psarelay,
so the "what shipped and why" survives without GitHub PR pages, for example
after leaving the fork network.

Upstream baseline: `WYRE-AI/immybot-mcp` main at `9cfe9ec` (v1.2.8), which is the
code in the image kvm1 ran before the peel
(`ghcr.io/wyre-ai/immybot-mcp@sha256:9ecf3837636af987ae29c786545d7910d0ee70493460233f416275efd573434d`,
2 tools at `tools/list`: `immybot_navigate`, `immybot_status`), plus the Dec 2026
security sweep (`sec/deps-2026-12`, PR #1).

---

## Unreleased — 2026-12-20 — Peel: our own image, no private WYRE registry

- **Why:** GDS stopped running vendor (WYRE) MCP images and waiting on WYRE for
  fixes. The server now builds from this repo into our own image,
  `ghcr.io/gdstechnology/immybot-mcp`, with only the public npm registry.

- **Vendored ImmyBot client (`packages/node-immybot`, `@gdstechnology/node-immybot`).**
  Upstream depended on `@wyre-ai/node-immybot` ^1.0.0, published only on WYRE's
  private GitHub Packages registry.
  - **Taken from:** GDSTechnology/node-immybot `main` at `f059dcf` (our fork of
    `WYRE-AI/node-immybot`): `src/`, `tests/`, `tsup.config.ts`, `tsconfig.json`,
    `vitest.config.ts`, unchanged. The upstream README is kept as
    `README.upstream.md`.
  - **Same code as kvm1 ran:** the kvm1 image carries `@wyre-ai/node-immybot`
    1.1.0. Every source file in its source map is identical to the fork's
    `main` and to upstream `v1.1.0` and `main` (only package metadata differs
    between those tags), so the peel changes no client behaviour.
  - **Licence:** Apache-2.0 (`LICENSE`, kept unchanged). No NOTICE file exists
    upstream.
  - **Package changes:** name `@gdstechnology/node-immybot` 1.1.0-gds.1,
    `private: true`, no GitHub Packages `publishConfig`, and the `exports` type
    paths point at what tsup really emits (`index.d.ts` / `index.d.cts`;
    upstream pointed at a missing `index.d.mts`).
  - Wired as an npm workspace with a `file:` dependency, so `npm ci` never asks
    any registry for it. `npm run build` builds it first (tsup, ESM + CJS);
    `npm test` and `npm run lint` also run its own suite (vitest + msw) and type
    check. The root vitest config is limited to `src/**` so the two suites stay
    apart. `.npmrc` (GitHub Packages lines) is removed and the Dockerfile no
    longer needs an `npmrc` BuildKit secret.

- **S2S stays conditional, and is now loud when off.** Upstream already enforces
  `X-Gateway-S2S` only when `CONDUIT_S2S_SECRET` is set; that logic is unchanged.
  - Secret set: enforced exactly as upstream (401 on a missing or bad header).
  - Secret unset (kvm1): no enforcement, same as the image kvm1 ran. kvm1 runs
    it with `AUTH_MODE=env` and the port published on the host's `127.0.0.1`
    only, because its callers (n8n and the OpenAI tunnel-client) cannot sign
    `X-Gateway-S2S`. Exposure is unchanged. (The server listens on all
    interfaces inside the container, as upstream; it does not read
    `MCP_HTTP_HOST`.)
  - New: one startup warning in that case (`S2S_DISABLED_WARNING` in
    `src/s2s-verify.ts`), so the mode is never silent.

- **Image and build provenance.**
  - `scripts/build-image.sh` (copied from psarelay): builds `--platform linux/amd64`,
    tags `:<version>` and `:<short-sha>`, bakes VERSION / COMMIT_SHA / BUILD_DATE,
    refuses a dirty tree.
  - The Dockerfile takes those as build args into OCI labels and
    `GDS_VERSION` / `GDS_COMMIT_SHA` / `GDS_BUILD_DATE`; `/health` now reports
    `version` (`GDS_VERSION`). Labels point at GDSTechnology. Base stays
    `node:26.15.1-alpine`, runtime user stays non-root `mcp` (uid 1001).
  - Added `.dockerignore`.

- **Tool parity:** the new image lists the same tools as the kvm1 image (diff
  empty); see the peel PR for the run.

- **Not changed:** tool code, tool names and schemas, decision-tree navigation,
  gateway-mode header auth. The upstream `.github/workflows` are left as they
  were (GDS CI runs locally); they still reference WYRE's reusable workflows and
  are not used by GDS.
