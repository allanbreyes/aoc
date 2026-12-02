namespace D02

def key : String := "02"

def pattern : List Char := ['r', 'o', 'y', 'g', 'b', 'v']

def waypointOf (c : Char) : Nat :=
  match c with
  | 'r' => 0
  | 'o' => 1
  | 'y' => 2
  | 'g' => 3
  | 'b' => 4
  | 'v' => 5
  | _ => 0

def parseInput (input : String) : List Char :=
  input.toList.filter (fun c => pattern.contains c)

def stepDist (last pos : Nat) : Nat :=
  if pos <= last then pattern.length - (last - pos) else pos - last

def travel (program : List Char) (pos : Nat := 0) : Nat × Nat :=
  program.foldl (fun (acc : Nat × Nat) ins =>
    let (dist, last) := acc
    let newPos := waypointOf ins
    (dist + stepDist last newPos, newPos)) (0, pos)

def partOne (input : String) : String :=
  let (dist, _) := travel (parseInput input)
  toString dist

def partTwo (input : String) : String :=
  let program := parseInput input
  let counts := fun c => program.count c
  let first := pattern.head!
  let rest := pattern.tail.reverse
  let (dist0, pos0) := travel (List.replicate (counts first) first)
  let (distFinal, _) := rest.foldl (fun (acc : Nat × Nat) c =>
    let (dist, pos) := acc
    let (delta, newPos) := travel (List.replicate (counts c) c) pos
    (dist + delta, newPos)) (dist0, pos0)
  toString distFinal

end D02

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D02.key}.txt"
  IO.println s!"Part 1: {D02.partOne input}"
  IO.println s!"Part 2: {D02.partTwo input}"
