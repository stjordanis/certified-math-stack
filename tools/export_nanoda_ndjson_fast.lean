/-
Copyright (c) 2026 Stylianos Iordanis, National Technical University of Athens (NTUA).
Released under Apache-2.0 license as described in the file LICENSE.

Fast DAG-memoized, guillemet-safe Lean 4.33.1 -> Rust nanoda_bin v0.4.33 NDJSON exporter.
Streams Lean export format v3.1.0 with Std.HashMap memoization on Name, Level, and Expr
plus full support for guillemet-quoted namespaces (e.g. Arxiv.«2408.13346»).

Usage:
  lake env lean --run tools/export_nanoda_ndjson_fast.lean <Module> <OutPath> <Decl1> [Decl2 ...]
-/
import Lean

open Lean

namespace NanodaExport

inductive NameKey where
  | str (pre : Nat) (s : String)
  | num (pre : Nat) (i : Nat)
  deriving BEq, Hashable

inductive LevelKey where
  | succ (u : Nat)
  | max (u v : Nat)
  | imax (u v : Nat)
  | param (n : Nat)
  deriving BEq, Hashable

inductive ExprKey where
  | bvar (i : Nat)
  | sort (u : Nat)
  | const (n : Nat) (us : List Nat)
  | app (f a : Nat)
  | lam (n t b : Nat) (bi : UInt8)
  | forallE (n t b : Nat) (bi : UInt8)
  | letE (n t v b : Nat) (nondep : Bool)
  | natVal (s : String)
  | strVal (s : String)
  | proj (typeName idx struct : Nat)
  deriving BEq, Hashable

structure State where
  nameMap : Std.HashMap NameKey Nat := {}
  nameMemo : Std.HashMap Name Nat := {}
  nextName : Nat := 1
  levelMap : Std.HashMap LevelKey Nat := {}
  levelMemo : Std.HashMap Level Nat := {}
  nextLevel : Nat := 1
  exprMap : Std.HashMap ExprKey Nat := {}
  exprMemo : Std.HashMap Expr Nat := {}
  nextExpr : Nat := 0
  visited : Std.HashSet Name := {}
  inProgress : Std.HashSet Name := {}
  out : IO.FS.Handle
  env : Environment
  recMap : Std.HashMap Name (Array RecursorVal) := {}
  declCount : Nat := 0

abbrev M := StateRefT State IO

def escapeJson (s : String) : String := Id.run do
  let mut res := ""
  for c in s.toList do
    match c with
    | '"' => res := res ++ "\\\""
    | '\\' => res := res ++ "\\\\"
    | '\n' => res := res ++ "\\n"
    | '\r' => res := res ++ "\\r"
    | '\t' => res := res ++ "\\t"
    | _ =>
      let n := c.toNat
      if n < 0x20 then
        let hex := "0123456789abcdef".toList
        let hi := hex.getD (n / 16) '0'
        let lo := hex.getD (n % 16) '0'
        res := res ++ s!"\\u00{hi}{lo}"
      else
        res := res.push c
  return res

def emitLine (line : String) : M Unit := do
  let st ← get
  st.out.putStrLn line

def natListJson (xs : List Nat) : String :=
  "[" ++ String.intercalate "," (xs.map toString) ++ "]"

def binderInfoCode : BinderInfo → UInt8
  | .default => 0
  | .implicit => 1
  | .strictImplicit => 2
  | .instImplicit => 3

def binderInfoJson : BinderInfo → String
  | .default => "\"default\""
  | .implicit => "\"implicit\""
  | .strictImplicit => "\"strictImplicit\""
  | .instImplicit => "\"instImplicit\""

partial def exportName (n : Name) : M Nat := do
  match n with
  | .anonymous => return 0
  | _ =>
    let st0 ← get
    if let some id := st0.nameMemo[n]? then
      return id
    let id ← match n with
      | .anonymous => pure 0
      | .str pre s =>
        let preId ← exportName pre
        let key := NameKey.str preId s
        let st ← get
        if let some id := st.nameMap[key]? then
          pure id
        else
          let id := st.nextName
          modify fun st => { st with nameMap := st.nameMap.insert key id, nextName := id + 1 }
          emitLine s!"\{\"in\":{id},\"str\":\{\"pre\":{preId},\"str\":\"{escapeJson s}\"}}"
          pure id
      | .num pre i =>
        let preId ← exportName pre
        let key := NameKey.num preId i
        let st ← get
        if let some id := st.nameMap[key]? then
          pure id
        else
          let id := st.nextName
          modify fun st => { st with nameMap := st.nameMap.insert key id, nextName := id + 1 }
          emitLine s!"\{\"in\":{id},\"num\":\{\"pre\":{preId},\"i\":{i}}}"
          pure id
    modify fun st => { st with nameMemo := st.nameMemo.insert n id }
    return id

