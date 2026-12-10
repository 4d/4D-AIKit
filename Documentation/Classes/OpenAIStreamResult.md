# OpenAIStreamResult

The `OpenAIStreamResult` class is the result of one event of a stream (server-sent events), received by the `onData` callback when `stream` is `True`. Each streaming API has its own subclass, which gives access to the content of its events.

## Inherits

- [OpenAIResult](OpenAIResult.md)

## Inherited classes

- [OpenAIChatCompletionsStreamResult](OpenAIChatCompletionsStreamResult.md): a chunk of a streamed chat completion
- [OpenAIAudioTranscriptionStreamResult](OpenAIAudioTranscriptionStreamResult.md): an event of a streamed transcription

## Properties

| Property  | Type   | Description                                   |
|-----------|--------|-----------------------------------------------|
| `data`    | Object | The event sent by the server, decoded from JSON. |

### Overridden properties

| Property     | Type       | Description                                                         |
|--------------|------------|---------------------------------------------------------------------|
| `success`    | Boolean    | Returns `True` if the event was successfully decoded as an object. |
| `terminated` | Boolean    | A Boolean indicating whether the HTTP request was terminated. ie `onTerminate` called. |
| `usage`      | Object     | Returns the usage information of the event, if any (usually the last event of the stream). |
| `errors`     | Collection | Returns a collection of errors found in the event, the request, or the decoding step. |

> [!NOTE]
> On the final result, `errors` can be filled while `success` is `True`. This happens when some SSE packets could not be decoded: they are skipped instead of interrupting the stream, so the accumulated content may be incomplete. Check `errors` even on success if you rely on the streamed content.
