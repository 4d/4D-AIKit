# OpenAIAudioTranscriptionParameters

The `OpenAIAudioTranscriptionParameters` class is designed to configure and manage the parameters used for audio transcription (speech-to-text) through the OpenAI API.

## Inherits

- [OpenAIParameters](OpenAIParameters.md)

## Properties

| Property Name              | Type       | Description                                                                                      |
|----------------------------|------------|--------------------------------------------------------------------------------------------------|
| `chunking_strategy`        | Variant    | Strategy for chunking audio. Can be `"auto"` or a voice activity configuration: `{type: "server_vad"; threshold: 0.5; silence_duration_ms: 300; prefix_padding_ms: 300}`. |
| `include`                  | Collection | Additional information to include in the response. Can contain `"logprobs"`.                    |
| `keywords`                 | Collection | Words or phrases to guide the transcription (`gpt-transcribe`).                                 |
| `language`                 | Text       | The language of the input audio in ISO-639-1 format (e.g., `"en"`, `"fr"`, `"es"`).             |
| `languages`                | Collection | Possible languages of the input audio in ISO-639-1 format (`gpt-transcribe`).                   |
| `prompt`                   | Text       | Optional text to guide the model's style or continue a previous audio segment.                  |
| `response_format`          | Text       | The format of the transcript output (see formats below). Default: `json`.                       |
| `stream`                   | Boolean    | Enable streaming of the transcription response. Asynchronous: you must provide a callback, see [transcriptions.create()](OpenAIAudioTranscriptionsAPI.md#create). |
| `temperature`              | Real       | Sampling temperature between 0 and 1. Not sent when not set: the provider default is used.        |
| `filename`                 | Text       | The file name sent to the server, ie. `"audio.wav"`: its extension tells the audio format. By default the name of the file, or for a blob `audio.<format>` with the format deduced from its signature. |

### response_format

The following transcript output formats are supported by OpenAI, depending on the model:

| Format          | Description                                              | Result property to use |
|-----------------|----------------------------------------------------------|------------------------|
| `json`          | Simple JSON with transcribed text.                       | `text`, `transcription`|
| `text`          | Plain text output.                                       | `text`, `textContent`  |

### language

Providing the input language in ISO-639-1 format can improve accuracy and reduce latency.

Common language codes:
- `en` - English
- `fr` - French
- `es` - Spanish
- `de` - German
- `it` - Italian
- `pt` - Portuguese
- `zh` - Chinese
- `ja` - Japanese

## Example

Basic transcription:

```4d
var $params:=cs.AIKit.OpenAIAudioTranscriptionParameters.new({language: "en"})
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; $params)
```

With words to expect:

```4d
var $params:=cs.AIKit.OpenAIAudioTranscriptionParameters.new({keywords: ["4D"; "AIKit"]; languages: ["en"; "fr"]})
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; $params)
```

Plain text:

```4d
var $params:=cs.AIKit.OpenAIAudioTranscriptionParameters.new({response_format: "text"})
var $result:=$client.audio.transcriptions.create($audioFile; "gpt-transcribe"; $params)

var $text:=$result.textContent
```

## See also

- [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md)
- [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md)
- [OpenAIAudioTranscription](OpenAIAudioTranscription.md)
