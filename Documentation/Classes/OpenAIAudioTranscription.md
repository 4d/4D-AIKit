# OpenAIAudioTranscription

The `OpenAIAudioTranscription` class represents an audio transcription response object, for the `json` response format.

## Properties

| Property     | Type       | Description                                                              |
|--------------|------------|--------------------------------------------------------------------------|
| `text`       | Text       | The transcribed text.                                                    |
| `languages`  | Collection | The languages detected in the audio, as objects with a `code` (with `gpt-transcribe`). |
| `logprobs`   | Collection | The log probabilities of the tokens (with `logprobs` in `include`).      |
| `usage`      | Object     | Usage information, with token counts or duration: see [usage](OpenAIAudioTranscriptionResult.md#usage). |

## Example

```4d
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe")

If ($result.success)
    var $transcription:=$result.transcription
    var $fullText:=$transcription.text
    var $language:=String($transcription.languages[0].code)  // e.g., "en"
End if
```

## See also

- [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md)
- [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md)
