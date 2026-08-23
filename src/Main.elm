port module Main exposing (main)

import Browser
import Html exposing (Html)
import Html.Attributes as Attributes
import Html.Events as Events
import Regex

main : Program () Model Msg
main = 
    Browser.element
        { init = init
        , update = update
        , view = view
        , subscriptions = \_ -> Sub.none
        }

-- Model

init : () -> (Model, Cmd Msg)
init () =
    ({ phrase = "", selectedMode = MimifyMode, transformedPhrase = "" }, Cmd.none
    )

type alias Model =
    { phrase: String
      , selectedMode: SelectedMode
      , transformedPhrase: String
    }

type MimyfyError =
    String

type Mimyfy
    = Mimify
type Handify
    = Handify
type SelectedMode
    = MimifyMode
    | HandifyMode

type Msg
    = UpdatePhrase String
    | SelectMode SelectedMode
    | MimifyPhrase
    | HandifyPhrase
    | CopyToClipboard

-- UPDATE

update : Msg -> Model -> (Model, Cmd Msg)
update msg model =
    case msg of
        UpdatePhrase result ->
            ({ model | phrase = result }, Cmd.none)
        SelectMode selectedMode ->
            case selectedMode of
                MimifyMode ->
                    ({ model | selectedMode = MimifyMode, transformedPhrase = "" }, Cmd.none)
                HandifyMode ->
                    ({ model | selectedMode = HandifyMode, transformedPhrase = "" }, Cmd.none)
        MimifyPhrase ->
            ({ model | transformedPhrase = mimify model.phrase }, Cmd.none)
        HandifyPhrase ->
            ({ model | transformedPhrase = handify model.phrase }, Cmd.none)
        CopyToClipboard ->
            (model, copyToClipboard model.transformedPhrase)

-- CMD
replaceVowel : String -> (Regex.Match -> String) -> String -> String
replaceVowel vowelRegex replacer string =
    case Regex.fromString vowelRegex of
        Nothing ->
            string
        Just regex ->
            Regex.replace regex replacer string

mimify : String -> String
mimify userPhrase =
    replaceVowel "[aeiouAEIOU]" (\_ -> "i") userPhrase

handify : String -> String
handify userPhrase =
    replaceVowel "[aeiouAEIOU]" (\_ -> "🤌🏼") userPhrase


-- PORTS
{-| Outbound port, Elm -> JS
-}
port copyToClipboard : String -> Cmd msg

-- VIEW

view : Model -> Html Msg
view model =
    Html.div [ Attributes.class "wrapper" ]
        [ Html.header [ ] 
            [ Html.h1 
                [ Attributes.class "header-title"
                ]
                [ Html.text "Mimify" ]
            ]
        , Html.section
            [ Attributes.class "card"
            ] 
            [ Html.article
                []
                [  Html.h1 [ Attributes.class "article-title" ]
                    [ Html.text "✏️ Escribe una frase" ]
                  , Html.form
                    [ Attributes.class "form"
                    , Events.onSubmit (if model.selectedMode == MimifyMode then MimifyPhrase else HandifyPhrase)
                    ]
                    [ Html.textarea
                        [ Attributes.class "textarea"
                        , Attributes.value model.phrase
                        , Attributes.placeholder "Escribe aquí cualquier frase..."
                        , Attributes.rows 5
                        , Attributes.cols 50
                        , Attributes.maxlength 200
                        , Events.onInput UpdatePhrase
                        ]
                        []
                    , Html.section [ Attributes.class "mode-selector"]
                        [
                            Html.div [] [Html.span [] [ Html.text "👇 Elige tu estilo 👇" ]]
                            , Html.div [ Attributes.class "mode-cards"]
                                [
                                    Html.button [ Attributes.class "mode-card", if model.selectedMode == MimifyMode then Attributes.class "active" else Attributes.class "", Events.onClick (SelectMode MimifyMode) ]
                                        [ Html.span [ Attributes.class "mode-check" ] [ Html.text "✓" ]
                                          , Html.div [ Attributes.class "mode-icon"] [ Html.text "✨"]
                                          , Html.h3 [] [ Html.text "Mimificar"]
                                        ]
                                    , Html.button [ Attributes.class "mode-card", if model.selectedMode == HandifyMode then Attributes.class "active" else Attributes.class "", Events.onClick (SelectMode HandifyMode) ]
                                        [ Html.span [Attributes.class "mode-check" ] [ Html.text "✓" ]
                                          , Html.div [Attributes.class "mode-icon"] [ Html.text "🤌🏼"]
                                          , Html.h3 [] [ Html.text "Manificador"]
                                        ]
                                ]
                        ]
                    , Html.button [ 
                        Attributes.class "mimify-button"
                        , Attributes.type_ "submit" ] [ Html.text "✨ Convertir" ]
                    ]
                ]
                , Html.article
                    [ Attributes.class "card"
                    ]
                    [
                        Html.h1 [ Attributes.class "article-title" ]
                            [ Html.text "😊 Resultado" ]
                        , Html.div [ Attributes.class "result-box" ]
                            [
                                Html.span []
                                [ Html.text model.transformedPhrase ]
                            ]
                        , Html.button
                            [ Attributes.class "copy-button"
                            , Events.onClick CopyToClipboard
                            ]
                            [ Html.text "📋 Copiar" ]
                    ]
            ]
        ]