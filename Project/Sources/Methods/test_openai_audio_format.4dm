//%attributes = {"invisible":true}
// Test what is sent and how the responses are read, without any server.
var $client:=cs:C1710.OpenAI.new("key"; "http://127.0.0.1:1/v1")

// MARK:- parameters: nothing sent by default
var $transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new().body()
ASSERT:C1129(OB Is empty:C1297($transcriptionBody); "No default transcription parameters: "+JSON Stringify:C1217($transcriptionBody))
var $speechBody:=cs:C1710.OpenAIAudioSpeechParameters.new().body()
ASSERT:C1129(OB Is empty:C1297($speechBody); "No default speech parameters: "+JSON Stringify:C1217($speechBody))

// MARK:- parameters: a zero temperature is a value
$transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new({temperature: 0}).body()
ASSERT:C1129($transcriptionBody.temperature=0; "Zero temperature must be sent")
ASSERT:C1129(OB Is defined:C1231($transcriptionBody; "temperature"); "Zero temperature must be defined")

// MARK:- parameters: no client side limit, the server knows them (a local server could have others)
var $long:="x"*5000
$speechBody:=cs:C1710.OpenAIAudioSpeechParameters.new({instructions: $long; response_format: "custom"; speed: 10}).body()
ASSERT:C1129($speechBody.instructions=$long; "Long instructions must be sent")
ASSERT:C1129($speechBody.response_format="custom"; "Unknown response_format must be sent")
ASSERT:C1129($speechBody.speed=10; "Speed is not limited on client side")

// MARK:- parameters: format is not a body field
$transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new({format: "wav"}).body()
ASSERT:C1129(Not:C34(OB Is defined:C1231($transcriptionBody; "format")); "format must not be sent as a field")
ASSERT:C1129(Not:C34(OB Is defined:C1231($transcriptionBody; "filename")); "filename must not be sent as a field")
$transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new({}).body()
ASSERT:C1129(Not:C34(OB Is defined:C1231($transcriptionBody; "temperature")); "temperature not set must not be sent")
$transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new({temperature: 0}).body()
ASSERT:C1129($transcriptionBody.temperature=0; "temperature 0 is sent when set")

// MARK:- multipart encoding
$transcriptionBody:=cs:C1710.OpenAIAudioTranscriptionParameters.new({\
keywords: ["AC-42"; "é"]; languages: ["fr"]; timestamp_granularities: ["word"; "segment"]; include: ["logprobs"]; \
known_speaker_names: ["agent"]; known_speaker_references: ["data:audio/wav;base64,AAA"]; \
chunking_strategy: {type: "server_vad"; threshold: 0.5; silence_duration_ms: 200}; \
temperature: 0.25; stream: True:C214; language: "fr"}).body()

var $form:=Convert to text:C1012($client._formData($transcriptionBody; {}; "BOUNDARY"); "UTF-8")

var $field:=Formula:C1597(Position:C15("--BOUNDARY\r\nContent-Disposition: form-data; name=\""+$2+"\"\r\n\r\n"+$3+"\r\n"; $1; *)>0)
ASSERT:C1129($field.call(Null:C1517; $form; "keywords[]"; "AC-42"); "First value of collection: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "keywords[]"; "é"); "Second value of collection, in utf8: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "languages[]"; "fr"); "languages: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "timestamp_granularities[]"; "word"); "timestamp_granularities word: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "timestamp_granularities[]"; "segment"); "timestamp_granularities segment: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "include[]"; "logprobs"); "include: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "known_speaker_names[]"; "agent"); "known_speaker_names: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "known_speaker_references[]"; "data:audio/wav;base64,AAA"); "known_speaker_references: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "chunking_strategy[type]"; "server_vad"); "Nested text: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "chunking_strategy[threshold]"; "0.5"); "Nested real, with a dot: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "chunking_strategy[silence_duration_ms]"; "200"); "Nested integer value: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "temperature"; "0.25"); "Real, with a dot: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "stream"; "true"); "Boolean in lowercase: "+$form)
ASSERT:C1129($field.call(Null:C1517; $form; "language"; "fr"); "Text: "+$form)
ASSERT:C1129(Position:C15("--BOUNDARY--"; $form)>0; "Closing boundary: "+$form)

// MARK:- file name of a blob: from its signature
var $bytes : Blob
var $name:=Formula:C1597(cs:C1710._AudioUtils.me.filename($1))

