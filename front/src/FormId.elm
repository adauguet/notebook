module FormId exposing (FormId, make, toString)


type FormId
    = FormId Int


toString : FormId -> String
toString (FormId int) =
    String.fromInt int


make : Int -> FormId
make =
    FormId
