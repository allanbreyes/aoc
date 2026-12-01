namespace D01

def key : String := "01"

def parseInput (input : String) : List Nat :=
  (input.splitOn "\n").filterMap String.toNat?

def distinct (xs : List Nat) : List Nat :=
  xs.foldl (fun acc x => if acc.contains x then acc else acc ++ [x]) []

def counts (xs : List Nat) : List (Nat × Nat) :=
  (distinct xs).map (fun x => (x, xs.count x))

def productOfKeys (pairs : List (Nat × Nat)) : Nat :=
  pairs.foldl (fun acc p => acc * p.1) 1

def partOne (input : String) : String :=
  let cs := counts (parseInput input)
  let top3 := (cs.mergeSort (fun a b => a.2 ≥ b.2)).take 3
  toString (productOfKeys top3)

def partTwo (input : String) : String :=
  let cs := counts (parseInput input)
  let bottom3 := (cs.mergeSort (fun a b => a.2 ≤ b.2)).take 3
  toString (productOfKeys bottom3)

end D01

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D01.key}.txt"
  IO.println s!"Part 1: {D01.partOne input}"
  IO.println s!"Part 2: {D01.partTwo input}"
