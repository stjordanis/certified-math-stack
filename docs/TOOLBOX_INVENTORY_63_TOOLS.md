# Certified Math Super-Toolbox Inventory (63 Tools) & Agent Reference

> **Status:** Installed, Live-Verified (**63 / 63** smoke tests PASS: 26 Core + 20 Tier A-1 Frontier + 17 Tier B Isolated Julia `1.12.7`), Active  
> **Scope:** the author's research workspace (open math conjectures, `teorth/optimizationproblems` WRs, `lefttosolve` / `FormalConjectures` Lean 4 proofs, extremal graph theory, number theory, polyhedral combinatorics, algebraic geometry, certified ball/rational arithmetic, arbitrary-precision SDP/SOS/flag algebras, infinite-dimensional CAP/spectral eigenpairs, pseudo-Boolean & dynamic symmetry proofs, holonomic creative telescoping, dual-kernel Rust Lean 4 auditing)  
> **Installation Hygiene:** **Zero `sudo`**, zero OS-wide mutations, isolated Windows `--user` Python 3.12 wheels + isolated WSL user-space environment at `$HOME/math_tools` (**7.15 GB** total footprint after cache cleanup: `1.51 GB` Core + `1.18 GB` Tier A-1 binaries/env/FriCAS + `2.46 GB` isolated `ore_algebra[passagemath]` venv + `2.00 GB` air-gapped Tier B Julia `1.12.7` depot across `sdp`/`cap`/`oscar`; 0 background daemons).  

---

## 1. Environment Layout & Activation

| Layer | Root Location | Isolation & Notes |
| :--- | :--- | :--- |
| **Windows Python 3.12** | CPython 3.12 (`python.exe`) + per-user `site-packages` (`pip install --user`) | Prebuilt AMD64 binary wheels installed via `--user`. Native zero-WSL execution. |
| **Windows Existing Tools** | `%USERPROFILE%\.elan\bin\lean.exe`, `wolframscript.exe` (Wolfram Engine 15.0) | Pre-existing Lean 4.33.1 and WolframScript 15.0 (untouched, verified live). |
| **WSL Isolated Conda-Forge Env** | `$HOME/math_tools/env` (`python 3.12.16`) | Built with static `$HOME/math_tools/bin/micromamba` (`2.10.0`). Cache cleaned (`2.25 GB`). |
| **WSL Standalone User Binaries** | `$HOME/math_tools/bin` (`203 MB`) & `$HOME/math_tools/local` (`52 MB`) | User-space C/C++/Rust/CakeML builds: Core (`vampire`, `eprover`, `kissat`, `drat-trim`, `lrat-check`, `plantri`, `fullgen`) + Tier A-1 (`flatter`, `msolve`, `sollya`, `gappa`, `veripb`, `cake_pb*`, `roundingsat`, `smsg`, `glasgow_*`, `BreakID`, `sbva`, `caqe`, `nanoda_bin`, `fricas`). |
| **WSL Isolated Holonomic / CAS Roots** | `$HOME/math_tools/fricas` (`174 MB`) & `$HOME/math_tools/venvs/ore` (`2.46 GB`) | Official FriCAS 1.4.0 Linux amd64 tarball + isolated `ore_algebra 0.5` / `passagemath 10.8.17` Python 3.12 venv (no monolithic Sage). |
| **WSL Activation Helper** | `$HOME/math_tools/env.sh` | Prepends `$HOME/math_tools/bin`, `$HOME/math_tools/local/bin`, `$HOME/math_tools/env/bin` to `PATH` and sets `LD_LIBRARY_PATH` (`$HOME/math_tools/local/lib:$HOME/math_tools/env/lib`). Never modifies `~/.bashrc` or `pre-existing user venvs`. |
| **WSL Isolated Julia `1.12.7` Depot (Tier B)** | `$HOME/math_tools/julia_depot` | 100% air-gapped (`JULIA_DEPOT_PATH=$HOME/math_tools/julia_depot`, `--startup-file=no`). **2.0 GB** total across all 3 envs (`compiled` 1.2G, `artifacts` 575M, `packages` 249M). Never touches `~/.julia` or `~/.bashrc`. |
| **WSL Isolated Julia Tier B Envs** | `$HOME/math_tools/julia_envs/{sdp,cap,oscar}` | Three modular environments (**160 KB** manifests): `sdp` (11 pkgs), `cap` (11 pkgs), `oscar` (3 modular pkgs: `AlgebraicSolving`, `Hecke`, `Nemo`). |
| **WSL Julia Tier B Wrapper** | `$HOME/math_tools/julia_tier_b.sh` | Exposes `julia_sdp`, `julia_cap`, `julia_oscar` (sourced or direct CLI), enforcing air-gapped depot, `JULIA_NUM_PRECOMPILE_TASKS=1`, `--threads=1`, `--heap-size-hint=1200M`. |
| **WSL Pre-Existing Tools** | `/usr/bin/M2` (`1.22`), `$HOME/.elan/bin/lean` (`4.33.1`), `/usr/bin/z3` (`4.8.12`) | Verified live alongside the new toolbox (untouched). |

### Mandatory Windows → WSL Invocation Rule (Zero BOM / Zero `shell=True`)
Never pipe PowerShell strings directly into `wsl bash -s` (PowerShell injects a UTF-8 BOM and `\r\n` line endings that break Linux parsers and tools). Per `SEC-INV-03`, always invoke WSL via Python with structured argument lists and explicit UTF-8 LF bytes:

```python
import subprocess

wsl_script = """set -euo pipefail
source $HOME/math_tools/env.sh
# your Linux commands here (strictly LF line endings)
gp -q -f <<< 'print(lindep([1, Pi^2, zeta(2)])); quit;'
"""
res = subprocess.run(
    ["wsl", "bash", "-s"],
    input=wsl_script.encode("utf-8"),
    capture_output=True,
    check=True,
)
print(res.stdout.decode("utf-8"))
```

---

## 2. Unified Verified Tool Inventory (63 / 63 Live Smoke Tests PASS)

### 2A. Newly Installed Core Mathematical Breakthrough Toolbox

