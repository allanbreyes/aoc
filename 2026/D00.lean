namespace D00

def key : String := "00"

def partOne (_input : String) : String :=
  ""

def partTwo (_input : String) : String :=
  ""

end D00

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D00.key}.txt"
  IO.println s!"Part 1: {D00.partOne input}"
  IO.println s!"Part 2: {D00.partTwo input}"