TEXT TO BLOB:C554("RIFF....WAVEfmt "; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.wav"; "wav signature")
TEXT TO BLOB:C554("OggS...."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.ogg"; "ogg signature")
TEXT TO BLOB:C554("fLaC...."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.flac"; "flac signature")
TEXT TO BLOB:C554("....ftypM4A "; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.m4a"; "m4a signature")
TEXT TO BLOB:C554("ID3...."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "mp3 signature")
SET BLOB SIZE:C606($bytes; 4)
$bytes{0}:=0x001A
$bytes{1}:=0x0045
$bytes{2}:=0x00DF
$bytes{3}:=0x00A3
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.webm"; "webm signature")

// MARK:- file name of a blob: mp3 when no signature is found
SET BLOB SIZE:C606($bytes; 0)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "empty blob")
SET BLOB SIZE:C606($bytes; 1)
$bytes{0}:=0x001A
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "blob under 2 bytes")
TEXT TO BLOB:C554("RIF"; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "truncated wav signature")
TEXT TO BLOB:C554("riff...."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "signature is case sensitive")
TEXT TO BLOB:C554(".RIFF..."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "wav signature only at offset 0")
TEXT TO BLOB:C554("ftyp...."; $bytes; UTF8 text without length:K22:17)
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "m4a signature only at offset 4")
SET BLOB SIZE:C606($bytes; 2)
$bytes{0}:=0x00FF
$bytes{1}:=0x00FB
ASSERT:C1129($name.call(Null:C1517; 4D:C1709.Blob.new($bytes))="audio.mp3"; "MPEG frame sync")

// MARK:- file part: blob, Blob, File, or Null
TEXT TO BLOB:C554("OggS...."; $bytes; UTF8 text without length:K22:17)
var $part:=cs:C1710._AudioUtils.me.filePart($bytes; "")
ASSERT:C1129(OB Instance of:C1731($part.file; 4D:C1709.Blob); "Blob is converted to 4D.Blob")
ASSERT:C1129($part.filename="audio.ogg"; "Blob filename from signature: "+$part.filename)
$part:=cs:C1710._AudioUtils.me.filePart(4D:C1709.Blob.new($bytes); "voice.opus")
ASSERT:C1129($part.filename="voice.opus"; "Given filename wins over signature: "+$part.filename)
$part:=cs:C1710._AudioUtils.me.filePart(File:C1566("/PACKAGE/sample.wav"); "")
ASSERT:C1129($part.filename="sample.wav"; "File keeps its name: "+$part.filename)
$part:=cs:C1710._AudioUtils.me.filePart(File:C1566("/PACKAGE/sample.mp3"); "sample.wav")
ASSERT:C1129($part.filename="sample.wav"; "Given filename wins over the file name: "+$part.filename)
ASSERT:C1129(cs:C1710._AudioUtils.me.filePart("not a file"; "")=Null:C1517; "Text is not a file")

// MARK:- format option: sent as the extension of the file name, with its MIME type
$part:=cs:C1710._AudioUtils.me.filePart(4D:C1709.Blob.new($bytes); "audio.mp3")  // what transcriptions.create() builds for {format: "mp3"}
$form:=Convert to text:C1012($client._formData({}; {file: $part}; "BOUNDARY"); "UTF-8")
ASSERT:C1129(Position:C15("name=\"file\"; filename=\"audio.mp3\""; $form)>0; "format replaces the format deduced from the blob: "+$form)
ASSERT:C1129(Position:C15("Content-Type: audio/mpeg"; $form)>0; "MIME type of the format: "+$form)
ASSERT:C1129(cs:C1710._AudioUtils.me.filePart({}; "")=Null:C1517; "Object is not a file")

// MARK:- required arguments
var $thrown:=False:C215
Try
	$client.audio.speech.create(""; "model"; "voice")
Catch
	$thrown:=True:C214
End try
ASSERT:C1129($thrown; "Empty input must throw")

$thrown:=False:C215
Try
	$client.audio.speech.create("input"; "model"; {name: "no id"})
Catch
	$thrown:=True:C214
End try
ASSERT:C1129($thrown; "Custom voice without id must throw")

$thrown:=False:C215
Try
	$client.audio.transcriptions.create("not a file"; "model")
Catch
	$thrown:=True:C214
End try
ASSERT:C1129($thrown; "Bad file type must throw")

// MARK:- stream needs an onData callback
var $streamError : Text
var $transcriptionParams : Object
For each ($transcriptionParams; [{stream: True:C214}; {stream: True:C214; onTerminate: Formula:C1597(True:C214)}; {stream: True:C214; formula: Formula:C1597(True:C214)}])
	$streamError:=""
	Try
		$client.audio.transcriptions.create(4D:C1709.Blob.new($bytes); "model"; $transcriptionParams)
	Catch
		$streamError:=String:C10(Last errors:C1799.first().message)
	End try
	ASSERT:C1129($streamError="Expected an `onData` callback when `stream` is True"; "stream without onData must throw: "+JSON Stringify:C1217($transcriptionParams)+" "+$streamError)
End for each

var $streamParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new({stream: True:C214; onData: Formula:C1597(True:C214)})
ASSERT:C1129($streamParams._isAsync(); "stream with onData only is asynchronous")
ASSERT:C1129(cs:C1710.OpenAIAudioTranscriptionParameters.new($streamParams)._isAsync(); "onData is kept when copying a parameters object")
ASSERT:C1129(Not:C34(cs:C1710.OpenAIAudioTranscriptionParameters.new({onData: Formula:C1597(True:C214)})._isAsync()); "onData without stream is not asynchronous")

// MARK:- a file not on disk throws the 4D file error, before any request
var $missingFile:=File:C1566("/PACKAGE/aikit_missing_audio.mp3")
var $fileError : Integer
$fileError:=0
Try
	$client.audio.transcriptions.create($missingFile; "model")
Catch
	$fileError:=(Last errors:C1799.query("errCode = 600").length>0) ? 600 : -1
End try
ASSERT:C1129($fileError=600; "Missing file must throw the 4D file error (600) for a transcription: "+String:C10($fileError))

$fileError:=0
Try
	$client.files.create($missingFile; "user_data")
Catch
	$fileError:=(Last errors:C1799.query("errCode = 600").length>0) ? 600 : -1
End try
ASSERT:C1129($fileError=600; "Missing file must throw the 4D file error (600) for a file upload: "+String:C10($fileError))

// MARK:- speech result
var $audio : Blob
TEXT TO BLOB:C554("ID3 audio"; $audio; UTF8 text without length:K22:17)

var $speech:=cs:C1710.OpenAIAudioSpeechResult.new()
var $headers:={}
$headers["content-type"]:="audio/mpeg"
$speech.request:={response: {status: 200; headers: $headers; rawHeaders: $headers; body: 4D:C1709.Blob.new($audio)}}
ASSERT:C1129($speech.asBlob().size=BLOB size:C605($audio); "Speech blob")
ASSERT:C1129($speech.mimeType="audio/mpeg"; "MIME type from a lowercase header: "+$speech.mimeType)

$speech:=cs:C1710.OpenAIAudioSpeechResult.new()
$headers:={}
$headers["content-type"]:="application/json"
$speech.request:={response: {status: 401; headers: $headers; body: {error: {message: "bad key"}}}}
ASSERT:C1129($speech.asBlob()=Null:C1517; "No blob on API error")
ASSERT:C1129(Not:C34($speech.saveToDisk(Folder:C1567(Temporary folder:C486; fk platform path:K87:2).file("aikit_no_audio.mp3"))); "Nothing to save on API error")

$speech:=cs:C1710.OpenAIAudioSpeechResult.new()
ASSERT:C1129($speech.asBlob()=Null:C1517; "No blob without response")
ASSERT:C1129($speech.mimeType=""; "No MIME type without response")

// MARK:- transcription result: json
var $transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: {}; body: {text: "bonjour"; languages: [{code: "fr"}]; usage: {type: "tokens"; total_tokens: 3}}}}
ASSERT:C1129($transcript.text="bonjour"; "json text")
ASSERT:C1129($transcript.transcription.languages[0].code="fr"; "json languages")
ASSERT:C1129($transcript.usage.total_tokens=3; "json usage")

