import Std.Data.HashMap

namespace D09

def key : String := "09"

abbrev Pos := Int × Int
abbrev Dir := Int × Int
abbrev Grid := Std.HashMap Pos (List Dir)

def N : Dir := (-1, 0)
def E : Dir := (0, 1)
def S : Dir := (1, 0)
def W : Dir := (0, -1)

def addPos (p d : Pos) : Pos := (p.1 + d.1, p.2 + d.2)
def negDir (d : Dir) : Dir := (-d.1, -d.2)

def ALL : List Dir := [N, E, S, W]
def NOTHING : List Dir := []

def PIPES : List (Char × List Dir × Nat) :=
  [('|', [N, S], 2),
   ('-', [E, W], 3),
   ('F', [E, S], 5),
   ('7', [S, W], 7),
   ('L', [N, E], 11),
   ('J', [N, W], 13)]

def TILES : List (Char × List Dir) :=
  ('#', NOTHING) :: ('.', ALL) :: PIPES.map (fun (c, dirs, _) => (c, dirs))

def dirsFor (c : Char) : List Dir :=
  ((TILES.find? (fun (tile, _) => tile == c)).map Prod.snd).getD []

def costFor (dirs : List Dir) : Nat :=
  ((PIPES.find? (fun (_, d, _) => d == dirs)).map (fun (_, _, cost) => cost)).getD 0

partial def walk (grid : Grid) (p d : Pos) : Pos :=
  let rec go (prev curr : Pos) : Pos :=
    let currDirs := grid.getD curr NOTHING
    if currDirs.length == 2 then
      let backDir : Dir := (prev.1 - curr.1, prev.2 - curr.2)
      match currDirs.filter (fun x => x != backDir) with
      | [step] => go curr (addPos curr step)
      | _ => curr
    else curr
  go p (addPos p d)

def candidates (grid : Grid) (p : Pos) (loop : Bool) : List Dir :=
  let cellDirs := grid.getD p NOTHING
  let dirs := cellDirs.filter (fun d => (grid.getD (addPos p d) NOTHING).contains (negDir d))
  let forced := dirs.filter (fun d => (grid.getD (addPos p d) NOTHING).length == 2)
  if forced.length == 2 then forced
  else
    if loop && forced.length == 1 && dirs.length > 2 then
      match forced with
      | [d] =>
        let moved := walk grid p d
        dirs.filter (fun x => x != (moved.1 - p.1, moved.2 - p.2))
      | _ => dirs
    else dirs

def deducePass (grid : Grid) (loop : Bool) : Grid × Bool :=
  grid.fold (fun (acc : Grid × Bool) p dirs =>
    let (g, changed) := acc
    if dirs.length <= 2 then (g, changed)
    else
      let new := candidates grid p loop
      if new != dirs then (g.insert p new, true) else (g, changed))
    (grid, false)

partial def deduce (grid : Grid) (loop : Bool) : Grid :=
  let (newGrid, changed) := deducePass grid loop
  if changed then deduce newGrid loop else newGrid

def score (grid : Grid) : Nat :=
  grid.fold (fun acc p dirs =>
    acc + costFor dirs * (1 + p.1.toNat + 1000 * p.2.toNat)) 0

def parseInput (input : String) : Grid :=
  let lines := (input.splitOn "\n").filter (fun s => s != "")
  lines.zipIdx.foldl (fun grid (row, i) =>
    row.toList.zipIdx.foldl (fun grid (c, j) =>
      grid.insert (Int.ofNat i, Int.ofNat j) (dirsFor c))
      grid)
    Std.HashMap.emptyWithCapacity

def partOne (input : String) : String :=
  toString (score (deduce (parseInput input) false))

def partTwo (input : String) : String :=
  toString (score (deduce (parseInput input) true))

end D09

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D09.key}.txt"
  IO.println s!"Part 1: {D09.partOne input}"
  IO.println s!"Part 2: {D09.partTwo input}"
