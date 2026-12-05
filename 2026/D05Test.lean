import D05

#eval do
  let input ← IO.FS.readFile "examples/05.txt"
  assert! (D05.partOne input == "4268")
  assert! (D05.partTwo input == "35332647")
  IO.println "All tests passed"
