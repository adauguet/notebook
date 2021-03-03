module Page.CardDAV exposing (Model, Msg, init, update, view)

import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , below
        , centerX
        , centerY
        , clipX
        , column
        , el
        , fill
        , height
        , mouseOver
        , moveDown
        , none
        , padding
        , paddingXY
        , paragraph
        , px
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import File.Download
import Tokens exposing (EmailErrorTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UUID


type alias Model =
    { email : String
    , emailError : Maybe Email.Error
    , password : String
    , passwordError : Maybe String
    }


init : Model
init =
    { email = ""
    , emailError = Nothing
    , password = ""
    , passwordError = Nothing
    }


type Msg
    = DidInputUsername String
    | DidInputPassword String
    | ClickedDownloadConfigurationProfile


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputUsername username ->
            ( { model | email = username }, Cmd.none )

        DidInputPassword password ->
            ( { model | password = password }, Cmd.none )

        ClickedDownloadConfigurationProfile ->
            let
                m =
                    { model | emailError = Nothing, passwordError = Nothing }
            in
            case Email.make m.email of
                Err error ->
                    ( { m | emailError = Just error }, Cmd.none )

                Ok email ->
                    if String.length m.password < 8 then
                        ( { m | passwordError = Just "Erreur" }, Cmd.none )

                    else
                        let
                            profile =
                                makeProfile email m.password
                        in
                        ( m, File.Download.string "profile.mobileconfig" "application/octet-stream" profile )


view : Device -> EmailErrorTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            el [ width fill, height fill, Background.color Color.white, padding 20 ] <|
                column [ centerX, centerY, spacing 30, width fill ]
                    (contentView tokens model)

        _ ->
            el [ width fill, height fill, Background.color Color.gray700 ] <|
                column
                    [ centerX
                    , centerY
                    , spacing 30
                    , width (px 450)
                    , Border.rounded 5
                    , UI.shadowLg
                    , padding 50
                    , Background.color Color.white
                    , clipX
                    ]
                    (contentView tokens model)


contentView : EmailErrorTokens -> Model -> List (Element Msg)
contentView tokens model =
    [ UI.logo 24
    , paragraph [] [ text "Ajout sur iOS" ]
    , paragraph [] [ text "Vous pouvez ajouter votre compte CoRépertoire dans iOS et ainsi utiliser vos contacts CoRépertoire directement sur votre iPhone." ]
    , paragraph [] [ text "Il vous suffit de renseigner votre email et votre mot de passe pour générer le fichier de configuration." ]
    , column [ width fill, spacing 36 ]
        [ Input.text
            [ below <|
                case model.emailError of
                    Just error ->
                        paragraph
                            [ Font.color Color.red600
                            , Font.size 14
                            , moveDown 5
                            ]
                            [ text <|
                                Email.errorDescription tokens error
                            ]

                    Nothing ->
                        none
            ]
            { label = Input.labelAbove [] <| text "Email"
            , onChange = DidInputUsername
            , text = model.email
            , placeholder = Nothing
            }
        , Input.currentPassword
            [ below
                (case model.passwordError of
                    Just error ->
                        paragraph
                            [ Font.color Color.red600
                            , Font.size 14
                            , moveDown 5
                            ]
                            [ text error
                            ]

                    Nothing ->
                        none
                )
            ]
            { label = Input.labelAbove [] <| text "Mot de passe"
            , onChange = DidInputPassword
            , placeholder = Nothing
            , show = False
            , text = model.password
            }
        ]
    , paragraph [ Font.size 14, Font.color Color.gray400 ]
        [ text "Ces informations ne sont pas transmises sur nos serveurs."
        ]
    , Input.button
        [ Border.rounded 3
        , Background.color Color.cr_blue500
        , Font.color Color.white
        , UI.shadowLg
        , mouseOver
            [ Background.color Color.cr_blue550
            ]
        , paddingXY 20 10
        , width fill
        ]
        { label = el [ centerX ] <| text "Installer sur mon iPhone"
        , onPress = Just ClickedDownloadConfigurationProfile
        }
    ]


makeProfile : Email -> String -> String
makeProfile email password =
    let
        payloadUUID =
            UUID.forName "corepertoire.com" UUID.dnsNamespace

        accountUUID =
            UUID.forName "account" payloadUUID
    in
    """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple Inc//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>PayloadVersion</key>
            <integer>1</integer>

            <key>PayloadUUID</key>
            <string>""" ++ UUID.toString payloadUUID ++ """</string>

            <key>PayloadType</key>
            <string>Configuration</string>

            <key>PayloadIdentifier</key>
            <string>com.corepertoire.carddav</string>

            <key>Label</key>
            <string>A Carddav Profile</string>

            <key>PayloadContent</key>
            <array>
                <dict>
                    <key>CardDAVAccountDescription</key>
                    <string>CoRépertoire</string>

                    <key>CardDAVHostName</key>
                    <string>corepertoire.com</string>

                    <key>CardDAVUsername</key>
                    <string>""" ++ Email.raw email ++ """</string>

                    <key>CardDAVPassword</key>
                    <string>""" ++ password ++ """</string>

                    <key>PayloadDescription</key>
                    <string>Configures CardDAV account</string>

                    <key>PayloadIdentifier</key>
                    <string>com.corepertoire.carddav</string>

                    <key>PayloadOrganization</key>
                    <string>CoRépertoire</string>

                    <key>PayloadType</key>
                    <string>com.apple.carddav.account</string>

                    <key>PayloadUUID</key>
                    <string>""" ++ UUID.toString accountUUID ++ """</string>

                   <key>PayloadVersion</key>
                   <integer>1</integer>
                </dict>
            </array>
        </dict>
        </plist>
"""
