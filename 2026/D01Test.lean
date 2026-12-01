import D01

#eval do
  let input ← IO.FS.readFile "examples/01.txt"
  assert! (D01.partOne input == "186276")
  assert! (D01.partTwo input == "193050")
  IO.println "All tests passed"