partial def exportLevel (u : Level) : M Nat := do
  match u with
  | .zero => return 0
  | _ =>
    let st0 ← get
    if let some id := st0.levelMemo[u]? then
      return id
    let id ← match u with
      | .zero => pure 0
      | .succ v =>
        let vId ← exportLevel v
        let key := LevelKey.succ vId
        let st ← get
        if let some id := st.levelMap[key]? then pure id
        else
          let id := st.nextLevel
          modify fun s => { s with levelMap := s.levelMap.insert key id, nextLevel := id + 1 }
          emitLine s!"\{\"il\":{id},\"succ\":{vId}}"
          pure id
      | .max v w =>
        let vId ← exportLevel v
        let wId ← exportLevel w
        let key := LevelKey.max vId wId
        let st ← get
        if let some id := st.levelMap[key]? then pure id
        else
          let id := st.nextLevel
          modify fun s => { s with levelMap := s.levelMap.insert key id, nextLevel := id + 1 }
          emitLine s!"\{\"il\":{id},\"max\":[{vId},{wId}]}"
          pure id
      | .imax v w =>
        let vId ← exportLevel v
        let wId ← exportLevel w
        let key := LevelKey.imax vId wId
        let st ← get
        if let some id := st.levelMap[key]? then pure id
        else
          let id := st.nextLevel
          modify fun s => { s with levelMap := s.levelMap.insert key id, nextLevel := id + 1 }
          emitLine s!"\{\"il\":{id},\"imax\":[{vId},{wId}]}"
          pure id
      | .param n =>
        let nId ← exportName n
        let key := LevelKey.param nId
        let st ← get
        if let some id := st.levelMap[key]? then pure id
        else
          let id := st.nextLevel
          modify fun s => { s with levelMap := s.levelMap.insert key id, nextLevel := id + 1 }
          emitLine s!"\{\"il\":{id},\"param\":{nId}}"
          pure id
      | .mvar _ => throw <| IO.userError "Unexpected level mvar in kernel term"
    modify fun s => { s with levelMemo := s.levelMemo.insert u id }
    return id

partial def exportExpr (e : Expr) : M Nat := do
  let st0 ← get
  if let some id := st0.exprMemo[e]? then
    return id
  let id ← match e with
    | .mdata _ inner => exportExpr inner
    | .bvar idx =>
      let key := ExprKey.bvar idx
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"bvar\":{idx}}"
        pure id
    | .sort u =>
      let uId ← exportLevel u
      let key := ExprKey.sort uId
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"sort\":{uId}}"
        pure id
    | .const n us =>
      let nId ← exportName n
      let uIds ← us.mapM exportLevel
      let key := ExprKey.const nId uIds
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"const\":\{\"name\":{nId},\"us\":{natListJson uIds}}}"
        pure id
    | .app fn arg =>
      let fnId ← exportExpr fn
      let argId ← exportExpr arg
      let key := ExprKey.app fnId argId
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"app\":\{\"fn\":{fnId},\"arg\":{argId}}}"
        pure id
    | .lam n ty body bi =>
      let nId ← exportName n
      let tyId ← exportExpr ty
      let bodyId ← exportExpr body
      let key := ExprKey.lam nId tyId bodyId (binderInfoCode bi)
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"lam\":\{\"name\":{nId},\"type\":{tyId},\"body\":{bodyId},\"binderInfo\":{binderInfoJson bi}}}"
        pure id
    | .forallE n ty body bi =>
      let nId ← exportName n
      let tyId ← exportExpr ty
      let bodyId ← exportExpr body
      let key := ExprKey.forallE nId tyId bodyId (binderInfoCode bi)
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"forallE\":\{\"name\":{nId},\"type\":{tyId},\"body\":{bodyId},\"binderInfo\":{binderInfoJson bi}}}"
        pure id
    | .letE n ty val body nondep =>
      let nId ← exportName n
      let tyId ← exportExpr ty
      let valId ← exportExpr val
      let bodyId ← exportExpr body
      let key := ExprKey.letE nId tyId valId bodyId nondep
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        let ndStr := if nondep then "true" else "false"
        emitLine s!"\{\"ie\":{id},\"letE\":\{\"name\":{nId},\"type\":{tyId},\"value\":{valId},\"body\":{bodyId},\"nondep\":{ndStr}}}"
        pure id
    | .lit (.natVal n) =>
      let s := toString n
      let key := ExprKey.natVal s
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"natVal\":\"{s}\"}"
        pure id
    | .lit (.strVal s) =>
      let key := ExprKey.strVal s
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"strVal\":\"{escapeJson s}\"}"
        pure id
    | .proj typeName idx struct =>
      let tnId ← exportName typeName
      let stId ← exportExpr struct
      let key := ExprKey.proj tnId idx stId
      let st ← get
      if let some id := st.exprMap[key]? then pure id
      else
        let id := st.nextExpr
        modify fun s => { s with exprMap := s.exprMap.insert key id, nextExpr := id + 1 }
        emitLine s!"\{\"ie\":{id},\"proj\":\{\"typeName\":{tnId},\"idx\":{idx},\"struct\":{stId}}}"
        pure id
    | .fvar _ | .mvar _ => throw <| IO.userError "Unexpected fvar/mvar in kernel term"
  modify fun s => { s with exprMemo := s.exprMemo.insert e id }
  return id

