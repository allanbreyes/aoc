import Std.Data.HashSet

namespace D03

def key : String := "03"

def parseInput (input : String) : List (Int × Int) :=
  (input.splitOn "\n").zipIdx.foldl (fun acc (row, i) =>
    acc ++ (row.toList.zipIdx.filterMap (fun (c, j) =>
      if c == '#' then some (Int.ofNat i, Int.ofNat j) else none)))
    []

def rotate (d : Int × Int) : Int × Int :=
  (-d.2, d.1)

def count (forest : List (Int × Int)) (validate : Int × Int → Int × Int → Bool) : Nat :=
  let set : Std.HashSet (Int × Int) := Std.HashSet.ofList forest
  let isSquare (p1 p2 : Int × Int) : Bool :=
    if !validate p1 p2 then false
    else
      let d1 : Int × Int := (p2.1 - p1.1, p2.2 - p1.2)
      let d2 := rotate d1
      let p3 : Int × Int := (p2.1 + d2.1, p2.2 + d2.2)
      if set.contains p3 then
        let d3 := rotate d2
        let p4 : Int × Int := (p3.1 + d3.1, p3.2 + d3.2)
        set.contains p4
      else false
  forest.foldl (fun total p1 => total + forest.countP (isSquare p1)) 0

def partOne (input : String) : String :=
  let forest := parseInput input
  toString (count forest (fun p1 p2 => p2.1 == p1.1 && p2.2 > p1.2))

def partTwo (input : String) : String :=
  let forest := parseInput input
  toString (count forest (fun p1 p2 => p2.1 > p1.1 && p2.2 ≥ p1.2))

end D03

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D03.key}.txt"
  IO.println s!"Part 1: {D03.partOne input}"
  IO.println s!"Part 2: {D03.partTwo input}"
