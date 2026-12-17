import Std.Data.HashMap

namespace D12

def key : String := "12"

abbrev Pos := Int × Int
abbrev Grid := Std.HashMap Pos Char
abbrev RoomMap := Std.HashMap Char Grid
abbrev Links := Std.HashMap (Pos × Pos) Nat
abbrev LinksDict := Std.HashMap Char Links
abbrev State := Pos × Pos

def N : Pos := (-1, 0)
def E : Pos := (0, 1)
def S : Pos := (1, 0)
def W : Pos := (0, -1)
def SIDES : List Pos := [N, E, S, W]

def INF : Nat := 1000000000000000000

def addPos (p d : Pos) : Pos := (p.1 + d.1, p.2 + d.2)
def negPos (p : Pos) : Pos := (-p.1, -p.2)

def gridSize (grid : Grid) : Nat :=
  (grid.fold (fun acc p _ => max acc p.1.toNat) 0) + 1

def edge (n : Nat) (side : Pos) (offset : Nat) : Pos :=
  let off : Int := offset
  let fixed : Int := if side == S || side == E then (n : Int) - 1 else 0
  if side == N || side == S then (fixed, off) else (off, fixed)

def linkTable {α : Type} [BEq α] [Hashable α]
    (doors : List (Pos × α)) (reach : α → Std.HashMap α Nat) : Links :=
  doors.foldl (fun acc (fromSide, start) =>
    let dist := reach start
    doors.foldl (fun acc (toSide, stop) =>
      if toSide != fromSide then
        match dist[stop]? with
        | some d => acc.insert (fromSide, toSide) d
        | none => acc
      else acc)
      acc)
    Std.HashMap.emptyWithCapacity

partial def dijkstra {α : Type} [BEq α] [Hashable α]
    (starts : List α) (neighbors : α → List (α × Nat)) : Std.HashMap α Nat :=
  let rec go (dist : Std.HashMap α Nat) (frontier : List (α × Nat)) : Std.HashMap α Nat :=
    match frontier with
    | [] => dist
    | first :: rest =>
      let minItem := rest.foldl (fun acc x => if x.2 < acc.2 then x else acc) first
      let frontier' := (first :: rest).filter (fun x => x != minItem)
      let (state, cost) := minItem
      let (dist', additions) := (neighbors state).foldl
        (fun (acc : Std.HashMap α Nat × List (α × Nat)) (next, weight) =>
          let (dist, additions) := acc
          let newCost := cost + weight
          if newCost < dist.getD next (newCost + 1) then
            (dist.insert next newCost, (next, newCost) :: additions)
          else (dist, additions))
        (dist, [])
      go dist' (frontier' ++ additions)
  let starts' := starts.map (fun s => (s, 0))
  go (Std.HashMap.ofList starts') starts'

def findDoor (layout : Grid) (n : Nat) (side : Pos) : Pos :=
  (List.range n).filterMap (fun k =>
    let p := edge n side k
    if layout.getD p '#' == '.' then some p else none)
  |>.head!

def floodNeighbors (layout : Grid) (pos : Pos) : List (Pos × Nat) :=
  SIDES.filterMap (fun d =>
    let np := addPos pos d
    if layout.getD np '#' == '.' then some (np, 1) else none)

def mundaneLinks (layout : Grid) : Links :=
  let n := gridSize layout
  let doors := SIDES.map (fun side => (side, findDoor layout n side))
  linkTable doors (fun start => dijkstra [start] (floodNeighbors layout))

def shortestPaths (template : Grid) (links : LinksDict) (starts : List State) :
    Std.HashMap State Nat :=
  let neighbors (state : State) : List (State × Nat) :=
    let (pos, side) := state
    let label := template.getD pos ' '
    let roomLinks := (links.getD label Std.HashMap.emptyWithCapacity).toList
    let teleports := roomLinks.filterMap (fun ((fromSide, toSide), d) =>
      if fromSide == side then some ((pos, toSide), d) else none)
    let step := addPos pos side
    if template.contains step then teleports ++ [((step, negPos side), 1)] else teleports
  dijkstra starts neighbors

def recursiveLinks (template : Grid) (links : LinksDict) : Links :=
  let n := gridSize template
  let mid := n / 2
  let doors : List (Pos × State) := SIDES.map (fun side => (side, (edge n side mid, side)))
  linkTable doors (fun start => shortestPaths template links [start])

def parseGrid (spec : String) : Grid :=
  ((spec.splitOn "\n").zipIdx).foldl (fun grid (row, i) =>
    (row.toList.zipIdx).foldl (fun grid (c, j) =>
      grid.insert (Int.ofNat i, Int.ofNat j) c)
      grid)
    Std.HashMap.emptyWithCapacity

def parseInput (input : String) : RoomMap × RoomMap :=
  ((input.splitOn "\n\n\n").filter (fun s => s != "")).foldl
    (fun (acc : RoomMap × RoomMap) block =>
      let (templates, shapes) := acc
      match block.splitOn "\n\n" with
      | [header, template, shape] =>
        match header.splitOn "\"" with
        | [_, label, _] =>
          let name := label.toList.head!
          (templates.insert name (parseGrid template), shapes.insert name (parseGrid shape))
        | _ => panic! "bad header"
      | _ => panic! "bad section")
    (Std.HashMap.emptyWithCapacity, Std.HashMap.emptyWithCapacity)

def partOne (input : String) : String :=
  let (templates, shapes) := parseInput input
  let base : LinksDict :=
    shapes.fold (fun acc name layout => acc.insert name (mundaneLinks layout))
      Std.HashMap.emptyWithCapacity
  let links := (List.range 8).foldl (fun links _ =>
    templates.fold (fun acc name template => acc.insert name (recursiveLinks template links))
      Std.HashMap.emptyWithCapacity)
    base
  let workshop := templates.getD 'T' Std.HashMap.emptyWithCapacity
  let n := gridSize workshop
  let starts : List State := (List.range n).map (fun y => (edge n W y, W))
  let best := shortestPaths workshop links starts
  let last : Int := (n : Int) - 1
  let costs := best.toList.filterMap (fun (state, cost) =>
    let (pos, side) := state
    if pos.2 == last && side == E then some cost else none)
  toString (costs.foldl min INF)

def partTwo (_input : String) : String :=
  "⭐"

end D12

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D12.key}.txt"
  IO.println s!"Part 1: {D12.partOne input}"
  IO.println s!"Part 2: {D12.partTwo input}"