| # | Tool | Domain / Core Strength | Windows Path / Pkg | WSL Path / Pkg | Verified Version | Live Smoke Test & Verified Output | Runtime | License |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- | ---: | :--- |
| 1 | **`python-flint`** (FLINT 3 + Arb) | C-native rigorous ball arithmetic (`arb`/`acb`: `zeta`, `gamma`, `bessel_j`, `airy`, `acb.integral`), `fmpz_poly` factoring, `fmpz_mat.lll` | `python -c "import flint"` | `$HOME/math_tools/env/bin/python` (`libflint 3.6.0`) | **`0.9.0`** | 105-dps `arb(3).zeta()` = `[1.2020569031...525815 +/- 3.81e-102]`; factored $x^6 - 1$ into 4 irreducibles; 3×3 `fmpz_mat.lll()` | 63.3 ms | MIT (wrapper) / LGPL-3.0+ (FLINT) |
| 2 | **`gmpy2`** (GMP/MPFR/MPC) | 50×–200× faster exact `mpz`/`mpq`, certified primality, high-precision reals/complex | `python -c "import gmpy2"` | `$HOME/math_tools/env/bin/python` | **`2.3.2`** (`GMP 6.3.0`, `MPFR 4.2.2`, `MPC 1.4.1`) | `is_prime(2^127 - 1) == True`; exact `mpq(1,3)+mpq(1,6) == 1/2` | 7.5 ms | LGPL-3.0+ |
| 3 | **`cvc5`** | SOTA SMT solver: `QF_NRA` nonlinear real arithmetic, quantifiers, algebraic datatypes, Alethe/LFSC proofs | `python -c "import cvc5"` | `$HOME/math_tools/env/bin/python` | **`1.5.0`** | `QF_NRA`: $x^2 + y^2 < 2xy$ proved **`unsat`** | 49.9 ms | BSD-3-Clause |
| 4 | **`PySAT` (`python-sat`)** | Unified Python SAT/MaxSAT (`Cadical195`, Glucose, Lingeling, RC2 MaxSAT, `CardEnc`/`PBEnc`) | `python -c "import pysat"` | `$HOME/math_tools/env/bin/python` | **`1.9.dev27`** | `Cadical195` on `PHP(4,3)` → **UNSAT** with 15-line proof | 22.3 ms | MIT |
| 5 | **`OR-Tools` CP-SAT** | Combinatorial witness & counterexample engine (Ramsey, Sidon, Latin/magic squares, graph coloring) | `python -c "import ortools"` | `$HOME/math_tools/env/bin/python` | **`9.15.6755`** | $R(3,3)>5$ $K_5$ 2-coloring witness ($C_5$ red edges) + $R(3,3)\le 6$ $K_6$ **UNSAT** | 2118 ms (1st import) | Apache-2.0 |
| 6 | **`clingo`** | Answer Set Programming (ASP): inductive graph, Ramsey, tiling, and symmetry-rich combinatorial search | `python -c "import clingo"` | `$HOME/math_tools/env/bin/clingo` + WSL Python | **`5.8.3`** | Valid 3-coloring of Petersen graph (10 vertices, 15 edges verified) | 28.6 ms | MIT |
| 7 | **`PARI/GP` + `cypari2`** | Number fields, Thue equations, elliptic curves, modular forms, class groups, `lindep` (PSLQ/LLL) | WSL via `subprocess` | `$HOME/math_tools/env/bin/gp` + `cypari2` | **PARI `2.17.4`** / **`cypari2 2.2.4`** | `lindep([1, Pi^2, zeta(2)])` → **`[0, -1, 6]~`**; `thue(x^3-2, 1)` → **`[[-1,-1], [1,0]]`** | 29.2 ms (`gp`) / 24.2 ms (`cypari2`) | GPL-2.0+ |
| 8 | **`nauty` (40+ graph tools)** | Exhaustive non-isomorphic graph generation (`geng`, `genbg`, `directg`, `gentreeg`, `gentourng`), canonical labeling (`labelg`, `dreadnaut`, `shortg`) | WSL via `subprocess` | `$HOME/math_tools/env/bin/{geng,genbg,directg,dreadnaut,labelg,...}` | **`2.9.3`** | `geng -t 8 -u`: **410** non-isomorphic triangle-free graphs on 8 vertices | 2.7 ms | Apache-2.0 |
| 9 | **`plantri` + `fullgen`** | Ultra-fast planar triangulations, 3-connected planar graphs, quadrangulations, fullerenes | WSL via `subprocess` | `$HOME/math_tools/bin/plantri` & `fullgen` | **`5.5`** | `plantri -u 8`: **14** non-isomorphic 3-connected planar triangulations on 8 vertices (OEIS A000109) | 1.0 ms | Apache-2.0 |
| 10 | **`GAP`** (`gap-core` + `gap-defaults`) | Computational group theory: automorphism groups, Schreier–Sims chains, character tables, SmallGroups/TransitiveGroups | WSL via `subprocess` | `$HOME/math_tools/env/bin/gap` | **`4.16.1`** | Octahedral group $O_h \cong S_4 \times C_2$: `Size = 48`, `NrConjugacyClasses = 10`, `StructureDescription = "C2 x S4"` | 1406 ms | GPL-2.0+ |
| 11 | **`Normaliz` + `PyNormaliz`** | Exact GMP rational polyhedra, V↔H conversion, Hilbert bases, Ehrhart polynomials, lattice volumes | WSL via `subprocess` | `$HOME/math_tools/env/bin/normaliz` + `PyNormaliz` | **`Normaliz 3.11.1`** / **`PyNormaliz 2.24`** | 3D hypercube $[-1,1]^3$: 6 inequalities → **8** exact vertices, Euclidean volume **8** | 25.7 ms | GPL-3.0+ |
| 12 | **`lrslib` + `cddlib` + `pycddlib`** | Reverse-search exact vertex/facet enumeration (`lrs`, `redund`, `lrsnash`) & double-description GMP polyhedra (`scdd_gmp`, `lcdd_gmp`, Windows `pycddlib`) | **`pycddlib 3.0.2`** (`import cdd`) | `$HOME/math_tools/env/bin/{lrs,redund,scdd_gmp,lcdd_gmp}` | **`lrslib 73.a`** / **`cddlib 0.94n`** / **`pycddlib 3.0.2`** | 3D hypercube $[-1,1]^3$: **8** exact GMP vertices across `pycddlib` (6.2 ms), `lrs`, and `scdd_gmp` (3.8 ms) | 6.2 ms (Win) / 3.8 ms (WSL) | GPL-2.0+ |
| 13 | **`Singular`** | Commutative algebra, Gröbner bases, primary decomposition, resolution of singularities, algebraic geometry | WSL via `subprocess` | `$HOME/math_tools/env/bin/Singular` | **`4.4.1.5`** (`44105`) | Lex GB of $\langle x^2 - y, x^3 - z \rangle$ in $\mathbb{Q}[x,y,z]$ → **`{y^3-z^2, x*z-y^2, x*y-z, x^2-y}`** | 1816 ms | GPL-2.0/3.0 |
| 14 | **`Vampire`** | World-champion CASC first-order & higher-order ATP (superposition + AVATAR + Z3/CaDiCaL), TPTP proofs feeding Lean 4 | WSL via `subprocess` | `$HOME/math_tools/bin/vampire` | **`5.1.2`** (linked Z3 + CaDiCaL 2.1.3) | Group lemma (left-id + left-inv $\Rightarrow$ right-inv) → **`SZS status Theorem`** | 33.6 ms | BSD-3-Clause |
| 15 | **`E Prover`** | World-class equational first-order ATP (superposition + AutoSchedule), complementary to Vampire | WSL via `subprocess` | `$HOME/math_tools/bin/eprover` | **`E 3.6.3 Singell`** | Group lemma (left-id + left-inv $\Rightarrow$ right-inv) → **`SZS status Theorem`** | 4.3 ms | GPL-2.0+ / LGPL |
| 16 | **`CaDiCaL` + `Kissat` + `lrat-check` + `drat-trim`** | Native C/C++ SAT solvers emitting certified **LRAT** & **DRAT** UNSAT proofs + independent proof checkers | `PySAT` (`Cadical195`) | `$HOME/math_tools/env/bin/cadical` + `$HOME/math_tools/bin/{kissat,lrat-check,drat-trim}` | **`CaDiCaL 3.1.1`** / **`Kissat 4.0.5`** / **`drat-trim v05.22.2023`** | `PHP(4,3)`: `cadical --lrat` → `lrat-check` **`VERIFIED`** (32 ms); `kissat` → `drat-trim` **`VERIFIED`** (92 ms) | 32.1 ms / 92.2 ms | MIT |

