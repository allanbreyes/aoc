import D09

#eval do
  let input ← IO.FS.readFile "examples/09.txt"
  assert! (D09.partOne input == "1853455")
  assert! (D09.partTwo input == "2663193")
  IO.println "All tests passed"
