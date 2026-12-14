module Origin exposing (Origin, make, raw)


type Origin
    = Origin String


raw : Origin -> String
raw (Origin string) =
    string


make : String -> Origin
make string =
    Origin string