### 2B. Existing Core Mathematical & Formal Verification Stack (Live-Verified in Unified Inventory)

| # | Tool | Role | Windows Path / Pkg | WSL Path / Pkg | Verified Version | Live Smoke Test & Verified Output | Runtime | License |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- | ---: | :--- |
| E1 | **`Lean 4`** | **Tier-1 Proof Kernel** (0-`sorry` machine-checked proofs, `bv_decide`/LRAT) | `%USERPROFILE%\.elan\bin\lean.exe` | `$HOME/.elan/bin/lean` | **`4.33.1`** (`819816b2...`) | `theorem add_comm_smoke` compiled with 0 sorries, exit 0 | 296 ms (WSL) | Apache-2.0 |
| E2 | **`Macaulay2`** | Commutative algebra, algebraic geometry, cohomology, Gröbner bases (complements `Singular`) | WSL via `subprocess` | `/usr/bin/M2` | **`1.22`** | Lex GB of `ideal(x^2-y, x^3-z)` in `QQ[x,y,z]` → `{y^3-z^2, x*z-y^2, x*y-z, x^2-y}` (cross-verified with Singular!) | 1225 ms | GPL-2.0/3.0 |
| E3 | **`WolframScript`** | Symbolic integration, closed forms, special functions, exact algebraic simplification, `Resolve`/`CylindricalDecomposition` | `wolframscript.exe` (WinGet shim, Wolfram Engine 15.0) | Invoke Windows `.exe` from Windows | **`15.0`** | `Factor[x^6 - 1]` → `(-1+x)(1+x)(1-x+x^2)(1+x+x^2)` | 3373 ms | Proprietary (Free Wolfram Engine Dev) |
| E4 | **`Z3`** | SMT solver (`QF_LIA`, `QF_LRA`, `QF_NRA`, `QF_BV`, quantifiers) | `z3-solver 5.1.0.0` (Python) | `z3-solver 5.1.0` (WSL Python) + `/usr/bin/z3` (`4.8.12` CLI) | **`5.1.0`** (Py) / **`4.8.12`** (CLI) | $x^2 + y^2 < 2xy$ → **`unsat`** on both Windows & WSL | 241 ms (Win) / 22.7 ms (WSL CLI) | MIT |
| E5 | **Scientific Python Baseline** | Symbolic prototyping, arbitrary-precision fallback, numerical linear algebra/graphs | `sympy 1.14.0`, `mpmath 1.3.0`, `scipy 1.18.1`, `numpy 2.5.2`, `networkx 3.7` | Standard Python 3.12 ecosystem | Listed | Verified present on Windows CPython 3.12 | — | BSD |

### 2C. Tier A-1 Frontier Certified Math & Proof-Certificate Toolbox (20 / 20 Live Smoke Tests PASS)

Full verification log: kept in the private research workspace (summarised in the table below).

