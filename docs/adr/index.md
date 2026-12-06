# Architecture Decision Records

| ADR  | Title                                                     | Status   |
| ---- | --------------------------------------------------------- | -------- |
| 0001 | Hybrid monorepo: pnpm+Turborepo + uv + Cargo + Make       | Accepted |
| 0002 | `.bin` envelope format v1                                 | Accepted |
| 0003 | X25519 + XChaCha20-Poly1305 hybrid construction           | Accepted |
| 0004 | Stateless backend, no DB                                  | Accepted |
| 0005 | Header stripping strategy                                 | Accepted |
| 0006 | Air-gap operator workflow                                 | Accepted |
| 0007 | Licensing: MIT core + GPL-3.0 CLI                         | Accepted |
| 0008 | No external audit — compensating controls                 | Accepted |
| 0009 | Strict contribution policy                                | Accepted |
| 0010 | Client key material handling                              | Accepted |
| 0011 | Documentation model: specs/ADRs/tickets/runbooks/handoffs | Accepted |
| 0012 | Threat model baseline                                     | Accepted |
| 0013 | Two-way comms — deferred to post-MVP                      | Accepted |
| 0014 | Storage backend: filesystem + LUKS USB for MVP            | Accepted |
| 0015 | RTL + low-literacy UX baseline                            | Accepted |
| 0016 | Key rotation ceremony                                     | Accepted |
| 0017 | CSP and SRI strategy                                      | Accepted |
| 0018 | Reproducible builds for CLI                               | Accepted |
| 0019 | Rust toolchain — track latest stable (1.100.0)            | Accepted |


## Adding a new ADR

1. Copy `template.md` to `NNNN-kebab-case-title.md`.
2. Fill it in.
3. Add a row to the table above.
4. PR with `docs/adr/` in the changed paths — requires crypto reviewer
   approval if the ADR touches security-sensitive components.
