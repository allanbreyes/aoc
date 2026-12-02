import D02

#eval do
  let input ← IO.FS.readFile "examples/02.txt"
  assert! (D02.partOne input == "23")
  assert! (D02.partTwo input == "103")
  IO.println "All tests passed"
