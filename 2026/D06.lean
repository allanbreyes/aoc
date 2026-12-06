import Std.Data.HashMap
import Std.Data.HashSet

namespace D06

def key : String := "06"

def addEdge (conn : Std.HashMap Nat (Std.HashSet Nat)) (a b : Nat) :
    Std.HashMap Nat (Std.HashSet Nat) :=
  conn.insert a ((conn.getD a Std.HashSet.emptyWithCapacity).insert b)

def parseInput (input : String) : Std.HashMap Nat (Std.HashSet Nat) :=
  let lines := (input.splitOn "\n").filter (fun s => s != "")
  lines.foldl (fun conn line =>
    match line.splitOn "-" with
    | [srcStr, dstsStr] =>
      let src := srcStr.toNat!
      let dsts := (dstsStr.splitOn ",").map (fun s => s.toNat!)
      dsts.foldl (fun conn dst => addEdge (addEdge conn src dst) dst src) conn
    | _ => conn)
    Std.HashMap.emptyWithCapacity

def corners (conn : Std.HashMap Nat (Std.HashSet Nat)) : List Nat :=
  conn.fold (fun acc node neighbors => if neighbors.size == 2 then node :: acc else acc) []

partial def dist (conn : Std.HashMap Nat (Std.HashSet Nat)) (origin : Nat) : Std.HashMap Nat Nat :=
  let rec go (d : Std.HashMap Nat Nat) (queue : List Nat) : Std.HashMap Nat Nat :=
    match queue with
    | [] => d
    | src :: rest =>
      let neighbors := (conn.getD src Std.HashSet.emptyWithCapacity).toList
      let (d', additions) := neighbors.foldl (fun (acc : Std.HashMap Nat Nat × List Nat) dst =>
        let (d, additions) := acc
        if d.contains dst then (d, additions)
        else (d.insert dst ((d.getD src 0) + 1), dst :: additions))
        (d, [])
      go d' (rest ++ additions)
  go (Std.HashMap.ofList [(origin, 0)]) [origin]

def intersectAll : List (List Nat) → List Nat
  | [] => []
  | first :: rest => rest.foldl (fun acc s => acc.filter (fun x => s.contains x)) first

def axis (p : Int × Int) (i : Nat) : Int :=
  if i == 0 then p.1 else p.2

def triangulate (conn : Std.HashMap Nat (Std.HashSet Nat)) (spec : List (Nat × Nat × Nat))
    (tgt : Nat) : Option (Int × Int) :=
  let dim : Int := Int.ofNat (Nat.sqrt conn.size - 1)
  match corners conn with
  | [] => none
  | a :: rest =>
    let distA := dist conn a
    let b := rest.foldl (fun best c =>
      if distA.getD c 0 < distA.getD best 0 then c else best) rest.head!
    let distB := dist conn b
    let pos : Std.HashMap Nat (Int × Int) :=
      Std.HashMap.ofList (((spec.map (fun s => s.1)) ++ [tgt]).map (fun c =>
        let da : Int := Int.ofNat (distA.getD c 0)
        let db : Int := Int.ofNat (distB.getD c 0)
        (c, ((da - db + dim) / 2, (da + db - dim) / 2))))
    let posTgt := pos.getD tgt (0, 0)
    let transforms : List (Nat × Nat × Int × Int) :=
      [(0, 1), (1, 0)].flatMap (fun (ai, aj) =>
        [((1 : Int), (1 : Int)), (1, -1), (-1, 1), (-1, -1)].map (fun (si, sj) => (ai, aj, si, sj)))
    transforms.findSome? (fun (ai, aj, si, sj) =>
      let computed := spec.map (fun (c, i, j) =>
        let posC := pos.getD c (0, 0)
        ((Int.ofNat i) + si * (axis posTgt ai - axis posC ai),
         (Int.ofNat j) + sj * (axis posTgt aj - axis posC aj)))
      match computed with
      | first :: others => if others.all (· == first) then some first else none
      | [] => none)

def partOne (input : String) : String :=
  let conn := parseInput input
  let dim := Nat.sqrt conn.size - 1
  let targetDist := (dim / 2) * 2
  let sets := (corners conn).map (fun corner =>
    ((dist conn corner).toList.filter (fun p => p.2 == targetDist)).map Prod.fst)
  match intersectAll sets with
  | [p] => toString p
  | _ => panic! "did not converge"

def partTwo (input : String) (test : Bool := false) : String :=
  let conn := parseInput input
  let (spec, tgt) :=
    if test then ([(1, 11, 20), (2, 10, 22), (3, 12, 20)], 7)
    else ([(1, 47, 30), (2, 29, 59), (3, 56, 35)], 2026)
  match triangulate conn spec tgt with
  | some (x, y) => s!"({x}, {y})"
  | none => panic! "did not converge"

end D06

def main : IO Unit := do
  let input ← IO.FS.readFile s!"inputs/{D06.key}.txt"
  IO.println s!"Part 1: {D06.partOne input}"
  IO.println s!"Part 2: {D06.partTwo input}"
