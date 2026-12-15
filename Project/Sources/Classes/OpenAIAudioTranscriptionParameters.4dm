// Strategy for chunking audio. Can be "auto" or a voice activity detection configuration: {type: "server_vad"; threshold: 0.5}
property chunking_strategy : Variant

// Additional information to include in the response, ie. "logprobs"
property include : Collection

// Words or phrases to guide the transcription (gpt-transcribe)
property keywords : Collection

// List of known speaker names for diarization (up to 4 speakers)
property known_speaker_names : Collection

// Audio samples as data URLs for speaker references (2-10 seconds each)
property known_speaker_references : Collection

// The language of the input audio in ISO-639-1 format (e.g., "en", "fr", "es")
property language : Text

// Possible languages of the input audio in ISO-639-1 format (gpt-transcribe)
property languages : Collection

// Optional text to guide the model's style or continue a previous audio segment
property prompt : Text

// The format of the transcript output, ie. json, text, srt, verbose_json, vtt, diarized_json
property response_format : Text

// Enable streaming of the transcription response. You must provide an onData callback.
property stream : Boolean

// Function to call asynchronously for each event of the stream, with `stream`. /!\ Be sure your current process not die.
property onData : 4D:C1709.Function

// Sampling temperature between 0 and 1. Not sent when negative (default -1): the provider default is used.
property temperature : Real:=-1

// The timestamp granularities to populate, ie. "word" and "segment". Need the response format verbose_json.
property timestamp_granularities : Collection

// The audio format, ie. "wav": replaces the extension of the file or the format deduced from the content of a blob. Not sent as a field.
property format : Text

Class extends OpenAIParameters

Class constructor($object : Object)
	Super:C1705($object)

	If ((This:C1470.onData=Null:C1517) && ($object#Null:C1517) && ($object.onData#Null:C1517))
		This:C1470.onData:=$object.onData
	End if

Function _isAsync() : Boolean
	return Super:C1706._isAsync() || This:C1470._isStreaming()

	// True if the text is received piece by piece: stream with an onData callback.
Function _isStreaming() : Boolean
	return Bool:C1537(This:C1470.stream) && (This:C1470.onData#Null:C1517) && (OB Instance of:C1731(This:C1470.onData; 4D:C1709.Function))

Function _streamResultClass() : 4D:C1709.Class
	return cs:C1710.OpenAIAudioTranscriptionStreamResult

Function body() : Object
	var $body:=Super:C1706.body()

	If (This:C1470.chunking_strategy#Null:C1517)
		$body.chunking_strategy:=This:C1470.chunking_strategy
	End if

	var $key : Text
	For each ($key; ["include"; "keywords"; "known_speaker_names"; "known_speaker_references"; "languages"; "timestamp_granularities"])
		If ((This:C1470[$key]#Null:C1517) && (This:C1470[$key].length>0))
			$body[$key]:=This:C1470[$key]
		End if
	End for each

	If ((This:C1470.language#Null:C1517) && (Length:C16(String:C10(This:C1470.language))>0))
		$body.language:=This:C1470.language
	End if

	If ((This:C1470.prompt#Null:C1517) && (Length:C16(String:C10(This:C1470.prompt))>0))
		$body.prompt:=This:C1470.prompt
	End if

	If ((This:C1470.response_format#Null:C1517) && (Length:C16(String:C10(This:C1470.response_format))>0))
		$body.response_format:=This:C1470.response_format
	End if

	If (This:C1470.stream=True:C214)
		$body.stream:=This:C1470.stream
	End if

	If (This:C1470.temperature>=0)
		$body.temperature:=This:C1470.temperature
	End if

	return $body

