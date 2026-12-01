import D00

def sample : String :=
  "foo\nbar\nbaz"

#eval do
  assert! (D00.partOne sample == "")
  assert! (D00.partTwo sample == "")
  IO.println "All tests passed"
