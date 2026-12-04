import D04

#eval do
  let input ← IO.FS.readFile "examples/04.txt"
  assert! (D04.partOne input == "16")
  assert! (D04.partTwo input == "29")
  IO.println "All tests passed"
