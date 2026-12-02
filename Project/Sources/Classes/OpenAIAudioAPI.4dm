// API resource for OpenAI Audio endpoints
// Supports text-to-speech and speech-to-text (transcription)

// The text-to-speech voices: create, delete and list
property voices : cs:C1710.OpenAIAudioVoicesAPI

// The consent recordings needed to create a voice from an audio sample
property voiceConsents : cs:C1710.OpenAIAudioVoiceConsentsAPI

Class extends OpenAIAPIResource

Class constructor($client : cs:C1710.OpenAI)
	Super:C1705($client)
	This:C1470.voices:=cs:C1710.OpenAIAudioVoicesAPI.new($client)
	This:C1470.voiceConsents:=cs:C1710.OpenAIAudioVoiceConsentsAPI.new($client)

/*
* Generate audio from input text (text-to-speech).
*
* @param $input {Text} The text to generate audio for (required)
* @param $model {Text} The TTS model to use (required)
* @param $voice {Text|Object} A voice name, or a custom voice reference as {id: "voice_1234"} (required)
* @param $parameters {cs.OpenAIAudioSpeechParameters} Optional parameters including response_format, speed, instructions
* @return {cs.OpenAIAudioSpeechResult} Result containing the generated audio
* @throws Error if input, model or voice is empty
*/
Function speech($input : Text; $model : Text; $voice : Variant; $parameters : cs:C1710.OpenAIAudioSpeechParameters) : cs:C1710.OpenAIAudioSpeechResult

	If (Length:C16($input)=0)
		throw:C1805(1; "Expected a non-empty value for `input`")
	End if

	If (Length:C16($model)=0)
		throw:C1805(1; "Expected a non-empty value for `model`")
	End if

	Case of
		: (Value type:C1509($voice)=Is text:K8:3)
			If (Length:C16($voice)=0)
				throw:C1805(1; "Expected a non-empty value for `voice`")
			End if
		: (Value type:C1509($voice)=Is object:K8:27)
			If (Length:C16(String:C10($voice.id))=0)
				throw:C1805(1; "Expected an `id` for the custom `voice`")
			End if
		Else
			throw:C1805(1; "Expected a Text or an Object for `voice`")
	End case

	If (Not:C34(OB Instance of:C1731($parameters; cs:C1710.OpenAIAudioSpeechParameters)))
		$parameters:=cs:C1710.OpenAIAudioSpeechParameters.new($parameters)
	End if

	var $body : Object
	$body:=$parameters.body()
	$body.input:=$input
	$body.model:=$model
	$body.voice:=$voice

	return This:C1470._client._post("/audio/speech"; $body; $parameters; cs:C1710.OpenAIAudioSpeechResult)

/*
* Transcribe audio into the input language (speech-to-text).
*
* @param $file {4D.File|4D.Blob} The audio file to transcribe (required)
* @param $model {Text} The transcription model (required)
* @param $parameters {cs.OpenAIAudioTranscriptionParameters} Optional parameters including language, response_format, temperature
* @return {cs.OpenAIAudioTranscriptionResult} Result containing the transcription text
* @throws Error if file is not 4D.File or 4D.Blob, or if model is empty
*/
Function transcription($file : Variant; $model : Text; $parameters : cs:C1710.OpenAIAudioTranscriptionParameters) : cs:C1710.OpenAIAudioTranscriptionResult

	If (Not:C34(OB Instance of:C1731($parameters; cs:C1710.OpenAIAudioTranscriptionParameters)))
		$parameters:=cs:C1710.OpenAIAudioTranscriptionParameters.new($parameters)
	End if

	If (Bool:C1537($parameters.stream))
		ASSERT:C1129($parameters._isAsync(); "When streaming you must provide a formula")
	End if

	var $part:=cs:C1710._AudioUtils.me.filePart($file; String:C10($parameters["filename"]))
	If ($part=Null:C1517)
		throw:C1805(1; "Expected a non-empty value for `file` (must be 4D.File or 4D.Blob/Blob)")
	End if

	If (Length:C16($model)=0)
		throw:C1805(1; "Expected a non-empty value for `model`")
	End if

	var $body : Object
	$body:=$parameters.body()
	$body.model:=$model

	return This:C1470._client._postFiles("/audio/transcriptions"; $body; {file: $part}; $parameters; cs:C1710.OpenAIAudioTranscriptionResult)
