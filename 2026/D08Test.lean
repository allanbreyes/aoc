import D08

#eval do
  let input ← IO.FS.readFile "examples/08.txt"
  assert! (D08.partOne input == "dceacbed")
  assert! (D08.partTwo input == "edebcaac")
  IO.println "All tests passed"
