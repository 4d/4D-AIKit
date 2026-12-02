# OpenAIAudioSpeechAPI

The `OpenAIAudioSpeechAPI` generates audio from text (text-to-speech).

It is available with `$client.audio.speech`.

https://developers.openai.com/api/reference/resources/audio/subresources/speech

## Functions

### create()

**create**(*input* : Text; *model* : Text; *voice* : Text or Object; *parameters* : OpenAIAudioSpeechParameters) : OpenAIAudioSpeechResult

Generates audio from input text (text-to-speech).

| Parameter      | Type                                                     | Description                                                        |
|----------------|----------------------------------------------------------|--------------------------------------------------------------------|
| *input*        | Text                                                     | The text to generate audio for. OpenAI accepts up to 4096 characters. |
| *model*        | Text                                                     | The model ID, `provider:model`, or a [model alias](../provider-model-aliases.md). |
| *voice*        | Text or Object                                           | The name of the voice, or a custom voice as `{id: "voice_1234"}`.  |
| *parameters*   | [OpenAIAudioSpeechParameters](OpenAIAudioSpeechParameters.md) | Optional parameters for speech generation.                    |
| Function result| [OpenAIAudioSpeechResult](OpenAIAudioSpeechResult.md)    | The result containing the generated audio.                         |

An error is thrown if *input*, *model* or *voice* is empty. The other limits are checked by the server, which then returns an [error](OpenAIError.md) in the result: they depend on the model and on the server.

> [!NOTE]
> OpenAI shuts down all the models of `/audio/speech` (`tts-1`, `tts-1-hd`, `gpt-4o-mini-tts`) on January 6, 2027. The endpoint itself stays: `speech.create()` works with any model a server provides on it. The examples use a [model alias](../provider-model-aliases.md) named `speech`, defined in `AIProviders.json`, so that the model can change without changing the code.

#### Available Voices

`alloy`, `ash`, `ballad`, `cedar`, `coral`, `echo`, `fable`, `marin`, `nova`, `onyx`, `sage`, `shimmer`, `verse`

Get them, or the ones of another server, with [voices.list()](OpenAIAudioVoicesAPI.md#list). See also [Listing voices](../audio-voices.md).

https://developers.openai.com/api/reference/resources/audio/subresources/speech/methods/create

#### Example

```4d
var $result:=$client.audio.speech.create("Hello, welcome to 4D AIKit!"; "speech"; "alloy")  // "speech": model alias

If ($result.success)
    $result.saveToDisk(Folder(fk desktop folder).file("welcome.mp3"))
End if
```

With parameters:

```4d
var $params:=cs.AIKit.OpenAIAudioSpeechParameters.new({response_format: "wav"; speed: 1.2})
var $result:=$client.audio.speech.create("Fast speech in WAV format"; "speech"; "nova"; $params)
```

Using instructions (with OpenAI: not available with `tts-1` and `tts-1-hd`):

```4d
var $params:=cs.AIKit.OpenAIAudioSpeechParameters.new({instructions: "Speak in a cheerful and enthusiastic tone"})
var $result:=$client.audio.speech.create("Welcome to our podcast!"; "speech"; "coral"; $params)
```

Using a [custom voice](https://developers.openai.com/api/docs/guides/custom-voices) that you already created, see [voices.create()](OpenAIAudioVoicesAPI.md#create):

```4d
var $result:=$client.audio.speech.create("Hello"; "speech"; {id: "voice_1234"})
```

## See also

- [OpenAIAudioAPI](OpenAIAudioAPI.md)
- [OpenAIAudioSpeechParameters](OpenAIAudioSpeechParameters.md)
- [OpenAIAudioSpeechResult](OpenAIAudioSpeechResult.md)
- [OpenAIAudioVoicesAPI](OpenAIAudioVoicesAPI.md)
