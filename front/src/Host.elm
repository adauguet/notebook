module Host exposing (Host, make, raw)


type Host
    = Host String


raw : Host -> String
raw (Host string) =
    string


make : String -> Host
make string =
    Host string
