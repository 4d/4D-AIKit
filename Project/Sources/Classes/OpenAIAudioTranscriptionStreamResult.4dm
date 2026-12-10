// An event of a streamed transcription, received by `onData`.
// https://developers.openai.com/api/reference/resources/audio/subresources/transcriptions/methods/create

Class extends OpenAIStreamResult

Class constructor($request : 4D:C1709.HTTPRequest; $body : Variant; $terminated : Boolean)
	Super:C1705($request; $body; $terminated)

// The type of the event: "transcript.text.delta", "transcript.text.done", or "transcript.text.segment" (diarized_json format)
Function get type : Text
	return (This:C1470.data=Null:C1517) ? "" : String:C10(This:C1470.data.type)

	// The piece of text added by a "transcript.text.delta" event. Empty for the other events.
Function get delta : Text
	return (This:C1470.data=Null:C1517) ? "" : String:C10(This:C1470.data.delta)

	// The complete text of a "transcript.text.done" event, or the text of a "transcript.text.segment" event. Empty for a delta.
Function get text : Text
	return (This:C1470.data=Null:C1517) ? "" : String:C10(This:C1470.data.text)

	// The log probabilities of the tokens, with include containing "logprobs". Null otherwise.
Function get logprobs : Collection
	return (This:C1470.data=Null:C1517) ? Null:C1517 : This:C1470.data.logprobs

	// The languages detected in the audio, as a collection of {code}, in the "transcript.text.done" event. Null otherwise.
Function get languages : Collection
	return (This:C1470.data=Null:C1517) ? Null:C1517 : This:C1470.data.languages

	// The identifier of the diarized segment of a delta, or of a "transcript.text.segment" event. Empty otherwise.
Function get segmentId : Text
	If (This:C1470.data=Null:C1517)
		return ""
	End if
	return (String:C10(This:C1470.data.type)="transcript.text.segment") ? String:C10(This:C1470.data.id) : String:C10(This:C1470.data.segment_id)

	// True for the last event, "transcript.text.done": it holds the complete text and the usage.
Function get done : Boolean
	return This:C1470.type="transcript.text.done"
