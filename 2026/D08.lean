namespace D08

def key : String := "08"

partial def charAt (seedChars : List Char) (i : Nat) : Char :=
  let seedLen := seedChars.length
  if i > seedLen then
    let offset := i - seedLen
    let step0 := Nat.sqrt (2 * offset)
    let step := if step0 * (step0 + 1) / 2 < offset then step0 + 1 else step0
    charAt seedChars (step * (step + 3) / 2 - offset)
  else
    seedChars.getD (i - 1) ' '

def passwordAt (seedChars : List Char) (length : Nat) (i : Nat) : String :=
  String.ofList ((List.range length).map (fun j => charAt seedChars (i + j)))

def parseInput (input : String) : List Char × Nat × Nat :=
  match (input.splitOn "\n").filter (fun s => s != "") with
  | [seedLine, startLine, lengthLine] =>
    let seed := (seedLine.splitOn " ").getLast!
    let start := ((startLine.splitOn " ").getLast!).toNat!
    let length := ((lengthLine.splitOn " ").getLast!).toNat!
    (seed.toList, start, length)
  | _ => panic! "bad input"

def partOne (input : String) : String :=
  let (seed, start, length) := parseInput input
  passwordAt seed length start

def partTwo (input : String) : String :=
  let (seed, start, length) := parseInput input
  passwordAt seed length (start + 10 ^ 14)

end D08

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D08.key}.txt"
  IO.println s!"Part 1: {D08.partOne input}"
  IO.println s!"Part 2: {D08.partTwo input}"
