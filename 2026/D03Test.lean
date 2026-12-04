import D03

#eval do
  let input ← IO.FS.readFile "examples/03.txt"
  assert! (D03.partOne input == "5")
  assert! (D03.partTwo input == "6")
  IO.println "All tests passed"