| # | Tool | Domain / Core Strength | Windows Path / Pkg | WSL Path / Pkg | Verified Version | Live Smoke Test & Verified Output | Runtime | License |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- | ---: | :--- |
| A1 | **`fpylll`** (+ `fplll`) | High-blocksize BKZ / LLL lattice reduction & enumeration in Python | WSL via `subprocess` | `$HOME/math_tools/env/bin/python` (`fplll 5.5.0`) | **`0.6.4`** | 40-dim q-ary ($q=10007$) BKZ-20: $\|b_0\|$ `10007.0 → 162.95` | 343.5 ms | GPL-2.0+ |
| A2 | **`flatter`** | Sub-quadratic precision-managed lattice reduction (26.5× faster than fplll on huge bases) | WSL via `subprocess` | `$HOME/math_tools/local/bin/flatter` | **`git-d2b8026`** | 40-dim q-ary reduced (`10007 → 189.45`); exact FLINT verified $U \in \mathrm{GL}_{40}(\mathbb{Z})$, $\det(U)=-1$ | 222.5 ms | LGPL-3.0 |
| A3 | **`msolve`** | Multi-threaded AVX2 C F4/FGLM Gröbner bases & exact dyadic real root isolation | WSL via `subprocess` | `$HOME/math_tools/local/bin/msolve` | **`0.11.0`** | Isolated both real roots of $(x^2-2, y-x)$ in exact dyadic boxes around $\pm\sqrt{2}$ (width $< 2^{-30}$) | 9.0 ms | GPL-2.0+ |
| A4 | **`GMP-ECM`** | Elliptic-curve integer factorization (`ecm`, 25–55 digit factors) | WSL via `subprocess` | `$HOME/math_tools/env/bin/ecm` | **`7.0.7`** | Factored $2^{67}-1 = 193707721 \times 761838257287$ (exact product verified) | 18.0 ms | GPL-3.0+ / LGPL-3.0+ |
| A5 | **`sdpa-multiprecision`** | Arbitrary-precision GMP/MPFR semidefinite programming (`.dat-s`) | `python -c "import sdpap"` | `$HOME/math_tools/env/bin/python` | **`0.2.3`** | 200-bit SDP $\min y_1$ s.t. $\bigl(\begin{smallmatrix}y_1&-1\\-1&2y_1\end{smallmatrix}\bigr)\succeq 0$: `pdOPT`, **40.69 digits**, gap `1.44e-41` | 7.0 ms (WSL) / 69.0 ms (Win) | GPL-2.0 |
| A6 | **`Sollya`** | Certified Remez minimax polynomial/rational approximation (`remez`, `fpminimax`, `infnorm`) | WSL via `subprocess` | `$HOME/math_tools/local/bin/sollya` | **`8.0`** | Deg-4 `remez(exp(x), [-1;1])` certified `infnorm` in `[5.4666759073e-04, 5.4666859366e-04]` | 28.8 ms | CeCILL-C |
| A7 | **`Gappa`** | Rigorous fixed/floating-point rounding & range error certification | WSL via `subprocess` | `$HOME/math_tools/local/bin/gappa` | **`1.8.3`** | Proved $x \in [1,2] \Rightarrow \|\operatorname{rnd}_{64}(x^2) - x^2\| \in [0, 2^{-52}]$ | 4.2 ms | GPL-3.0 / CeCILL |
| A8 | **`VeriPB`** | Rust pseudo-Boolean cutting-planes & dominance proof checker + kernel elaborator | WSL via `subprocess` | `$HOME/math_tools/bin/veripb` | **`3.0.2`** | `veripb --elaborate` on `PHP(4,3)` → **`s VERIFIED UNSAT`** (282 B kernel `.pbp`) | 2.4 ms | MIT / Apache-2.0 |
| A9 | **`CakePB`** | HOL4/CakeML formally verified machine-code PB & graph proof checker | WSL via `subprocess` | `$HOME/math_tools/bin/cake_pb` (+ 6 `cake_pb_*` graph checkers) | **`HOL4/CakeML-Nov2026`** | Checked elaborated `PHP(4,3)` → **`s VERIFIED UNSATISFIABLE`**; Glasgow Petersen → **`s VERIFIED BOUNDS 8 <= obj <= 8`** | 1.6 ms | BSD-style |
| A10 | **`RoundingSat`** | Native 0-1 cutting-planes CDCL solver with SoPlex LP & VeriPB proof logging | WSL via `subprocess` | `$HOME/math_tools/bin/roundingsat` | **`2` (`d4edbf7`+SoPlex)** | `PHP(4,3)` `.opb` `--proof-log` → **`s UNSATISFIABLE`** (272 B `.pbp`, verified by VeriPB + CakePB) | 4.6 ms | MIT |
| A11 | **`Exact`** | Incremental Python 0-1/integer PB cutting-planes solver (**air-gapped AGPL-3.0**) | WSL via `subprocess` | `$HOME/math_tools/env/bin/python` | **`2.2.1`** | `PHP(4,3)` → **`UNSAT`** (`hasSolution=False`) | 0.4 ms | **AGPL-3.0** |
| A12 | **`SMS` (`smsg` + `pysms`)** | SAT Modulo Symmetries: dynamic isomorphism-free graph/hypergraph CDCL search | WSL via `subprocess` | `$HOME/math_tools/bin/smsg` + `pysms` (`$HOME/math_tools/env`) | **`2024.11` (`0f53aae`)** | Triangle-free $n=6$: **38** non-isomorphic graphs (exact match with `nauty geng -t 6 -u`) | 71.4 ms | MIT |
| A13 | **`Glasgow Subgraph & Clique Solver`** | Bit-parallel max-clique & subgraph isomorphism with native VeriPB `--prove` certificates | WSL via `subprocess` | `$HOME/math_tools/bin/glasgow_{clique,subgraph,common_subgraph}_solver` | **`git-2e7c859`** | Petersen $\omega=2$ (`--prove` → VeriPB + CakePB `s VERIFIED BOUNDS 8 <= obj <= 8`); $C_5 \hookrightarrow \text{Petersen}$ `status = true` | 3.1 ms | MIT |
| A14 | **`BreakID`** | CNF symmetry detection & row-interchangeability symmetry breaking | WSL via `subprocess` | `$HOME/math_tools/bin/BreakID` (`breakid`) | **`3.1.3`** | `PHP(4,3)` CNF 22 → 63 clauses (24 vars); CaDiCaL verified `UNSATISFIABLE` | 5.5 ms | MIT |
| A15 | **`SBVA`** | Structured Bounded Variable Addition CNF preprocessor | WSL via `subprocess` | `$HOME/math_tools/bin/sbva` | **`git-master`** | `PHP(5,4)` (20v, 45c) → SBVA (24v, 41c); CaDiCaL verified `UNSATISFIABLE` | 2.9 ms | Open-source |
| A16 | **`CAQE`** | Rust QBF solver for alternating quantifier QDIMACS instances | WSL via `subprocess` | `$HOME/math_tools/bin/caqe` | **`4.0.1`** | $\forall x\exists y(x\leftrightarrow y)$ → SAT (`rc=10`); $\exists y\forall x(x\leftrightarrow y)$ → UNSAT (`rc=20`) | 5.9 ms | MIT |
| A17 | **`FriCAS`** | Symbolic CAS with `guessPRec`/`guessRec`/`guessADE` & Risch integration | WSL via `subprocess` | `$HOME/math_tools/bin/fricas` (`$HOME/math_tools/fricas`) | **`1.4.0`** | Catalan `guessPRec`/`guessRec` → `(-n-2)f(n+1)+(4n+2)f(n)=0, f(0)=1` | 209.5 ms | BSD-3-Clause |
| A18 | **`ore_algebra`** (`passagemath`) | D-finite recurrence guessing & Ore creative telescoping WZ rational certificates | WSL via `subprocess` | `$HOME/math_tools/venvs/ore/bin/python` | **`0.5` (`passagemath 10.8.17`)** | Catalan `guess` → `(-n-2)*Sn+4*n+2`; WZ on $\sum\binom{n}{k}^2=\binom{2n}{n}$ → telescoper `(n+1)*Sn-4*n-2` + exact rational cert | 1748.8 ms | GPL-2.0+ |
| A19 | **`nanoda_lib`** (`nanoda_bin`) | Zero-shared-code Rust external Lean 4 kernel auditor (`>= v0.4.32`) | WSL via `subprocess` | `$HOME/math_tools/bin/nanoda_bin` | **`0.4.33`** | Typechecked `lean4export 3.1.0` NDJSON theorem `idProp : (P:Prop)->P->P` (0 axioms, 0 errors) | 1.8 ms | Apache-2.0 |
| A20 | **`leancert`** Python SDK | Certified interval/Krawczyk/integral Lean 4 bridge & symbolic expression SDK | `python -c "import leancert"` | `$HOME/math_tools/env/bin/python` | **`2.3.0`** (`lean-runtime 4.33.0.1`) | `import leancert` + `exp(x)-x-1`, `Box({'x': Interval[0, 1]})` verified on both Win & WSL | 464.8 ms (WSL) / 0.09 ms (Win) | Apache-2.0 |

### 2D. Tier B Isolated Julia `1.12.7` Frontier CAP / SDP / Algebra Stack (17 / 17 Live Smoke Tests PASS)

Full installation log, peak-RSS audit and Colab burst recipes: kept in the private research workspace (summarised below).