// MARK:- transcription result: plain text, in text and in blob
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: {}; body: "bonjour\n"}}
ASSERT:C1129($transcript.text="bonjour"; "text format, without its line feed: ["+$transcript.text+"]")
ASSERT:C1129($transcript.textContent="bonjour\n"; "raw text format")
ASSERT:C1129($transcript.transcription=Null:C1517; "No transcription object with text format")

TEXT TO BLOB:C554("1\n00:00:00,000 --> 00:00:01,000\nbonjour é\n"; $audio; UTF8 text without length:K22:17)
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: {}; body: 4D:C1709.Blob.new($audio)}}
ASSERT:C1129(Position:C15("bonjour é"; $transcript.text)>0; "srt in a blob: "+$transcript.text)
ASSERT:C1129($transcript.transcription=Null:C1517; "No transcription object from a blob")

// MARK:- transcription result: no data on error
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 500; headers: {}; body: "<html>Bad gateway</html>"}}
ASSERT:C1129($transcript.text=""; "No text on API error: "+$transcript.text)
ASSERT:C1129($transcript.transcription=Null:C1517; "No transcription on API error")

$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
ASSERT:C1129($transcript.text=""; "No text without response")
ASSERT:C1129($transcript.textContent=""; "No text content without response")
ASSERT:C1129($transcript.transcription=Null:C1517; "No transcription without response")

