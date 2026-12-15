// API resource for the speech generation (text-to-speech)
// https://developers.openai.com/api/reference/resources/audio/subresources/speech

Class extends OpenAIAPIResource

Class constructor($client : cs:C1710.OpenAI)
	Super:C1705($client)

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
Function create($input : Text; $model : Text; $voice : Variant; $parameters : cs:C1710.OpenAIAudioSpeechParameters) : cs:C1710.OpenAIAudioSpeechResult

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
			If (($voice.id=Null:C1517) || (Length:C16(String:C10($voice.id))=0))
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