| # | Env | Tool / Package | Domain / Core Strength | Invocation | Verified Version | Live Smoke Test & Verified Output | Runtime Peak RSS | License |
| :-: | :---: | :--- | :--- | :--- | :--- | :--- | ---: | :--- |
| B1 | `sdp` | **`ClusteredLowRankSolver.jl`** | Arbitrary-precision `BigFloat`/Arb primal-dual SDP + exact rational/number-field PSD projection (`exact_solution`) | `julia_sdp` | **`2.2.1`** | 256-bit SOS SDP for $x^4 - 2x^2 + 2 \ge t$: `t = 0.99999999...` (38+ digits) → `exact_solution(; FF=QQ)` returned `status=true, exact_obj = 1 :: Nemo.QQFieldElem` | 1,634 MB (suite) | MIT |
| B2 | `sdp` | **`SumOfSquares.jl` + `Hypatia.jl` + `JuMP.jl` + `DynamicPolynomials.jl`** | Polynomial SOS optimization, Gram matrix extraction, generic `BigFloat` interior-point cones | `julia_sdp` | **`SumOfSquares 0.7.6`** / **`Hypatia 0.11.1`** / **`JuMP 1.32.1`** | $x^4 - 2x^2 + 2 \ge \gamma$: `gamma = 0.9999999974`, Gram matrix `min_eig = +6.89e-10 > 0` | 1,634 MB (suite) | MIT / MPL-2.0 |
| B3 | `sdp` | **`TSSOS.jl`** | Term-sparsity & correlative-sparsity polynomial SOS hierarchies (`tssos`, `cs_tssos`) | `julia_sdp` | **`1.7.0`** (`#master`) | $x^4 + y^4 - 2x^2y^2 + 1 \ge 1$ (`optimizer=Hypatia.Optimizer`) → `optimum = 0.9999999921` | 1,634 MB (suite) | MIT |
| B4 | `sdp` | **`FlagSOS.jl`** | Razborov / Lasserre flag algebras for extremal graph & hypergraph density bounds | `julia_sdp` | **`0.2.0`** | Mantel's theorem ($K_3$-free edge density, level-4 Lasserre blocks `[5,4,4,2,2,1,1,1]`) + `Hypatia` → `bound = 0.5000000085` | 1,634 MB (suite) | MIT |
| B5 | `sdp` | **`Dualization.jl` + `SDPA.jl` + `SDPA_GMP_jll`** | Automatic conic dualization, Float64 SDPA, and GMP arbitrary-precision `sdpa_gmp` binary *(replaces Julia 1.12-incompatible `SDPAFamily v0.3.0`)* | `julia_sdp` | **`Dualization 0.7.7`** / **`SDPA 0.6.2`** / **`SDPA_GMP_jll 7.1.3+0`** | `Dualization(Hypatia)` `0.9999999988`; `SDPA.Optimizer` `1.0000001765`; `sdpa_gmp` `pdOPT`, `objValPrimal = -1.00000...` (31+ digits) | 318 MB (`sdpa_gmp`) | MIT / GPL-2.0+ (`sdpa_gmp`) |
| B6 | `cap` | **`Arblib.jl` + `ArbExtras.jl`** | FLINT Arb ball arithmetic in Julia + rigorous extrema (`maximum_enclosure`), `bounded_by`, and removable singularities (`fx_div_x`) | `julia_cap` | **`Arblib 1.8.1`** / **`ArbExtras 1.2.3`** (`#master`) | $\sin(x)/x$ across $x=0$: `fx_div_x(sin, [-1e-6,1e-6]) = [1.0 ± 1.01e-12]`; `maximum_enclosure(sinc, [-1,1]) = [1.0 ± 7.18e-16]`; `bounded_by(..., 1.0001) = true` | 1,431 MB (suite) | MIT (wrapper) / LGPL-3.0+ (FLINT) |
| B7 | `cap` | **`RadiiPolynomial.jl` + `IntervalArithmetic.jl`** | Infinite-dimensional Banach-space PDE/BVP CAP (`interval_of_existence`, Chebyshev/Fourier sequence spaces, IEEE 1788-2015 intervals) | `julia_cap` | **`RadiiPolynomial 0.13.1`** / **`IntervalArithmetic 1.0.15`** | Newton–Kantorovich certification of $\sqrt{2}$: `interval_of_existence` → `ok=true, I = [2.373e-9, 0.01]`; `Chebyshev(4)` $\ell^1$ norm = `2.875` | 1,431 MB (suite) | MIT |
| B8 | `cap` | **`BallArithmetic.jl`** | Directed-rounding BLAS (`ConsistentFPCSR=1`) certified eigenpairs & SVD (`verifyeigall`, `verifysvdall`) | `julia_cap` | **`0.4.2`** | 4×4 symmetric matrix `verifyeigall(Hermitian(A4))`: `spectrum_covered = true`, all 4 eigenvalues certified to radius $\le 2.22 \times 10^{-15}$ | 1,431 MB (suite) | MIT |
| B9 | `cap` | **`HomotopyContinuation.jl`** | Polyhedral homotopy polynomial system solver + Krawczyk Arb certification (`certify(F, res)`) | `julia_cap` | **`2.24.1`** | $x^2+y^2-1=0, x-y=0$: `nsolutions = 2`, `ndistinct_certified = 2`, `nreal_certified = 2` | 1,431 MB (suite) | MIT |
| B10 | `cap` | **`IntervalRootFinding.jl` + `IntervalOptimisation.jl`** | Rigorous interval Newton/Krawczyk root isolation and global branch-and-prune optimization | `julia_cap` | **`IntervalRootFinding 0.7.2`** / **`IntervalOptimisation 0.5.1`** | `roots(x^2-2, [0,2])` → `[Root([1.41421, 1.41422], :unique)]`; `minimise(x^4-2x^2+2, [-2,2])` → `[0.999996, 1.00001]` | 1,431 MB (suite) | MIT |
| B11 | `cap` | **`TaylorModels.jl` + `ApproxFun.jl` + `RigorousInvariantMeasures.jl`** | Rigorous polynomial Taylor models with remainder enclosures, Chebyshev/ultraspherical spectral ansatzes, and validated transfer-operator spectra | `julia_cap` | **`TaylorModels 0.10.2`** / **`ApproxFun 0.13.29`** / **`RigorousInvariantMeasures 0.4.1`** | Degree-6 `TaylorModel1` of $\sin(x)$ on $[-0.5,0.5]$ (rem `±1.54e-6`); `ApproxFun` $\int_{-1}^1 e^x dx = 2.3504023872876028$; `Ulam(16)` doubling map rigorous `16×16` stochastic transfer matrix | 1,431 MB (suite) | MIT |
| B12 | `oscar` | **`AlgebraicSolving.jl` (`msolve_jll`)** | Fast F4 Gröbner bases and exact dyadic rational real-root isolating boxes via `msolve v0.11.0` | `julia_oscar` | **`AlgebraicSolving 0.13.1`** (`msolve_jll 0.1100.0+0`) | $x^2-2=0, y-x=0$: 2 exact `QQFieldElem` isolating boxes of width $2^{-128}$ for $\pm(\sqrt{2},\sqrt{2})$ + exact GB `[x-y, y^2-2]` | 1,263 MB (suite) | GPL-2.0+ (`msolve`) |
| B13 | `oscar` | **`Hecke.jl` + `Nemo.jl`** *(modular local WSL subset; full `Oscar.jl` on Colab High-RAM)* | Algebraic number fields, maximal orders, class groups, lattices, FLINT 3 / Arb exact arithmetic | `julia_oscar` | **`Hecke 0.41.5`** / **`Nemo 0.58.0`** (`FLINT_jll 301.600.2+0`) | $\mathbb{Q}(\sqrt{-23})$: `discriminant = -23`, `class_group = Z/3`, **`h(K) = 3`**; `Nemo` factored $z^6-1$ into 4 irreducibles & 256-bit Arb $\zeta(3)$ (`±2.34e-77`) | 1,263 MB (suite) | BSD-2-Clause / LGPL-3.0+ (`FLINT`) |

