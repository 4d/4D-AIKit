# OpenAIAudioTranscriptionStreamResult

The `OpenAIAudioTranscriptionStreamResult` class is an event of a streamed transcription, received by the `onData` callback of [transcriptions.create()](OpenAIAudioTranscriptionsAPI.md#create) with `stream: True`.

The server sends a `transcript.text.delta` event for each piece of text, then a `transcript.text.done` event with the complete text. `onTerminate`, `onResponse` and `onError` receive an [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md), as the synchronous call.

## Inherits

- [OpenAIStreamResult](OpenAIStreamResult.md)

## Computed properties

| Property    | Type       | Description |
|-------------|------------|-------------|
| `type`      | Text       | The type of the event: `transcript.text.delta`, `transcript.text.done`, or `transcript.text.segment` (with the `diarized_json` format). |
| `delta`     | Text       | The piece of text added by a `transcript.text.delta` event. Empty for the other events. |
| `text`      | Text       | The complete text of the `transcript.text.done` event, or the text of a `transcript.text.segment` event. Empty for a delta. |
| `done`      | Boolean    | `True` for the last event, `transcript.text.done`. |
| `logprobs`  | Collection | The log probabilities of the tokens of the event, with `include: ["logprobs"]`. `Null` otherwise. |
| `languages` | Collection | The languages detected in the audio, as objects with a `code`, in the `transcript.text.done` event. `Null` otherwise. |
| `segmentId` | Text       | The identifier of the diarized segment of a delta, or of a `transcript.text.segment` event. Empty otherwise. |
| `usage`     | Object     | The usage, in the `transcript.text.done` event: see [usage](OpenAIAudioTranscriptionResult.md#usage). Inherited. |

The event itself is in the `data` property.

## Example

```4d
// MyDelta: show the text while it is transcribed
#DECLARE($event : cs.AIKit.OpenAIAudioTranscriptionStreamResult)
If ($event.type="transcript.text.delta")
    Form.text+=$event.delta
End if
```

## See also

- [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md)
- [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md)
