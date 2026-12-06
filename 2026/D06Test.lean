import D06

#eval do
  let input ← IO.FS.readFile "examples/06.txt"
  assert! (D06.partOne input == "6")
  assert! (D06.partTwo input true == "(12, 22)")
  IO.println "All tests passed"
