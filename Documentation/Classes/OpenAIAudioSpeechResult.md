# OpenAIAudioSpeechResult

The `OpenAIAudioSpeechResult` class handles the response from text-to-speech generation requests.

## Inherits

- [OpenAIResult](OpenAIResult.md)

## Computed properties

| Property   | Type   | Description                                                  |
|------------|--------|--------------------------------------------------------------|
| `mimeType` | Text   | Returns the content type of the response, ie. `audio/mpeg`. |

## Functions

### asBlob()

**asBlob**() : 4D.Blob

Returns the generated audio as a blob, or `Null` if there is no audio, ie. if the request fails.

| Parameter      | Type     | Description                    |
|----------------|----------|--------------------------------|
| Function result| 4D.Blob  | The audio data as a blob, or `Null`. |

#### Example

```4d
var $result:=$client.audio.speech.create("Hello world"; "speech"; "alloy")

var $blob:=$result.asBlob()
```

---

### saveToDisk()

**saveToDisk**(*file* : 4D.File) : Boolean

Saves the generated audio to disk.

| Parameter      | Type      | Description                                    |
|----------------|-----------|------------------------------------------------|
| *file*         | 4D.File   | The file where the audio will be saved.        |
| Function result| Boolean   | Returns `True` if the audio is successfully saved, `False` if there is no audio. |

#### Example

```4d
var $result:=$client.audio.speech.create("Welcome to our application"; "speech"; "nova")

If ($result.success)
    var $saved:=$result.saveToDisk(Folder(fk desktop folder).file("welcome.mp3"))
    If ($saved)
        ALERT("Audio saved successfully!")
    End if
End if
```

With custom format:

```4d
var $params:=cs.AIKit.OpenAIAudioSpeechParameters.new({response_format: "wav"})
var $result:=$client.audio.speech.create("Test audio"; "speech"; "echo"; $params)

$result.saveToDisk(Folder(fk desktop folder).file("test.wav"))
```

## See also

- [OpenAIAudioAPI](OpenAIAudioAPI.md)
- [OpenAIAudioSpeechParameters](OpenAIAudioSpeechParameters.md)
