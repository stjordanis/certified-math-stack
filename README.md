# Certified Math Stack (`v1.0`) — Dual-Verified 63-Tool Frontier CAP Stack & Portable Agent Skills

[![Integrity & Zero-Leak CI](https://github.com/stjordanis/certified-math-stack/actions/workflows/verify_integrity.yml/badge.svg)](https://github.com/stjordanis/certified-math-stack/actions/workflows/verify_integrity.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

> **Author:** Stylianos Iordanis, National Technical University of Athens (NTUA) — ORCID [`0000-0002-1217-5591`](https://orcid.org/0000-0002-1217-5591) · `stjordanis@mail.ntua.gr`  
> **Companion Archives:** [`ntua-certified-math-breakthroughs-2026`](https://github.com/stjordanis/ntua-certified-math-breakthroughs-2026) · [`black-hole-math-graph-universe`](https://github.com/stjordanis/black-hole-math-graph-universe) · [`hesse-elliptic-abelian-variety-lean4`](https://github.com/stjordanis/hesse-elliptic-abelian-variety-lean4)

A reproducible, zero-`sudo`, dual-verified **63-tool computer-assisted proof (CAP), exact optimization, automated theorem proving, and Lean `4.33.1` + Rust `nanoda_lib` research stack**, packaged with portable cross-agent skills compliant with the open [`agentskills.io`](https://agentskills.io/) specification and accompanied by **Paper 11** (*A Dual-Verified 63-Tool Frontier Computer-Assisted Proof Stack and Portable Cross-Agent Skill*).

---

## 1. Why This Stack Exists

Across **22 independent hostile soundness referee suites** on AI-generated mathematical certificates, frontier LLMs repeatedly emitted subtle `Int64`/`Int128` bit-shift wraparounds, uncovered asymptotic tail domains, and unpinned cutoffs that passed self-tests—yet were immediately caught by **zero-shared-code dual verification** (independent Python/Julia/FLINT-Arb/C99/Rust engines + hostile CLI tamper probes).

This repository packages our complete live-verified **`63 / 63` zero-`sudo` toolchain** (`26` Core + `20` Tier A-1 Frontier + `17` Tier B isolated Julia `1.12.7` environments) and portable multi-agent skill bundles so any coding agent (**Antigravity, Claude Code, Codex CLI, Cursor, GitHub Copilot, Gemini CLI**) enforces strict dual-kernel certification out of the box.

---

## 2. Repository Contents

- **`skills/certified-math-stack/`** — Complete portable [`agentskills.io`](https://agentskills.io/) bundle:
  - [`SKILL.md`](skills/certified-math-stack/SKILL.md) — 6-lane problem-to-toolchain decision tree, 2 GB WSL2 memory guardrail, license air-gap rules, and hard tool blacklist.
  - [`references/google-proof-discovery-protocol.md`](skills/certified-math-stack/references/google-proof-discovery-protocol.md) — Operational distillation of the December 2026 Google Research proof-discovery advances (**Cogentic** [`arXiv:2609.40324v2`](https://arxiv.org/abs/2609.40324), **Aletheia** [`arXiv:2602.10177`](https://arxiv.org/abs/2602.10177), **LEAP** [`arXiv:2606.03303`](https://arxiv.org/abs/2606.03303), [`google-deepmind/superhuman`](https://github.com/google-deepmind/superhuman)): orchestrator/prover/verifier round protocol, the Verified-Lemma Ledger and Dead-End Record, abstention calibration against the `6.5%` frontier base rate, the LEAP AND-OR blueprint DAG, citation grounding and priority etiquette, and the pre-release checklist. `SKILL.md` §5 carries the condensed 8-step loop.
  - [`references/cli-and-lakefile-recipes.md`](skills/certified-math-stack/references/cli-and-lakefile-recipes.md) — Ready-to-run `lakefile.toml`, `VeriPB`/`CakePB`, `ClusteredLowRankSolver.jl`, `msolve`/`flatter`, `BallArithmetic.jl`, `RadiiPolynomial.jl`, and `ore_algebra` recipes.
  - [`scripts/audit_dual_verify.sh`](skills/certified-math-stack/scripts/audit_dual_verify.sh) — Deterministic WSL 2 GB `prlimit` guard, `VeriPB` + HOL4-verified `CakePB` pseudo-Boolean checker, and `lean4export` + Rust `nanoda_lib` dual-kernel auditor.
- **`skills/math-reasoning-trace-methodology/`** — Companion structured mathematical proof-discovery methodology skill ([`SKILL.md`](skills/math-reasoning-trace-methodology/SKILL.md)).
- **`paper/`** — **Paper 11** (*A Dual-Verified 63-Tool Frontier Computer-Assisted Proof Stack and Portable Cross-Agent Skill*): compiled PDF (`paper11_frontier_certified_math_stack.pdf`) + complete LaTeX & BibTeX sources.
- **`docs/`** — Full survey and live-verified `63 / 63` benchmark inventory:
  - [`FRONTIER_CERTIFIED_MATH_SOFTWARE_SURVEY.md`](docs/FRONTIER_CERTIFIED_MATH_SOFTWARE_SURVEY.md)
  - [`TOOLBOX_INVENTORY_63_TOOLS.md`](docs/TOOLBOX_INVENTORY_63_TOOLS.md)
- **`examples/lean4_nanoda_certified/`** — Two zero-Mathlib, zero-`sorry`, zero-`native_decide` Lean `4.33.1` modules independently re-checked in zero-shared-code Rust `nanoda_bin v0.4.33`:
  - [`HesseGroupLawKernelCore.lean`](examples/lean4_nanoda_certified/HesseGroupLawKernelCore.lean) (`2,482` declarations checked, `98.4 MB` peak RSS)
  - [`TeorthC103aHeilbronnWR.lean`](examples/lean4_nanoda_certified/TeorthC103aHeilbronnWR.lean) (`1,946` declarations checked, `29.5 MB` peak RSS, certifying $C_{103a} \ge 1/5558$)

---

## 3. One-Shot Cross-Agent Skill Installation

```bash
# Copy canonical skill bundle into any repository (read natively by Antigravity, Codex, Cursor, Copilot, Gemini CLI)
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

## 4. Citation

See [`CITATION.cff`](CITATION.cff) for BibTeX / APA metadata.
