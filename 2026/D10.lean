import Std.Data.HashMap

namespace D10

def key : String := "10"

abbrev Pos := Int × Int
abbrev Region := Std.HashMap Pos Char

def DIRS : List Pos := [(-1, 0), (0, 1), (1, 0), (0, -1)]
def WALL : Char := '#'
def INF : Nat := 1000000000

def addPos (p d : Pos) : Pos := (p.1 + d.1, p.2 + d.2)

partial def bfs (start : Pos) (step : Pos → List Pos) : Std.HashMap Pos Nat :=
  let rec go (dist : Std.HashMap Pos Nat) (front back : List Pos) : Std.HashMap Pos Nat :=
    match front with
    | [] =>
      match back.reverse with
      | [] => dist
      | front' => go dist front' []
    | p :: restFront =>
      let (dist', back') := (step p).foldl (fun (acc : Std.HashMap Pos Nat × List Pos) np =>
        let (dist, back) := acc
        if dist.contains np then (dist, back)
        else (dist.insert np ((dist.getD p 0) + 1), np :: back))
        (dist, back)
      go dist' restFront back'
  go (Std.HashMap.ofList [(start, 0)]) [start] []

def flood (region : Region) (start : Pos) : Std.HashMap Pos Nat :=
  bfs start (fun p => DIRS.filterMap (fun d =>
    let np := addPos p d
    if region.getD np WALL != WALL then some np else none))

def find (tile : Char) (region : Region) : List Pos :=
  region.fold (fun acc p t => if t == tile then p :: acc else acc) []

structure Route where
  start : Pos
  goal : Pos
  length : Nat

partial def routes (region : Region) : List Route :=
  let rec go (robots : List Pos) (free : List Pos) (acc : List Route) : List Route :=
    match robots with
    | [] => acc
    | robot :: restRobots =>
      let dist := flood region robot
      match free.filter (fun s => dist.contains s) with
      | [] => panic! "no route"
      | first :: rest =>
        let shelter := rest.foldl (fun best s =>
          if dist.getD s INF < dist.getD best INF then s else best) first
        go restRobots (free.filter (fun s => s != shelter))
          (⟨robot, shelter, dist.getD shelter 0⟩ :: acc)
  go (find '@' region) (find 'S' region) []

structure Robot where
  start : Nat
  goal : Nat
  moves : Array (Array Nat)
  deriving Inhabited

def compileRobot (route : Route) (region : Region) : Robot :=
  let dist := flood region route.start
  let cells := dist.toList.map Prod.fst
  let indexMap : Std.HashMap Pos Nat :=
    Std.HashMap.ofList (cells.zipIdx.map (fun (p, i) => (p, i)))
  let moves := (DIRS.map (fun d =>
    (cells.zipIdx.map (fun (p, i) => indexMap.getD (addPos p d) i)).toArray)).toArray
  { start := indexMap.getD route.start 0, goal := indexMap.getD route.goal 0, moves := moves }

def predecessors (moves : Array (Array Nat)) : Array (Array (List Nat)) :=
  moves.map (fun table =>
    (List.range table.size).foldl (fun before i =>
      let j := table[i]!
      before.set! j (i :: before[j]!))
      (Array.replicate table.size []))

partial def pairDistances (a b : Robot) (predsA predsB : Array (Array (List Nat))) :
    Array Nat × Nat :=
  let widthB := b.moves[0]!.size
  let sizeA := a.moves[0]!.size
  let total := sizeA * widthB
  let startState := a.goal * widthB + b.goal
  let initDist := (Array.replicate total INF).set! startState 0
  let rec go (dist : Array Nat) (front back : List Nat) : Array Nat :=
    match front with
    | [] =>
      match back.reverse with
      | [] => dist
      | front' => go dist front' []
    | s :: restFront =>
      let i := s / widthB
      let j := s % widthB
      let curDist := dist[s]!
      let neighbors := (List.range 4).flatMap (fun d =>
        (predsA[d]![i]!).flatMap (fun pi => (predsB[d]![j]!).map (fun pj => pi * widthB + pj)))
      let (dist', back') := neighbors.foldl (fun (acc : Array Nat × List Nat) np =>
        let (dist, back) := acc
        if dist[np]! != INF then (dist, back)
        else (dist.set! np (curDist + 1), np :: back))
        (dist, back)
      go dist' restFront back'
  (go initDist [startState] [], widthB)

