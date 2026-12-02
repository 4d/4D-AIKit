# OpenAIAudioTranscriptionResult

The `OpenAIAudioTranscriptionResult` class handles the response from audio transcription (speech-to-text) requests.

## Inherits

- [OpenAIResult](OpenAIResult.md)

## Computed properties

| Property       | Type                                                     | Description                                                         |
|----------------|----------------------------------------------------------|---------------------------------------------------------------------|
| `transcription`| [OpenAIAudioTranscription](OpenAIAudioTranscription.md)  | Returns the transcription object with full details. `Null` if the request fails, or with the `text` format. |
| `text`         | Text                                                     | The transcribed text, whatever the `response_format`. Without the trailing line feeds for the `text` format. Empty if the request fails. |
| `textContent`  | Text                                                     | Returns the raw response body of the `text` format. |

### transcription

The `transcription` property returns an [OpenAIAudioTranscription](OpenAIAudioTranscription.md) object containing:

- `text` - The transcribed text
- `languages` - The detected languages (with `gpt-transcribe`)
- `logprobs` - The log probabilities of the tokens (with `logprobs` in `include`)

### textContent

Use `textContent` when you need the exact response body of the `text` response format.

## Example

Basic usage:

```4d
var $audioFile:=File("/RESOURCES/audio/speech.mp3")
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe")

If ($result.success)
    var $text:=$result.text
    ALERT($text)
End if
```

With the `text` format:

```4d
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; {response_format: "text"})

var $raw:=$result.textContent  // with the trailing line feed of the server
var $text:=$result.text  // without it
```

## See also

- [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md)
- [OpenAIAudioTranscriptionParameters](OpenAIAudioTranscriptionParameters.md)
- [OpenAIAudioTranscription](OpenAIAudioTranscription.md)
