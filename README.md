# Certified Math Stack (`v1.2`) — Dual-Verified 63-Tool Frontier CAP Stack, Portable Agent Skills & Fast Dual-Kernel NDJSON Tooling

[![Integrity & Zero-Leak CI](https://github.com/stjordanis/certified-math-stack/actions/workflows/verify_integrity.yml/badge.svg)](https://github.com/stjordanis/certified-math-stack/actions/workflows/verify_integrity.yml)
[![Zenodo Concept DOI](https://img.shields.io/badge/Zenodo%20Concept%20DOI-10.5281%2Fzenodo.25161966-blue.svg)](https://doi.org/10.5281/zenodo.25161966)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

> **Author:** Stylianos Iordanis, Ph.D. Candidate & Researcher, Laboratory for Maritime Transport (LMT), National Technical University of Athens (NTUA) — ORCID [`0000-0002-1217-5591`](https://orcid.org/0000-0002-1217-5591) · `stjordanis@mail.ntua.gr`  
> **Companion Archives:** [`ntua-certified-math-breakthroughs-2026`](https://github.com/stjordanis/ntua-certified-math-breakthroughs-2026) (`v2.34`) · [`black-hole-math-graph-universe`](https://github.com/stjordanis/black-hole-math-graph-universe) · [`hesse-elliptic-abelian-variety-lean4`](https://github.com/stjordanis/hesse-elliptic-abelian-variety-lean4)

A reproducible, zero-`sudo`, dual-verified **63-tool computer-assisted proof (CAP), exact optimization, automated theorem proving, and Lean `4.33.1` + Rust `nanoda_bin v0.4.33` research stack**, packaged with portable cross-agent skills compliant with the open [`agentskills.io`](https://agentskills.io/) specification, the December 2026 **Cogentic / Aletheia / LEAP** proof-discovery orchestration protocol, the **R64 GitHub-Wide Hostile Referee Novelty Gate**, a **`20×+` faster guillemet-safe memoized NDJSON exporter**, and **Paper 11** (*A Dual-Verified 63-Tool Frontier Computer-Assisted Proof Stack and Portable Cross-Agent Skill*).

---

## 1. Proven Track Record (`ntua-certified-math-breakthroughs-2026`, `v2.34`)

This stack and its portable agent skills power the live [`ntua-certified-math-breakthroughs-2026`](https://github.com/stjordanis/ntua-certified-math-breakthroughs-2026) archive:

- **`40 / 40` consecutive first-pass CI-green public releases** (`v1.0`–`v2.34`, `0` violations under automated `CLEAN_ZERO_LEAK` and SHA-256 verification).
- **`386` zero-`sorry` Lean `4.33.1` files / `353,867` lines** (`266` standalone modules + `120` bundled `lefttosolve2/open-math-agents` PR payloads; `119 / 119` unique live CI-green PRs, `111` merged), including the **world-first end-to-end pure-kernel dual-verified proof of Ballantine–Beck–Merca Conjecture 1(ii) (`arXiv:2408.13346`, all `n ≥ 21`)** (`8,019` lines, `269` proved declarations, cutoff lowered `100,000 → 134` with zero external scripts).
- **`302,552` cumulative zero-shared-code Rust `nanoda_bin v0.4.33` dual-kernel declarations checked (`0` errors, `0` double-counting)** under strict `[propext, Classical.choice, Quot.sound]` axiom enforcement.
- **`100 / 100` `teorth/optimizationproblems` certified world records across `80` constants** (`0` retractions across `25` independent hostile referee suites) and **`5` certified MIPLIB 2017 `open-v31` global optimality closures** plus the `ns1690781` exact-rational primal repair (`-929.710622406000`) & global dual world record (`-932.685275760`, `1,403 / 1,404` `viprchk`-refuted opening boxes).

Across **22+ independent hostile soundness referee suites**, frontier LLMs repeatedly emitted subtle `Int64`/`Int128` bit-shift wraparounds, uncovered asymptotic tails, unpinned cutoffs, and missed prior GitHub refutations — every one caught by **zero-shared-code dual verification** plus our **R64 GitHub-Wide Novelty Gate**.

---

## 2. What's New in `v1.2`

1. **`20×+` Faster Guillemet-Safe Memoized NDJSON Exporter ([`tools/export_nanoda_ndjson_fast.lean`](tools/export_nanoda_ndjson_fast.lean)):** Standalone Lean `4.33.1` exporter streaming Lean export format v3.1.0 NDJSON directly to Rust `nanoda_bin v0.4.33`. Adds `Std.HashMap` DAG memoization over `Name`, `Level`, and `Expr`, single-pass `RecursorVal` indexing, and full French-guillemet identifier parsing (`«...»`, e.g. `Arxiv.«2408.13346».oddCount_three_ge_distinctCount_three`) — achieving **`20×+` speedups** over unmemoized exporters while producing bit-identical, axiom-audited NDJSON closures (`302,552` declarations verified in `v2.34`).
2. **R64 GitHub-Wide Hostile Referee Novelty Gate (`SKILL.md` §5, `references/google-proof-discovery-protocol.md` §6–§7, `references/cli-and-lakefile-recipes.md` §9):** Mandatory 3-layer pre-claim priority check verifying **(a)** live upstream `main` file/sorry status, **(b)** all upstream open & closed PRs, AND **(c)** GitHub-wide `gh search repos` + `gh search code` before any "world-first" claim. Born directly from Hostile Referee #64, which prevented a false "world-first disproof" claim on Matt DeVos's rainbow directed cycle question (`SandsSauerWoodrow.sands_sauer_woodrow.variants.rainbow_cycle`, still labeled `@[category research open]` with `0` upstream PRs) by locating two prior external single-kernel Lean 4 GitHub repos while certifying our independent pure-kernel proof as the first zero-shared-code Rust `nanoda_bin` dual-kernel verification.
3. **Full Google Research Dec 2026 Proof-Discovery Protocol (`Cogentic` / `Aletheia` / `LEAP`):** Complete sanitized operational distillation and 8-step multi-agent loop inside `skills/certified-math-stack/`.

---

## 3. Repository Contents

- **`skills/certified-math-stack/`** — Complete portable [`agentskills.io`](https://agentskills.io/) bundle:
  - [`SKILL.md`](skills/certified-math-stack/SKILL.md) — 6-lane problem-to-toolchain decision tree, 2 GB WSL2 memory guardrail, license air-gap rules, hard tool blacklist, 8-step Cogentic/Aletheia/LEAP loop, and R64 novelty gate.
  - [`references/google-proof-discovery-protocol.md`](skills/certified-math-stack/references/google-proof-discovery-protocol.md) — Operational distillation of **Cogentic** ([`arXiv:2609.40324v2`](https://arxiv.org/abs/2609.40324)), **Aletheia** ([`arXiv:2602.10177`](https://arxiv.org/abs/2602.10177)), **LEAP** ([`arXiv:2606.03303`](https://arxiv.org/abs/2606.03303)), [`google-deepmind/superhuman`](https://github.com/google-deepmind/superhuman), and the **R64 GitHub-Wide Hostile Referee Novelty Gate**.
  - [`references/cli-and-lakefile-recipes.md`](skills/certified-math-stack/references/cli-and-lakefile-recipes.md) — Ready-to-run `lakefile.toml`, `VeriPB`/`CakePB`, `ClusteredLowRankSolver.jl`, `msolve`/`flatter`, `BallArithmetic.jl`, `RadiiPolynomial.jl`, `ore_algebra`, fast NDJSON export, and R64 novelty-gate CLI recipes.
  - [`scripts/audit_dual_verify.sh`](skills/certified-math-stack/scripts/audit_dual_verify.sh) — Deterministic WSL 2 GB `prlimit` guard, `VeriPB` + HOL4-verified `CakePB` pseudo-Boolean checker, and `lean4export` / `export_nanoda_ndjson_fast.lean` + Rust `nanoda_lib` dual-kernel auditor.
- **`tools/`** — Standalone certified proof utilities:
  - [`tools/export_nanoda_ndjson_fast.lean`](tools/export_nanoda_ndjson_fast.lean) — **`20×+` faster guillemet-safe memoized NDJSON exporter** for Lean `4.33.1` → Rust `nanoda_bin v0.4.33` (zero-dependency core Lean, Apache-2.0).
- **`skills/math-reasoning-trace-methodology/`** — Companion structured mathematical proof-discovery methodology skill ([`SKILL.md`](skills/math-reasoning-trace-methodology/SKILL.md)).
- **`paper/`** — **Paper 11** (*A Dual-Verified 63-Tool Frontier Computer-Assisted Proof Stack and Portable Cross-Agent Skill*): compiled PDF (`paper11_frontier_certified_math_stack.pdf`) + complete LaTeX & BibTeX sources.
- **`docs/`** — Full survey and live-verified `63 / 63` benchmark inventory:
  - [`FRONTIER_CERTIFIED_MATH_SOFTWARE_SURVEY.md`](docs/FRONTIER_CERTIFIED_MATH_SOFTWARE_SURVEY.md)
  - [`TOOLBOX_INVENTORY_63_TOOLS.md`](docs/TOOLBOX_INVENTORY_63_TOOLS.md)
- **`examples/lean4_nanoda_certified/`** — Two zero-Mathlib, zero-`sorry`, zero-`native_decide` Lean `4.33.1` modules independently re-checked in zero-shared-code Rust `nanoda_bin v0.4.33`:
  - [`HesseGroupLawKernelCore.lean`](examples/lean4_nanoda_certified/HesseGroupLawKernelCore.lean) (`2,482` declarations checked, `98.4 MB` peak RSS)
  - [`TeorthC103aHeilbronnWR.lean`](examples/lean4_nanoda_certified/TeorthC103aHeilbronnWR.lean) (`1,946` declarations checked, `29.5 MB` peak RSS, certifying $C_{103a} \ge 1/5558$)

---

## 4. Quickstart: Fast Dual-Kernel Export (`export_nanoda_ndjson_fast.lean` → Rust `nanoda_bin`)

```bash
# Export one or more declarations (including guillemet-quoted namespaces like Arxiv.«2408.13346»):
lake env lean --run tools/export_nanoda_ndjson_fast.lean \
  MyProject.MyModule /tmp/my_export.ndjson \
  MyProject.main_theorem

# Re-check in zero-shared-code Rust nanoda_bin v0.4.33 with hard unpermitted-axiom rejection:
nanoda_bin /tmp/nanoda_config.json
```

---

## 5. One-Shot Cross-Agent Skill Installation

```bash
# Copy canonical skill bundle into any repository (read natively by Antigravity, Codex, Cursor, Copilot, Gemini CLI, OpenCode)
mkdir -p .agents/skills
cp -r skills/certified-math-stack .agents/skills/
cp -r skills/math-reasoning-trace-methodology .agents/skills/
chmod +x .agents/skills/certified-math-stack/scripts/audit_dual_verify.sh

# Wire lightweight symlinks for Claude Code
mkdir -p .claude/skills
ln -sfn ../../.agents/skills/certified-math-stack .claude/skills/certified-math-stack
ln -sfn ../../.agents/skills/math-reasoning-trace-methodology .claude/skills/math-reasoning-trace-methodology
```

---

## 6. Citation

See [`CITATION.cff`](CITATION.cff) for BibTeX / APA metadata (`v1.2.0`, December 25, 2026).