def combinations2 (n : Nat) : List (Nat × Nat) :=
  (List.range n).flatMap (fun i => ((List.range n).filter (· > i)).map (fun j => (i, j)))

structure PairTable where
  i : Nat
  j : Nat
  dist : Array Nat
  width : Nat

partial def shortestBroadcast (routesList : List Route) (region : Region) : Nat :=
  let robots := (routesList.map (fun r => compileRobot r region)).toArray
  let n := robots.size
  let start := (List.range n).map (fun k => robots[k]!.start)
  let goal := (List.range n).map (fun k => robots[k]!.goal)
  let preds := robots.map (fun r => predecessors r.moves)
  let pairs := if n < 2 then [(0, 0)] else combinations2 n
  let tables := pairs.map (fun (i, j) =>
    let (dist, width) := pairDistances robots[i]! robots[j]! preds[i]! preds[j]!
    (⟨i, j, dist, width⟩ : PairTable))

  let heuristic (state : List Nat) : Nat :=
    tables.foldl (fun acc t => max acc (t.dist[state[t.i]! * t.width + state[t.j]!]!)) 0

  let step (state : List Nat) : List (List Nat) :=
    (List.range 4).map (fun d =>
      (List.range n).map (fun k => (robots[k]!.moves[d]!)[state[k]!]!))

  let rec search (best : Std.HashMap (List Nat) Nat) (frontier : List (Nat × Nat × List Nat)) :
      Nat :=
    match frontier with
    | [] => panic! "no broadcast reaches every goal"
    | first :: rest =>
      let minItem := rest.foldl (fun acc x => if x.1 < acc.1 then x else acc) first
      let (f, g, state) := minItem
      if f >= INF then panic! "no broadcast reaches every goal"
      else if state == goal then g
      else
        let frontier' := (first :: rest).filter (fun x => x != minItem)
        if g > best.getD state INF then search best frontier'
        else
          let (best', frontier'') := (step state).foldl
            (fun (acc : Std.HashMap (List Nat) Nat × List (Nat × Nat × List Nat)) np =>
              let (best, frontier'') := acc
              if g + 1 < best.getD np INF then
                let h := heuristic np
                if h >= INF then (best, frontier'')
                else (best.insert np (g + 1), (g + 1 + h, g + 1, np) :: frontier'')
              else (best, frontier''))
            (best, frontier')
          search best' frontier''
  search (Std.HashMap.ofList [(start, 0)]) [(heuristic start, 0, start)]

def parseInput (input : String) : List Region :=
  let blocks := input.splitOn "\n\n"
  blocks.map (fun block =>
    let lines := (block.splitOn "\n").filter (fun s => s != "")
    lines.zipIdx.foldl (fun region (row, i) =>
      row.toList.zipIdx.foldl (fun region (c, j) =>
        region.insert (Int.ofNat i, Int.ofNat j) c)
        region)
      Std.HashMap.emptyWithCapacity)

def partOne (input : String) : String :=
  toString ((parseInput input).foldl (fun acc region =>
    acc * (routes region).foldl (fun s r => s + r.length) 0) 1)

def partTwo (input : String) : String :=
  toString ((parseInput input).foldl (fun acc region =>
    acc * shortestBroadcast (routes region) region) 1)

end D10

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D10.key}.txt"
  IO.println s!"Part 1: {D10.partOne input}"
  IO.println s!"Part 2: {D10.partTwo input}"