// MARK:- the model of a multipart request goes through the provider resolution
TEXT TO BLOB:C554("RIFF"; $audio; UTF8 text without length:K22:17)
var $aliased:=cs:C1710.OpenAI.new("key")
$aliased.maxRetries:=0
$aliased._providers._providers:={providers: {local: {baseURL: "http://127.0.0.1:1/local/v1"; apiKey: "localkey"}}; models: {myWhisper: {provider: "local"; model: "whisper"}}}

var $aliasResult:=$aliased.audio.transcriptions.create(4D:C1709.Blob.new($audio); "local:whisper")
ASSERT:C1129($aliasResult.request.url="http://127.0.0.1:1/local/v1/audio/transcriptions"; "provider:model must use provider URL: "+$aliasResult.request.url)
ASSERT:C1129($aliasResult.request.headers.Authorization="Bearer localkey"; "provider:model must use provider key")

$aliasResult:=$aliased.audio.transcriptions.create(4D:C1709.Blob.new($audio); "myWhisper")
ASSERT:C1129($aliasResult.request.url="http://127.0.0.1:1/local/v1/audio/transcriptions"; "alias must use provider URL: "+$aliasResult.request.url)

// MARK:- no response, no crash
ASSERT:C1129(Not:C34($aliasResult.success); "Connection must fail")
ASSERT:C1129($aliasResult.text=""; "No text when connection failed")
ASSERT:C1129($aliasResult.transcription=Null:C1517; "No transcription when connection failed")

// MARK:- stream: the event class depends on the parameters
ASSERT:C1129(cs:C1710.OpenAIParameters.new()._streamResultClass()=cs:C1710.OpenAIStreamResult; "Default stream event class")
ASSERT:C1129(cs:C1710.OpenAIChatCompletionsParameters.new()._streamResultClass()=cs:C1710.OpenAIChatCompletionsStreamResult; "Chat stream event class")
ASSERT:C1129(cs:C1710.OpenAIAudioTranscriptionParameters.new()._streamResultClass()=cs:C1710.OpenAIAudioTranscriptionStreamResult; "Transcription stream event class")

// MARK:- stream: typed events of a transcription (payloads of the real OpenAI stream, gpt-transcribe)
var $event:=cs:C1710.OpenAIAudioTranscriptionStreamResult.new(Null:C1517; "data: {\"type\":\"transcript.text.delta\",\"delta\":\"This\",\"logprobs\":[{\"token\":\"This\",\"logprob\":0.0,\"bytes\":[84,104,105,115]}]}"; False:C215)
ASSERT:C1129(OB Instance of:C1731($event; cs:C1710.OpenAIStreamResult); "A transcription event is a stream result")
ASSERT:C1129($event.success; "Delta event decoded")
ASSERT:C1129($event.type="transcript.text.delta"; "Delta type: "+$event.type)
ASSERT:C1129($event.delta="This"; "Delta text: "+$event.delta)
ASSERT:C1129($event.text=""; "No complete text in a delta")
ASSERT:C1129(Not:C34($event.done); "A delta is not the last event")
ASSERT:C1129($event.logprobs[0].token="This"; "Delta logprobs")
ASSERT:C1129($event.segmentId=""; "No segment without diarization")

$event:=cs:C1710.OpenAIAudioTranscriptionStreamResult.new(Null:C1517; "data: {\"type\":\"transcript.text.done\",\"text\":\"This audio file\",\"usage\":{\"type\":\"duration\",\"seconds\":5},\"languages\":[{\"code\":\"en\"}]}"; False:C215)
ASSERT:C1129($event.done; "Done event")
ASSERT:C1129($event.text="This audio file"; "Complete text in the done event: "+$event.text)
ASSERT:C1129($event.delta=""; "No delta in the done event")
ASSERT:C1129($event.languages[0].code="en"; "Languages in the done event")
ASSERT:C1129($event.usage.seconds=5; "Usage in the done event")

