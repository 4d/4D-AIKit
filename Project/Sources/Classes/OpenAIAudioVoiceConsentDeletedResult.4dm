// Result class for the deletion of a consent recording
Class extends OpenAIResult

/*
* Returns the deletion status from the API response
* @return {cs.OpenAIAudioVoiceConsentDeleted} The deletion status, or Null if invalid response
*/
Function get deleted : cs.OpenAIAudioVoiceConsentDeleted
	var $body:=This._objectBody()
	If (($body=Null) || ($body.error#Null) || (Not(This.success)))
		return Null
	End if 
	
	return cs.OpenAIAudioVoiceConsentDeleted.new($body)
