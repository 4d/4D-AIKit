// API resource for the transcriptions (speech-to-text)
// https://developers.openai.com/api/reference/resources/audio/subresources/transcriptions

Class extends OpenAIAPIResource

Class constructor($client : cs:C1710.OpenAI)
	Super:C1705($client)

/*
* Transcribe audio into the input language (speech-to-text).
*
* @param $file {4D.File|4D.Blob} The audio file to transcribe (required)
* @param $model {Text} The transcription model (required)
* @param $parameters {cs.OpenAIAudioTranscriptionParameters} Optional parameters including language, response_format, temperature
* @return {cs.OpenAIAudioTranscriptionResult} Result containing the transcription text
* @throws Error if file is not 4D.File or 4D.Blob, or if model is empty
*/
Function create($file : Variant; $model : Text; $parameters : cs:C1710.OpenAIAudioTranscriptionParameters) : cs:C1710.OpenAIAudioTranscriptionResult

	If (Not:C34(OB Instance of:C1731($parameters; cs:C1710.OpenAIAudioTranscriptionParameters)))
		$parameters:=cs:C1710.OpenAIAudioTranscriptionParameters.new($parameters)
	End if

	If (Bool:C1537($parameters.stream) && Not:C34($parameters._isStreaming()))
		throw:C1805(1; "Expected an `onData` callback when `stream` is True")
	End if

	// the server reads the audio format from the extension of the file name
	var $filename : Text:=(($parameters.format#Null:C1517) && (Length:C16(String:C10($parameters.format))>0)) ? ("audio."+$parameters.format) : ""
	var $part:=cs:C1710._AudioUtils.me.filePart($file; $filename)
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