$event:=cs:C1710.OpenAIAudioTranscriptionStreamResult.new(Null:C1517; "data: {\"type\":\"transcript.text.delta\",\"delta\":\"Hi\",\"segment_id\":\"seg_1\"}"; False:C215)
ASSERT:C1129($event.segmentId="seg_1"; "Segment of a diarized delta: "+$event.segmentId)
$event:=cs:C1710.OpenAIAudioTranscriptionStreamResult.new(Null:C1517; "data: {\"type\":\"transcript.text.segment\",\"id\":\"seg_2\",\"speaker\":\"A\",\"start\":0,\"end\":1.5,\"text\":\"Hi there\"}"; False:C215)
ASSERT:C1129(($event.segmentId="seg_2") && ($event.text="Hi there") && ($event.data.speaker="A"); "Segment event: "+JSON Stringify:C1217($event.data))

// MARK:- stream: the chat chunks are still chat chunks
var $chatChunk:=cs:C1710.OpenAIChatCompletionsStreamResult.new(Null:C1517; "data: {\"object\":\"chat.completion.chunk\",\"choices\":[{\"index\":0,\"delta\":{\"content\":\"Hi\"}}]}"; False:C215)
ASSERT:C1129(OB Instance of:C1731($chatChunk; cs:C1710.OpenAIStreamResult); "A chat chunk is a stream result")
ASSERT:C1129($chatChunk.choices.length=1; "Chat chunk choices: "+JSON Stringify:C1217($chatChunk.data))

// MARK:- stream: the transcription result reads the event stream (onTerminate)
var $sse : Text:="data: {\"type\":\"transcript.text.delta\",\"delta\":\"This\"}\r\n\r\n"+\
"data: {\"type\":\"transcript.text.delta\",\"delta\":\" audio\"}\r\n\r\n"+\
"data: {\"type\":\"transcript.text.done\",\"text\":\"This audio\",\"usage\":{\"type\":\"duration\",\"seconds\":5},\"languages\":[{\"code\":\"en\"}]}\r\n\r\n"+\
"data: [DONE]\r\n\r\n"
$headers:={}
$headers["content-type"]:="text/event-stream; charset=utf-8"
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: $headers; body: $sse}}
ASSERT:C1129($transcript.success; "Streamed transcription")
ASSERT:C1129($transcript.text="This audio"; "Complete text from the done event: "+$transcript.text)
ASSERT:C1129($transcript.transcription.languages[0].code="en"; "Languages from the done event")
ASSERT:C1129($transcript.usage.seconds=5; "Usage from the done event")
ASSERT:C1129($transcript.errors.length=0; "No error: "+JSON Stringify:C1217($transcript.errors))
ASSERT:C1129($transcript.textContent=$sse; "textContent is the raw event stream")

// the stream was cut before its done event: the text received so far
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: $headers; body: Substring:C12($sse; 1; Position:C15("data: {\"type\":\"transcript.text.done\""; $sse)-1)}}
ASSERT:C1129($transcript.text="This audio"; "Text of the deltas when the done event is missing: "+$transcript.text)

// a server that does not send the content type
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: {}; body: $sse}}
ASSERT:C1129($transcript.text="This audio"; "Event stream detected from the body: "+$transcript.text)

// some packets could not be decoded during the stream
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 200; headers: $headers; body: $sse}}
$transcript._streamErrors:=[{message: "Unexpected stream data"}]
ASSERT:C1129($transcript.success && ($transcript.errors.length=1); "Stream errors are reported, with success: "+JSON Stringify:C1217($transcript.errors))

// the server refuses the request: a json error, not an event stream
$headers:={}
$headers["content-type"]:="application/json; charset=utf-8"
$transcript:=cs:C1710.OpenAIAudioTranscriptionResult.new()
$transcript.request:={response: {status: 404; headers: $headers; body: "{\"error\":{\"message\":\"The model `bad-model` does not exist\",\"type\":\"invalid_request_error\",\"code\":\"model_not_found\"}}"}}
ASSERT:C1129(Not:C34($transcript.success) && ($transcript.text="") && ($transcript.transcription=Null:C1517); "No text on a stream error")
ASSERT:C1129($transcript.errors.length=1; "The error of the server: "+JSON Stringify:C1217($transcript.errors))
