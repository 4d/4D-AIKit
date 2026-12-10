# OpenAIAudioTranscriptionsAPI

The `OpenAIAudioTranscriptionsAPI` transcribes audio or video into text (speech-to-text).

It is available with `$client.audio.transcriptions`.

https://developers.openai.com/api/reference/resources/audio/subresources/transcriptions

## Functions

### create()

**create**(*file* : 4D.File, 4D.Blob or Blob; *model* : Text; *parameters* : OpenAIAudioTranscriptionParameters) : OpenAIAudioTranscriptionResult

Transcribes audio into the input language (speech-to-text).

| Parameter      | Type                                                               | Description                                           |
|----------------|--------------------------------------------------------------------|-------------------------------------------------------|
| *file*         | 4D.File, 4D.Blob or Blob                                               | The audio file to transcribe. OpenAI accepts files up to 25 MB, in `flac`, `mp3`, `mp4`, `mpeg`, `mpga`, `m4a`, `ogg`, `wav` or `webm` format. |
| *model*        | Text                                                               | The model ID, `provider:model`, or a [model alias](../provider-model-aliases.md) (see available models below). |
| *parameters*   | [OpenAIAudioTranscriptionParameters](OpenAIAudioTranscriptionParameters.md) | Optional parameters for transcription.       |
| Function result| [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md) | The result containing the transcription.             |

An error is thrown if *file* is not a file or a blob, if *model* is empty, or if `stream` is `True` without an `onData` callback. A *file* that does not exist on disk throws the 4D file error when it is read: no request is sent, and the callbacks are not called.

The server identifies the format of the audio with the extension of the file name. The `format` parameter (ie. `"wav"`) gives this format. Otherwise it is the extension of the file, or for a blob the format deduced from the signature of the content (`wav`, `ogg`, `flac`, `m4a`, `webm`, else `mp3`).

#### Available Models

| Model                       | Description                                                       |
|-----------------------------|-------------------------------------------------------------------|
| `gpt-transcribe`            | Recommended by OpenAI. Supports `keywords` and `languages`. `json` and `text` formats. |

The other OpenAI transcription models shut down on February 26, 2027: see [Deprecated OpenAI models](OpenAIAudioAPI.md#deprecated-openai-models).

https://developers.openai.com/api/reference/resources/audio/subresources/transcriptions/methods/create

#### Example

```4d
var $audioFile:=File("/RESOURCES/audio/meeting.mp3")
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe")

If ($result.success)
    var $text:=$result.text
End if
```

With a language hint: `gpt-transcribe` takes the `languages` collection, not `language` (see [language and languages](OpenAIAudioTranscriptionParameters.md#language-and-languages)):

```4d
var $params:=cs.AIKit.OpenAIAudioTranscriptionParameters.new({languages: ["fr"]})
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; $params)
```

With words to expect:

```4d
var $params:=cs.AIKit.OpenAIAudioTranscriptionParameters.new({keywords: ["4D"; "AIKit"]; languages: ["en"; "fr"]})
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; $params)
```

Transcribe a blob:

```4d
var $result:=$client.audio.transcriptions.create($audioBlob; "gpt-transcribe"; {format: "m4a"})
```

Stream the text while it is transcribed (see [asynchronous call](../asynchronous-call.md)):

```4d
$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; {stream: True; \
    onData: Formula(MyDelta($1)); \
    onTerminate: Formula(MyEnd($1))})
```

`onData` receives an [OpenAIAudioTranscriptionStreamResult](OpenAIAudioTranscriptionStreamResult.md) for each event: a `transcript.text.delta` for each piece of text, then `transcript.text.done` with the complete text.

```4d
// MyDelta
#DECLARE($event : cs.AIKit.OpenAIAudioTranscriptionStreamResult)
If ($event.type="transcript.text.delta")
    Form.text+=$event.delta
End if
```

`onTerminate`, `onResponse` and `onError` receive an [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md), as the synchronous call: `text`, `transcription` and `usage` come from the `transcript.text.done` event.

```4d
// MyEnd
#DECLARE($result : cs.AIKit.OpenAIAudioTranscriptionResult)
If ($result.success)
    Form.text:=$result.text  // the complete text
    Form.usage:=$result.usage  // if the server sends it
End if
```

> [!NOTE]
> A server that ignores `stream`, like whisper.cpp, calls `onTerminate` only, with the same result. If the stream is cut before its end, `text` is the text received so far.

## See also

- [OpenAIAudioAPI](OpenAIAudioAPI.md)
- [OpenAIAudioTranscriptionParameters](OpenAIAudioTranscriptionParameters.md)
- [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md)
- [OpenAIAudioTranscription](OpenAIAudioTranscription.md)
