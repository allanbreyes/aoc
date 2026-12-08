import Std.Data.HashMap

namespace D07

def key : String := "07"

def parseSignedInt (s : String) : Int :=
  if s.startsWith "+" then (toString (s.drop 1)).toInt!
  else s.toInt!

def parsePair (s : String) : Float × Float :=
  match s.splitOn "," with
  | [a, b] => (Float.ofInt (parseSignedInt a), Float.ofInt (parseSignedInt b))
  | _ => panic! "bad pair"

def parseLine (line : String) : Std.HashMap String Float :=
  let (label, entries) :=
    match line.splitOn " " with
    | [label, "is", "at", pos] =>
      let (x, y) := parsePair pos
      (label, [("~x", x), ("~y", y)])
    | [label, "is", offset, "from", p] =>
      let (dx, dy) := parsePair offset
      (label, [(p, -1.0), ("~x", dx), ("~y", dy)])
    | [label, "is", "between", a, "and", b] =>
      (label, [(a, -0.5), (b, -0.5), ("~x", 0.0), ("~y", 0.0)])
    | _ => panic! "unhandled expression"
  Std.HashMap.ofList ((label, 1.0) :: entries)

def parseInput (input : String) : Array (Std.HashMap String Float) :=
  ((input.splitOn "\n").filter (fun s => s != "")).toArray.map parseLine

def minKey (row : Std.HashMap String Float) : String :=
  row.keys.foldl (fun acc k => if k < acc then k else acc) "~zzzzzzzz"

def eliminate (matrix : Array (Std.HashMap String Float)) : Array (Std.HashMap String Float) :=
  matrix.size.fold (init := matrix) (fun i _ matrix =>
    let row := matrix[i]!
    let pivot := minKey row
    if pivot == "~x" || pivot == "~y" then matrix
    else
      matrix.size.fold (init := matrix) (fun j _ matrix =>
        let other := matrix[j]!
        if i == j || !other.contains pivot then matrix
        else
          let factor := other.getD pivot 0 / row.getD pivot 1
          let updated := row.fold (fun other label val =>
            let newVal := other.getD label 0 - factor * val
            if newVal == 0 && label != "~x" && label != "~y" then other.erase label
            else other.insert label newVal)
            other
          matrix.set! j updated))

def solve (matrix : Array (Std.HashMap String Float)) (label : String) : Float × Float :=
  match matrix.toList.find? (fun row => minKey row == label) with
  | some row => (row.getD "~x" 0 / row.getD label 1, row.getD "~y" 0 / row.getD label 1)
  | none => panic! "no solution found"

def formatPoint (p : Float × Float) : String :=
  s!"({toString p.1.round.toInt64}, {toString p.2.round.toInt64})"

def partOne (input : String) : String :=
  formatPoint (solve (eliminate (parseInput input)) "SHOVEL")

def partTwo (input : String) : String :=
  formatPoint (solve (eliminate (parseInput input)) "X")

end D07

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D07.key}.txt"
  IO.println s!"Part 1: {D07.partOne input}"
  IO.println s!"Part 2: {D07.partTwo input}"
