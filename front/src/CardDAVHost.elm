module CardDAVHost exposing (CardDAVHost, make, raw)


type CardDAVHost
    = CardDAVHost String


raw : CardDAVHost -> String
raw (CardDAVHost string) =
    string


make : String -> CardDAVHost
make host =
    CardDAVHost host
