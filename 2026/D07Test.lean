import D07

#eval do
  let input ← IO.FS.readFile "examples/07.txt"
  assert! (D07.partOne input == "(10185, 13797)")
  IO.println "All tests passed"