partial def collectDepsAux (e : Expr) (seen : Std.HashSet Expr) (acc : Std.HashSet Name) :
    Std.HashSet Expr × Std.HashSet Name :=
  if seen.contains e then (seen, acc)
  else
    let seen := seen.insert e
    match e with
    | .mdata _ inner => collectDepsAux inner seen acc
    | .const n _ => (seen, acc.insert n)
    | .app f a =>
      let (seen, acc) := collectDepsAux f seen acc
      collectDepsAux a seen acc
    | .lam _ t b _ =>
      let (seen, acc) := collectDepsAux t seen acc
      collectDepsAux b seen acc
    | .forallE _ t b _ =>
      let (seen, acc) := collectDepsAux t seen acc
      collectDepsAux b seen acc
    | .letE _ t v b _ =>
      let (seen, acc) := collectDepsAux t seen acc
      let (seen, acc) := collectDepsAux v seen acc
      collectDepsAux b seen acc
    | .proj tn _ s => collectDepsAux s seen (acc.insert tn)
    | .lit (.natVal _) => (seen, acc.insert ``Nat)
    | .lit (.strVal _) => (seen, (((acc.insert ``String).insert ``String.ofList).insert ``Char.ofNat))
    | _ => (seen, acc)

def collectExprConsts (e : Expr) (acc : Std.HashSet Name) : Std.HashSet Name :=
  (collectDepsAux e {} acc).2

def hintsJson : ReducibilityHints → String
  | .opaque => "\"opaque\""
  | .abbrev => "\"abbrev\""
  | .regular h => s!"\{\"regular\":{h}}"

def safetyJson : DefinitionSafety → String
  | .safe => "\"safe\""
  | .unsafe => "\"unsafe\""
  | .partial => "\"partial\""

def quotKindJson : QuotKind → String
  | .type => "\"type\""
  | .ctor => "\"ctor\""
  | .lift => "\"lift\""
  | .ind => "\"ind\""

def boolJson (b : Bool) : String := if b then "true" else "false"