---

## 3. Problem-Family → Breakthrough Tool Routing Matrix

| Mathematical Problem Family | Primary Discovery / Witness Engine | Exact / Rigorous Certificate Engine | Tier-1 Formalization / Cross-Check Path |
| :--- | :--- | :--- | :--- |
| **`teorth/optimizationproblems` WRs** (packing, analytic bounds, sharp constants, integral bounds) | `WolframScript 15.0` (symbolic ansatz) + `python-flint` (`arb`/`acb` ball arithmetic) | `python-flint` (`arb.integral`, rigorous ball enclosures) + `cvc5 1.5.0` (`QF_NRA`) + `Normaliz`/`lrslib` (polyhedral relaxation) | Export rational/dyadic certificate + interval witness → verify in `Lean 4.33.1` |
| **`lefttosolve` / `FormalConjectures` Lean 4 Proofs** | `Vampire 5.1.2` + `E Prover 3.6.3` (FO/HO lemma synthesis) + `cvc5 1.5.0` / `Z3 5.1.0` | `Vampire`/`E Prover` TSTP proofs; `CaDiCaL 3.1.1` LRAT proofs verified by `lrat-check` | Translate proof skeleton / LRAT certificate into `Lean 4.33.1` (`bv_decide`, `grind`, `omega`, `nlinarith`, Mathlib) |
| **Ramsey / Erdős / Extremal Graphs / Turán / Coloring** | `nauty 2.9.3` (`geng`, `genbg`, `directg`, `vcolg`), `plantri 5.5` (planar), `OR-Tools 9.15` CP-SAT, `clingo 5.8.3` | `CaDiCaL 3.1.1` (`--lrat`) + `lrat-check`; `Kissat 4.0.5` + `drat-trim`; `GAP 4.16.1` symmetry breaking | Symmetry-broken CNF → verified LRAT proof → `Lean 4.33.1` finite case proof |
| **Number Theory / Diophantine / Thue / Modular Forms / LLL** | `PARI/GP 2.17.4` (`gp`, `cypari2`: `lindep`, `thue`, `bnfinit`, `ellinit`, `mfinit`) + `python-flint` (`fmpz_mat.lll`, `fmpz_poly.factor`) | `gmpy2 2.3.2` (exact `mpz`/`mpq`, primality) + `python-flint` (`arb` rigorous enclosures) | Exact integer/rational certificates & modular obstructions → `Lean 4.33.1` (`decide`/`norm_num`/algebraic proof) |
| **Finite Group Theory / Automorphism Groups / Orbit Enumeration** | `GAP 4.16.1` (`SmallGroups`, `TransitiveGroups`, `CharacterTable`, `AutomorphismGroup`) + `nauty` (`dreadnaut`, `labelg`) | `GAP 4.16.1` Schreier–Sims exact chains & orbit-stabilizer counts | Explicit permutation generators + relations → `Lean 4.33.1` (`Equiv.Perm` / `Finset`) |
| **Polyhedral Combinatorics / Convex Hulls / Lattice Points / Ehrhart** | `Normaliz 3.11.1` (`PyNormaliz 2.24`), `lrslib 73.a` (`lrs`, `redund`), `cddlib 0.94n` (`scdd_gmp`), Windows `pycddlib 3.0.2` | Exact GMP rational V↔H duality, Hilbert bases, Farkas dual rays (zero floating-point error!) | Exact rational Farkas/vertex certificates → `Lean 4.33.1` (`linarith` / rational matrix check) |
| **Algebraic Geometry / Ideals / Nullstellensatz / Polynomial Systems** | `Singular 4.4.1.5` (`std`, `slimgb`, `primdecGTZ`) + `Macaulay2 1.22` (`gb`, `decompose`, `lift`) | Cross-verify Gröbner bases & Nullstellensatz cofactor certificates between `Singular` and `M2` (`1 = ∑ g_i f_i`) | Exact polynomial cofactor identity (`ring` / `poly` certificate) → `Lean 4.33.1` (`linear_combination` / `ring`) |
| **Exact Rational & Rigorous Interval Verification** | `python-flint 0.9.0` (`arb`, `acb`, `fmpq`, `fmpq_mat`) + `gmpy2 2.3.2` + `Arblib`/`ArbExtras` (`julia_cap`) | Ball arithmetic tracks exact error radius (`+/- rad`) automatically through every transcendental & quadrature step | Rational endpoint / Taylor remainder bounds → `Lean 4.33.1` |
| **Arbitrary-Precision SDP / SOS / Flag Algebras** | `TSSOS 1.7.0`, `SumOfSquares 0.7.6`, `FlagSOS 0.2.0` + `Hypatia 0.11.1` (`julia_sdp`) | `ClusteredLowRankSolver 2.2.1` 256-bit + `exact_solution(; FF=QQ)` or `SDPA_GMP_jll` / `sdpa-multiprecision` | Exact rational/QQ Gram matrix verified in zero-float `python-flint` / pure `Fraction` + `Lean 4.33.1` |
| **Validated Analysis, PDE/BVP, Spectral CAP & Certified Homotopy** | `ApproxFun 0.13.29`, `HomotopyContinuation 2.24.1` (`julia_cap`) | `RadiiPolynomial 0.13.1`, `BallArithmetic 0.4.2` (`verifyeigall`), `RigorousInvariantMeasures 0.4.1`, `TaylorModels 0.10.2`, `HomotopyContinuation.certify` | Independent FLINT Arb cross-check in `Arblib` + `ArbExtras` (`fx_div_x`, `maximum_enclosure`) + `python-flint` |
| **Exact Real-Root Isolation & Algebraic Number Fields** | `msolve 0.11.0`, `AlgebraicSolving 0.13.1`, `Hecke 0.41.5`, `Nemo 0.58.0` (`julia_oscar`) | Exact dyadic `QQFieldElem` boxes ($2^{-128}$) + Gröbner bases + class groups (burst full `Oscar.jl` to Colab High-RAM) | Dual check across `msolve` / `AlgebraicSolving` & `python-flint` / `Singular` / `M2` → `Lean 4.33.1` |

