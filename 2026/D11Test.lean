import D11

#eval do
  let input ← IO.FS.readFile "examples/11.txt"
  assert! (D11.partOne input == "3545")
  assert! (D11.partTwo input == "40")
  IO.println "All tests passed"
