import D10

#eval do
  let input ← IO.FS.readFile "examples/10.txt"
  assert! (D10.partOne input == "48384")
  assert! (D10.partTwo input == "11424")
  IO.println "All tests passed"