---

## 4. Exact Invocation Recipes (Copy-Paste Ready)

### 4.1 Windows Python (Zero-WSL, Native Speed)
```python
# 1. python-flint: 100-digit certified ball arithmetic + LLL + polynomial factoring
import flint
flint.ctx.dps = 105
z3 = flint.arb(3).zeta()                  # [1.2020569... +/- 3.81e-102]
fac = flint.fmpz_poly([-1, 0, 0, 0, 0, 0, 1]).factor()
L = flint.fmpz_mat([[1, 0, 1000003], [0, 1, 1000033], [0, 0, 1000037]]).lll()

# 2. gmpy2: exact rational & Mersenne primality
import gmpy2
assert gmpy2.is_prime((gmpy2.mpz(1) << 127) - 1)
exact = gmpy2.mpq(1, 3) + gmpy2.mpq(1, 6)

# 3. cvc5: QF_NRA nonlinear real arithmetic
import cvc5
from cvc5 import Kind
tm = cvc5.TermManager()
slv = cvc5.Solver(tm)
slv.setLogic("QF_NRA")
x, y = tm.mkConst(tm.getRealSort(), "x"), tm.mkConst(tm.getRealSort(), "y")
slv.assertFormula(tm.mkTerm(Kind.LT, tm.mkTerm(Kind.ADD, tm.mkTerm(Kind.MULT, x, x), tm.mkTerm(Kind.MULT, y, y)), tm.mkTerm(Kind.MULT, tm.mkReal(2), x, y)))
assert slv.checkSat().isUnsat()

# 4. PySAT (CaDiCaL 1.9.5 with proof logging)
from pysat.solvers import Cadical195
with Cadical195(bootstrap_with=[[1], [-1]], with_proof=True) as s:
    assert not s.solve()
    proof = s.get_proof()

# 5. OR-Tools CP-SAT
from ortools.sat.python import cp_model
model = cp_model.CpModel()
solver = cp_model.CpSolver()
solver.parameters.num_search_workers = 4

# 6. clingo (ASP)
import clingo
ctl = clingo.Control(["1"])
ctl.add("base", [], "a :- not b. b :- not a.")
ctl.ground([("base", [])])
ctl.solve()

# 7. pycddlib (exact GMP/rational polyhedra on Windows)
import cdd
mat = cdd.matrix_from_array([[1,-1,0,0],[1,1,0,0],[1,0,-1,0],[1,0,1,0],[1,0,0,-1],[1,0,0,1]], rep_type=cdd.RepType.INEQUALITY)
verts = cdd.copy_generators(cdd.polyhedron_from_matrix(mat))
```

### 4.2 WSL Isolated Toolbox (`$HOME/math_tools`)
Activate inside any WSL script with `source $HOME/math_tools/env.sh` (or call absolute paths directly):

```bash
# PARI/GP 2.17.4 (PSLQ/lindep + Thue solver)
$HOME/math_tools/env/bin/gp -q -f <<< '\p 50; print(lindep([1, Pi^2, zeta(2)])); print(thue(thueinit(x^3-2), 1)); quit;'

# WSL Python (cypari2, PyNormaliz, python-flint, gmpy2, cvc5, PySAT, OR-Tools, clingo, z3)
$HOME/math_tools/env/bin/python -c "import cypari2, PyNormaliz, flint, gmpy2, cvc5, pysat, ortools, clingo, z3; print('ALL OK')"

# nauty 2.9.3 (triangle-free graphs on 8 vertices; pipe to labelg/countg/pickg)
$HOME/math_tools/env/bin/geng -t 8 -u

# plantri 5.5 (3-connected planar triangulations on 8 vertices)
$HOME/math_tools/bin/plantri -u 8

# GAP 4.16.1 (batch script execution; always pass a .g script file with -q -b)
$HOME/math_tools/env/bin/gap -q -b my_group_script.g

# Normaliz 3.11.1 (exact GMP polyhedra / Hilbert bases / Ehrhart)
$HOME/math_tools/env/bin/normaliz cube3.in

# lrslib 73.a & cddlib 0.94n GMP (exact V<->H conversion)
$HOME/math_tools/env/bin/lrs < cube3.ine
$HOME/math_tools/env/bin/scdd_gmp cube3.ine

# Singular 4.4.1.5 (set short=0; for explicit ^ exponents)
$HOME/math_tools/env/bin/Singular -q <<< 'ring R=0,(x,y,z),lp; short=0; print(std(ideal(x^2-y, x^3-z))); quit;'

# Macaulay2 1.22 (cross-check Gröbner basis)
/usr/bin/M2 --silent --stop -e 'R=QQ[x,y,z,MonomialOrder=>Lex]; print toString flatten entries gens gb ideal(x^2-y, x^3-z); exit 0'

# Vampire 5.1.2 & E Prover 3.6.3 (TPTP FOF/THF automated theorem provers)
$HOME/math_tools/bin/vampire --time_limit 30 problem.p
$HOME/math_tools/bin/eprover --auto --tstp-format --cpu-limit=30 problem.p

# CaDiCaL 3.1.1 -> LRAT proof -> lrat-check (certified UNSAT!)
$HOME/math_tools/env/bin/cadical --lrat --no-binary problem.cnf proof.lrat
$HOME/math_tools/bin/lrat-check problem.cnf proof.lrat

# Kissat 4.0.5 -> DRAT proof -> drat-trim (certified UNSAT!)
$HOME/math_tools/bin/kissat --no-binary problem.cnf proof.drat
$HOME/math_tools/bin/drat-trim problem.cnf proof.drat

# --- Tier A-1 Frontier Tools (after `source $HOME/math_tools/env.sh`) ---

# flatter (sub-quadratic lattice reduction) + fpylll BKZ
flatter lat40.txt lat40_red.txt
$HOME/math_tools/env/bin/python -c "import fpylll; print(fpylll.__version__)"

# msolve 0.11.0 (exact dyadic real root isolation)
msolve -t 2 -f system.ms -o roots.ms

# GMP-ECM 7.0.7 (elliptic-curve factoring; exit code bitmask signals factor found)
echo 147573952589676412927 | ecm -c 30 10000

# Sollya 8.0 (certified Remez minimax + infnorm) & Gappa 1.8.3 (rounding bounds)
sollya <<< 'prec=165!; p=remez(exp(x),4,[-1;1]); print(infnorm(p-exp(x),[-1;1])); quit;'
gappa <<< '@rnd = float<ieee_64,ne>; y rnd= x*x; { x in [1,2] -> |y - x*x| in ? }'

# RoundingSat (requires full OPB header `* #variable= V #constraint= C #equal= E intsize= I` with --proof-log)
# -> VeriPB 3.0.2 --elaborate -> HOL4/CakeML CakePB!
roundingsat --proof-log=out php43.opb
veripb --elaborate out.elab.pbp php43.opb out.pbp
cake_pb php43.opb out.elab.pbp

