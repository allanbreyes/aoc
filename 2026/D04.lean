namespace D04

def key : String := "04"

def chunksOf (length : Nat) (xs : List Char) : List (List Char) :=
  let numChunks := (xs.length + length - 1) / length
  (List.range numChunks).map (fun k => (xs.drop (k * length)).take length)

def mergeInto (result : List Char) (chunk : List Char) : Option (List Char) :=
  chunk.zipIdx.foldl (fun acc? (code, i) =>
    acc?.bind (fun acc =>
      let cur := acc.getD i '?'
      if code == '?' || cur == code then some acc
      else if cur == '?' then some (acc.set i code)
      else none))
    (some result)

def sequence (barcode : List Char) (length : Nat) : Option (List Char) :=
  let result := barcode.take length
  (chunksOf length (barcode.drop length)).foldl (fun acc? chunk =>
    acc?.bind (fun acc => mergeInto acc chunk))
    (some result)

def shortest (barcode : List Char) : List Char :=
  ((List.range barcode.length).map (fun k => k + 1)).findSome? (sequence barcode) |>.getD barcode

def parseLines (input : String) : List String :=
  (input.splitOn "\n").filter (fun line => line != "")

def partOne (input : String) : String :=
  let barcodes := parseLines input
  toString (barcodes.foldl (fun acc line => acc + (shortest line.toList).length) 0)

def partTwo (input : String) : String :=
  let joined := (parseLines input).foldl (fun acc line => acc ++ line) ""
  toString (shortest joined.toList).length

end D04

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D04.key}.txt"
  IO.println s!"Part 1: {D04.partOne input}"
  IO.println s!"Part 2: {D04.partTwo input}"