partial def visitConst (n : Name) : M Unit := do
  let st ← get
  if st.visited.contains n || st.inProgress.contains n then return
  let some cinfo := st.env.find? n
    | throw <| IO.userError s!"Constant not found in environment: {n}"
  match cinfo with
  | .inductInfo iv => visitIndBlock iv.all
  | .ctorInfo cv =>
    let some (.inductInfo iv) := st.env.find? cv.induct
      | throw <| IO.userError s!"Inductive {cv.induct} not found"
    visitIndBlock iv.all
  | .recInfo rv => visitIndBlock rv.all
  | .quotInfo _ =>
    visitConst ``Eq
    for qn in [``Quot, ``Quot.mk, ``Quot.lift, ``Quot.ind] do
      let st2 ← get
      if !st2.visited.contains qn then
        let some (.quotInfo qv) := st2.env.find? qn
          | throw <| IO.userError s!"Quot constant {qn} missing"
        modify fun s => { s with inProgress := s.inProgress.insert qn }
        let deps := collectExprConsts qv.type {}
        for d in deps do
          if d != qn then visitConst d
        let nId ← exportName qv.name
        let lpIds ← qv.levelParams.mapM exportName
        let tyId ← exportExpr qv.type
        emitLine s!"\{\"quot\":\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"kind\":{quotKindJson qv.kind}}}"
        modify fun s => { s with visited := s.visited.insert qn, inProgress := s.inProgress.erase qn, declCount := s.declCount + 1 }
  | .axiomInfo av =>
    modify fun s => { s with inProgress := s.inProgress.insert n }
    let deps := collectExprConsts av.type {}
    for d in deps do visitConst d
    let nId ← exportName av.name
    let lpIds ← av.levelParams.mapM exportName
    let tyId ← exportExpr av.type
    emitLine s!"\{\"axiom\":\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"isUnsafe\":{boolJson av.isUnsafe}}}"
    modify fun s => { s with visited := s.visited.insert n, inProgress := s.inProgress.erase n, declCount := s.declCount + 1 }
  | .defnInfo dv =>
    modify fun s => { s with inProgress := s.inProgress.insert n }
    let deps := collectExprConsts dv.value (collectExprConsts dv.type {})
    for d in deps do visitConst d
    let nId ← exportName dv.name
    let lpIds ← dv.levelParams.mapM exportName
    let tyId ← exportExpr dv.type
    let valId ← exportExpr dv.value
    emitLine s!"\{\"def\":\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"value\":{valId},\"hints\":{hintsJson dv.hints},\"safety\":{safetyJson dv.safety}}}"
    modify fun s => { s with visited := s.visited.insert n, inProgress := s.inProgress.erase n, declCount := s.declCount + 1 }
  | .thmInfo tv =>
    modify fun s => { s with inProgress := s.inProgress.insert n }
    let deps := collectExprConsts tv.value (collectExprConsts tv.type {})
    for d in deps do visitConst d
    let nId ← exportName tv.name
    let lpIds ← tv.levelParams.mapM exportName
    let tyId ← exportExpr tv.type
    let valId ← exportExpr tv.value
    emitLine s!"\{\"thm\":\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"value\":{valId}}}"
    modify fun s => { s with visited := s.visited.insert n, inProgress := s.inProgress.erase n, declCount := s.declCount + 1 }
  | .opaqueInfo ov =>
    modify fun s => { s with inProgress := s.inProgress.insert n }
    let deps := collectExprConsts ov.value (collectExprConsts ov.type {})
    for d in deps do visitConst d
    let nId ← exportName ov.name
    let lpIds ← ov.levelParams.mapM exportName
    let tyId ← exportExpr ov.type
    let valId ← exportExpr ov.value
    emitLine s!"\{\"opaque\":\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"value\":{valId},\"isUnsafe\":{boolJson ov.isUnsafe}}}"
    modify fun s => { s with visited := s.visited.insert n, inProgress := s.inProgress.erase n, declCount := s.declCount + 1 }