# Glasgow Clique Solver (--prove -> VeriPB -> CakePB) & Subgraph Solver
glasgow_clique_solver --format dimacs --prove pet_proof petersen.dimacs
veripb --elaborate pet_proof.elab.pbp pet_proof.opb pet_proof.pbp
cake_pb pet_proof.opb pet_proof.elab.pbp

# SAT Modulo Symmetries (SMS: smsg + pysms), BreakID 3.1.3, SBVA, CAQE 4.0.1
$HOME/math_tools/env/bin/python -m pysms.graph_builder -v 6 --Ck-free 3 -a --hide-graphs
BreakID php43.cnf php43_sym.cnf
sbva -i php54.cnf -o php54_sbva.cnf
caqe problem.qdimacs

# FriCAS 1.4.0 (Catalan guessPRec / guessRec) & ore_algebra (passagemath WZ creative telescoping)
fricas -nosman <<< 'guessPRec([1,1,2,5,14,42,132])
)quit'
$HOME/math_tools/venvs/ore/bin/python -c "import ore_algebra; from ore_algebra import OreAlgebra, guess; from sage.rings.integer_ring import ZZ; print(guess([1,1,2,5,14,42,132,429,1430], OreAlgebra(ZZ['n'],'Sn')))"

# nanoda_lib 0.4.33 (independent Rust Lean 4 kernel typechecker on lean4export NDJSON)
nanoda_bin config.json < export.ndjson
```

### 4.3 WSL Isolated Julia `1.12.7` Tier B Stack (`$HOME/math_tools/julia_tier_b.sh`)
Always source the air-gapped wrapper (enforces `JULIA_DEPOT_PATH=$HOME/math_tools/julia_depot`, `--startup-file=no`, `--threads=1`, `--heap-size-hint=1200M`):

```bash
source $HOME/math_tools/julia_tier_b.sh
julia_sdp   my_sos_or_flagsos_script.jl     # ClusteredLowRankSolver, SumOfSquares, TSSOS, FlagSOS, Hypatia, SDPA_GMP_jll
julia_cap   my_cap_or_spectral_script.jl    # Arblib, ArbExtras, RadiiPolynomial, BallArithmetic, HomotopyContinuation, TaylorModels, ApproxFun
julia_oscar my_msolve_or_hecke_script.jl    # AlgebraicSolving (msolve 0.11.0), Hecke, Nemo (FLINT 3)
```

---

## 5. Clean-Room, IP Firewall, Resource & Epistemic Rules

### 5.1 License Air-Gap (Copyleft / Proprietary Tools)
- **NEVER** import, link, vendor, or copy code from **AGPL / GPL / LGPL / CeCILL / proprietary** tools (`Exact` [AGPL-3.0], `PARI/GP`, `cypari2`, `GAP`, `Normaliz`, `PyNormaliz`, `lrslib`, `cddlib`, `pycddlib`, `Singular`, `Macaulay2`, `E Prover`, `FLINT`/`python-flint`/`FLINT_jll`, `gmpy2`, `fpylll`/`fplll`, `flatter`, `msolve`/`msolve_jll`/`AlgebraicSolving`, `GMP-ECM`, `sdpa-multiprecision`/`SDPA_GMP_jll`, `Sollya`, `Gappa`, `ore_algebra`/`passagemath`, `WolframScript`) into permissively licensed or closed-source software you intend to redistribute.
- **Authorized Use:** These tools operate exclusively as **offline mathematical research, discovery, external cross-checking, and proof-certificate generation engines** for open mathematical conjectures, academic problem sets, and Lean 4 formalizations. Only problem files and certificates cross the boundary.
- **Permissive-Licensed Engines (MIT / BSD / Apache-2.0 / MPL-2.0):** `Lean 4`, `leancert`, `nanoda_lib`, `VeriPB`, `CakePB`, `RoundingSat`, `SMS`, `Glasgow Solver`, `BreakID`, `CAQE`, `FriCAS`, `cvc5`, `Z3`, `Vampire`, `CaDiCaL`, `Kissat`, `PySAT`, `drat-trim`/`lrat-check`, `OR-Tools`, `clingo`, `nauty`, `plantri`, plus the Tier B Julia MIT/BSD/MPL packages (`ClusteredLowRankSolver`, `SumOfSquares`, `Hypatia`, `TSSOS`, `FlagSOS`, `RadiiPolynomial`, `BallArithmetic`, `HomotopyContinuation`, `TaylorModels`, `ApproxFun`, `RigorousInvariantMeasures`, `Hecke`), still installed in the isolated user-space root `$HOME/math_tools` (including `$HOME/math_tools/julia_depot`).
### 5.2 Epistemic 4-Tier Discipline (`MATH-INV-01`)
- **Tier 1 (Certified General Proof):** Only Lean 4 (`4.33.1`) proofs with `0 sorry`s and verbatim formal statements qualify.
- **Tier 2 (Certified Structural Lemma / Finite Instance):** Machine-checked LRAT/DRAT proofs (`lrat-check` / `drat-trim`), rigorous Arb ball enclosures (`python-flint`), exact GMP polyhedral/Farkas certificates (`Normaliz`/`lrs`/`scdd_gmp`), exact algebraic cofactor identities (`Singular`/`M2`), or verified TSTP proofs (`Vampire`/`E Prover`) before Lean import.
- **Tier 3 (Feasible Candidate / Empirical Search):** Any unfinished heuristic search, non-zero residual optimization candidate, or unverified conjecture ansatz. Never present Tier-3 output as a proof.
- **Tier 4 (Rejected / Vacuous):** Forbidden per `MATH-INV-02`.

### 5.3 WSL Safety & Resource Guardrails
- **RAM Budget:** Keep every WSL math job strictly bounded (`<= 2 GB` RAM per job; use `--memory_limit 2000` on Vampire, `--memory-limit=2048` on E Prover, `--num_search_workers 1..4` on OR-Tools, `allocatemem` bounds on PARI/GP).
- **Zero `sudo` & Zero Forbidden Mutations:** Never modify system Python environments, existing Lean `.lake` caches of other projects, Docker, or any repository the job was not explicitly authorized to touch.
- **WSL Resuscitation Rule:** Never issue `wsl --shutdown` (other agents and jobs may share the VM).
