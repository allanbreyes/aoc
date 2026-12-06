import Std.Data.HashSet

namespace D05

def key : String := "05"

def parseButtons (input : String) : List String :=
  (((input.splitOn "\n").foldl (fun acc line => acc ++ " " ++ line) "").splitOn " ").filter
    (fun s => s != "")

def press (button : String) (value : Nat) : Nat :=
  let label := toString ((button.drop 1).dropEnd 1)
  if label.startsWith "*" then value * (toString (label.drop 1)).toNat!
  else if label.startsWith "/" then value / (toString (label.drop 1)).toNat!
  else if (label.splitOn "->").length == 2 then
    match label.splitOn "->" with
    | [a, b] => ((toString value).replace a b).toNat!
    | _ => panic! "invalid button"
  else if label == "oct" then
    (String.ofList (Nat.toDigits 8 value)).toNat!
  else if label == "bksp" then value / 10
  else match label.toNat? with
    | some n => value * (10 ^ label.length) + n
    | none => panic! "invalid button"

partial def reachable (buttons : List String) (keep : Nat → Nat → Bool) : Std.HashSet Nat :=
  let rec go (seen : Std.HashSet Nat) (queue : List (Nat × Nat)) : Std.HashSet Nat :=
    match queue with
    | [] => seen
    | (value, depth) :: rest =>
      let (seen', additions) :=
        buttons.foldl (fun (acc : Std.HashSet Nat × List (Nat × Nat)) button =>
          let (seen, additions) := acc
          let candidate := press button value
          if !seen.contains candidate && keep candidate (depth + 1) then
            (seen.insert candidate, (candidate, depth + 1) :: additions)
          else (seen, additions))
          (seen, [])
      go seen' (rest ++ additions)
  go (Std.HashSet.ofList [0]) [(0, 0)]

def partOne (input : String) : String :=
  let buttons := parseButtons input
  toString ((reachable buttons (fun _ depth => depth <= 3)).fold (· + ·) 0)

def partTwo (input : String) : String :=
  let buttons := parseButtons input
  toString ((reachable buttons (fun value _ => value < 10000)).fold (· + ·) 0)

end D05

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D05.key}.txt"
  IO.println s!"Part 1: {D05.partOne input}"
  IO.println s!"Part 2: {D05.partTwo input}"
