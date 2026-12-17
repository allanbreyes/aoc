import D12

#eval do
  let input ← IO.FS.readFile "examples/12.txt"
  assert! (D12.partOne input == "19472200")
  assert! (D12.partTwo input == "⭐")
  IO.println "All tests passed"
