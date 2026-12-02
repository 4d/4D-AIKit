# OpenAIAudioAPI

The `OpenAIAudioAPI` provides functionalities for audio processing using OpenAI's API, including text-to-speech generation and speech-to-text transcription.

https://developers.openai.com/api/reference/resources/audio

> [!WARNING]
> OpenAI has announced the shutdown of these models:
>
> | Shutdown date | Deprecated | OpenAI replacement |
> |---------------|------------|--------------------|
> | January 6, 2027 | `tts-1`, `tts-1-hd`, `gpt-4o-mini-tts` | `gpt-realtime-2.1-mini`, through the Realtime API (not available with `speech.create()`) |
> | February 26, 2027 | `whisper-1`, `gpt-4o-transcribe`, `gpt-4o-mini-transcribe`, `gpt-4o-transcribe-diarize` | `gpt-transcribe`, or `gpt-live-transcribe` through the Realtime API |
>
> The Realtime API is not available in this component. See the [deprecations page](https://developers.openai.com/api/docs/deprecations).
> These dates only concern OpenAI: the same functions keep working with a [local server](#local-servers).

## Properties

| Property         | Type                                                            | Description |
|------------------|-----------------------------------------------------------------|-------------|
| `transcriptions` | [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md) | Transcribe audio or video into text (speech-to-text). |
| `speech`         | [OpenAIAudioSpeechAPI](OpenAIAudioSpeechAPI.md)                 | Generate audio from text (text-to-speech). |
| `voices`         | [OpenAIAudioVoicesAPI](OpenAIAudioVoicesAPI.md)                 | Create and delete the custom voices. |
| `voiceConsents`  | [OpenAIAudioVoiceConsentsAPI](OpenAIAudioVoiceConsentsAPI.md)   | The consent recordings needed to create a voice from an audio sample. |

```4d
var $text:=$client.audio.transcriptions.create(File("/RESOURCES/audio/meeting.mp3"); "gpt-transcribe").text
$client.audio.speech.create("Hello"; "speech"; "alloy").saveToDisk(File("/PACKAGE/hello.mp3"))  // "speech": model alias, see provider-model-aliases.md
```

## Local servers

Set the `baseURL` of the client, or use the [provider and model aliases](../provider-model-aliases.md), to use another server. Tested with:

| Server | baseURL | `transcriptions.create()` | `speech.create()` |
|--------|---------|---------------------------|-------------------|
| [Ollama](https://docs.ollama.com/api/openai-compatibility) | http://127.0.0.1:11434/v1 | ✅ | ✅ |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp/tree/master/examples/server) | http://127.0.0.1:8080/v1 | ✅ | ❌ |

Start `whisper-server` with `--inference-path /v1/audio/transcriptions`, otherwise this URL returns a 404.

```4d
var $client:=cs.AIKit.OpenAI.new({baseURL: "http://127.0.0.1:11434/v1"})  // ollama
var $result:=$client.audio.speech.create("Hello"; "phonon"; "Zoey"; {response_format: "wav"})
```

## See also

- [OpenAIAudioTranscriptionsAPI](OpenAIAudioTranscriptionsAPI.md)
- [OpenAIAudioSpeechAPI](OpenAIAudioSpeechAPI.md)
- [OpenAIAudioVoicesAPI](OpenAIAudioVoicesAPI.md)
- [OpenAIAudioVoiceConsentsAPI](OpenAIAudioVoiceConsentsAPI.md)
- [OpenAIAudioSpeechParameters](OpenAIAudioSpeechParameters.md)
- [OpenAIAudioSpeechResult](OpenAIAudioSpeechResult.md)
- [OpenAIAudioTranscriptionParameters](OpenAIAudioTranscriptionParameters.md)
- [OpenAIAudioTranscriptionResult](OpenAIAudioTranscriptionResult.md)
- [OpenAIAudioTranscription](OpenAIAudioTranscription.md)
