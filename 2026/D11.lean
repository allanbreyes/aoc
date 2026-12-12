import Std.Data.HashMap

namespace D11

def key : String := "11"

abbrev Range := Int × Int
abbrev Cond := String × Int
abbrev Op := Bool × Int × Option Cond

def negInf : Int := -100000000000000000000000000000
def posInf : Int := 100000000000000000000000000000

def parseOp (line : String) : Op :=
  match line.splitOn " " with
  | ["acc", "=", "acc", "+", x] => (true, x.toInt!, none)
  | ["acc", "=", "acc", "+", x, "if", "acc", sym, y] => (true, x.toInt!, some (sym, y.toInt!))
  | ["acc", "=", x, "-", "acc"] => (false, x.toInt!, none)
  | ["acc", "=", x, "-", "acc", "if", "acc", sym, y] => (false, x.toInt!, some (sym, y.toInt!))
  | _ => panic! "unknown instruction"

def parseInput (input : String) : List Op :=
  ((input.splitOn "\n").filter (fun s => s != "")).map parseOp

def applyOp (acc : Int) (op : Op) : Int :=
  let (add, x, cond) := op
  let holds := match cond with
    | none => true
    | some (sym, y) => if sym == "<" then acc < y else acc > y
  if holds then (if add then acc + x else x - acc) else acc

def partOne (input : String) : String :=
  toString ((parseInput input).foldl applyOp (2026 : Int))

def splitRange (bounds : Range) (cond : Cond) : List (Range × Bool) :=
  let (lo, hi) := bounds
  let (sym, y) := cond
  let (apply, skip) :=
    if sym == "<" then ((lo, min hi (y - 1)), (max lo y, hi))
    else ((max lo (y + 1), hi), (lo, min hi y))
  [(apply, true), (skip, false)].filter (fun (r, _) => r.1 <= r.2)

def transformRange (add : Bool) (x : Int) (bounds : Range) : Range :=
  let (lo, hi) := bounds
  if add then (lo + x, hi + x) else (x - hi, x - lo)

def advance (ranges : Std.HashMap Range Nat) (op : Op) : Std.HashMap Range Nat :=
  let (add, x, cond) := op
  ranges.fold (fun acc bounds count =>
    let splits := match cond with
      | none => [(bounds, true)]
      | some c => splitRange bounds c
    splits.foldl (fun acc (sub, applied) =>
      let sub' := if applied then transformRange add x sub else sub
      acc.insert sub' (acc.getD sub' 0 + count))
      acc)
    Std.HashMap.emptyWithCapacity

def tally (ops : List Op) (target : Int) : Nat :=
  let final := ops.foldl advance (Std.HashMap.ofList [((negInf, posInf), 1)])
  final.fold (fun acc bounds count =>
    if bounds.1 <= target && target <= bounds.2 then acc + count else acc) 0

def partTwo (input : String) : String :=
  toString (tally (parseInput input) 2026)

end D11

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D11.key}.txt"
  IO.println s!"Part 1: {D11.partOne input}"
  IO.println s!"Part 2: {D11.partTwo input}"