where
  visitIndBlock (allNames : List Name) : M Unit := do
    let st ← get
    let head := allNames.head!
    if st.visited.contains head || st.inProgress.contains head then return
    let mut indVals : Array InductiveVal := #[]
    let mut ctorVals : Array ConstructorVal := #[]
    let mut blockNames : Std.HashSet Name := {}
    for iname in allNames do
      let some (.inductInfo iv) := st.env.find? iname
        | throw <| IO.userError s!"Inductive {iname} missing"
      indVals := indVals.push iv
      blockNames := blockNames.insert iname
      for cname in iv.ctors do
        let some (.ctorInfo cv) := st.env.find? cname
          | throw <| IO.userError s!"Constructor {cname} missing"
        ctorVals := ctorVals.push cv
        blockNames := blockNames.insert cname
    let recVals := st.recMap.getD head #[]
    for rv in recVals do
      blockNames := blockNames.insert rv.name
    for bn in blockNames do
      modify fun s => { s with inProgress := s.inProgress.insert bn }
    let mut deps : Std.HashSet Name := {}
    for iv in indVals do
      deps := collectExprConsts iv.type deps
    for cv in ctorVals do
      deps := collectExprConsts cv.type deps
    for rv in recVals do
      deps := collectExprConsts rv.type deps
      for rule in rv.rules do
        deps := collectExprConsts rule.rhs deps
    for d in deps do
      if !blockNames.contains d then
        visitConst d
    let mut typesJson : Array String := #[]
    for iv in indVals do
      let nId ← exportName iv.name
      let lpIds ← iv.levelParams.mapM exportName
      let tyId ← exportExpr iv.type
      let allIds ← iv.all.mapM exportName
      let ctorIds ← iv.ctors.mapM exportName
      let j := s!"\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"numParams\":{iv.numParams},\"numIndices\":{iv.numIndices},\"all\":{natListJson allIds},\"ctors\":{natListJson ctorIds},\"numNested\":{iv.numNested},\"isRec\":{boolJson iv.isRec},\"isUnsafe\":{boolJson iv.isUnsafe},\"isReflexive\":{boolJson iv.isReflexive}}"
      typesJson := typesJson.push j
    let mut ctorsJson : Array String := #[]
    for cv in ctorVals do
      let nId ← exportName cv.name
      let lpIds ← cv.levelParams.mapM exportName
      let tyId ← exportExpr cv.type
      let indId ← exportName cv.induct
      let j := s!"\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"induct\":{indId},\"cidx\":{cv.cidx},\"numParams\":{cv.numParams},\"numFields\":{cv.numFields},\"isUnsafe\":{boolJson cv.isUnsafe}}"
      ctorsJson := ctorsJson.push j
    let mut recsJson : Array String := #[]
    for rv in recVals do
      let nId ← exportName rv.name
      let lpIds ← rv.levelParams.mapM exportName
      let tyId ← exportExpr rv.type
      let allIds ← rv.all.mapM exportName
      let mut rulesJson : Array String := #[]
      for rule in rv.rules do
        let cId ← exportName rule.ctor
        let rhsId ← exportExpr rule.rhs
        rulesJson := rulesJson.push s!"\{\"ctor\":{cId},\"nfields\":{rule.nfields},\"rhs\":{rhsId}}"
      let rulesStr := "[" ++ String.intercalate "," rulesJson.toList ++ "]"
      let j := s!"\{\"name\":{nId},\"levelParams\":{natListJson lpIds},\"type\":{tyId},\"all\":{natListJson allIds},\"numParams\":{rv.numParams},\"numIndices\":{rv.numIndices},\"numMotives\":{rv.numMotives},\"numMinors\":{rv.numMinors},\"rules\":{rulesStr},\"k\":{boolJson rv.k},\"isUnsafe\":{boolJson rv.isUnsafe}}"
      recsJson := recsJson.push j
    let typesStr := "[" ++ String.intercalate "," typesJson.toList ++ "]"
    let ctorsStr := "[" ++ String.intercalate "," ctorsJson.toList ++ "]"
    let recsStr := "[" ++ String.intercalate "," recsJson.toList ++ "]"
    emitLine s!"\{\"inductive\":\{\"types\":{typesStr},\"ctors\":{ctorsStr},\"recs\":{recsStr}}}"
    for bn in blockNames do
      modify fun s => { s with visited := s.visited.insert bn, inProgress := s.inProgress.erase bn }
    modify fun s => { s with declCount := s.declCount + indVals.size + ctorVals.size + recVals.size }

def buildRecMap (env : Environment) : Std.HashMap Name (Array RecursorVal) := Id.run do
  let mut m : Std.HashMap Name (Array RecursorVal) := {}
  for (_, cinfo) in env.constants.map₁ do
    if let .recInfo rv := cinfo then
      if let some hd := rv.all.head? then
        let arr := m.getD hd #[]
        m := m.insert hd (arr.push rv)
  return m

def parseName (s : String) : Name := Id.run do
  let mut acc := Name.anonymous
  let mut cur := ""
  let mut inGuillemet := false
  for c in s.toList do
    if c == '«' then
      inGuillemet := true
    else if c == '»' then
      inGuillemet := false
    else if c == '.' && !inGuillemet then
      acc := acc.str cur
      cur := ""
    else
      cur := cur.push c
  if !cur.isEmpty then
    acc := acc.str cur
  return acc

end NanodaExport

def main (args : List String) : IO Unit := do
  match args with
  | modStr :: outPath :: decls =>
    if decls.isEmpty then
      throw <| IO.userError "Usage: export_nanoda_ndjson_fast.lean <Module> <OutPath> <Decl1> [Decl2 ...]"
    Lean.initSearchPath (← Lean.findSysroot)
    let modName := NanodaExport.parseName modStr
    let env ← Lean.importModules #[{ module := modName }] {}
    let recMap := NanodaExport.buildRecMap env
    let handle ← IO.FS.Handle.mk outPath .write
    handle.putStrLn "{\"meta\":{\"format\":{\"version\":\"3.1.0\"},\"lean\":{\"version\":\"4.33.1\",\"githash\":\"\"},\"exporter\":{\"name\":\"lean4export\",\"version\":\"3.1.0\"}}}"
    let initState : NanodaExport.State := { out := handle, env := env, recMap := recMap }
    let (_, finalState) ← (do
      for d in decls do
        NanodaExport.visitConst (NanodaExport.parseName d)
    ).run initState
    handle.flush
    IO.println s!"EXPORT_OK decls={finalState.declCount} names={finalState.nextName} levels={finalState.nextLevel} exprs={finalState.nextExpr}"
  | _ =>
    throw <| IO.userError "Usage: export_nanoda_ndjson_fast.lean <Module> <OutPath> <Decl1> [Decl2 ...]"
