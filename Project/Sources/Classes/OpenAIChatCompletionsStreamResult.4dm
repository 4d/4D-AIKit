// A chunk of a streamed chat completion: its choices hold delta messages.

Class extends OpenAIStreamResult

Class constructor($request : 4D:C1709.HTTPRequest; $body : Variant; $terminated : Boolean)
	Super:C1705($request; $body; $terminated)

	// Return a choice data, with a delta message.
Function get choice : cs:C1710.OpenAIChoice
	var $body:=This:C1470.data
	If (($body=Null:C1517) || (Not:C34(Value type:C1509($body.choices)=Is collection:K8:32)))
		return Null:C1517
	End if 
	If ($body.choices.length=0)
		return Null:C1517
	End if 
	
	return cs:C1710.OpenAIChoice.new($body.choices.first())
	
	// Return choices data, with delta messages.
Function get choices : Collection
	var $body:=This:C1470.data
	
	Case of 
		: ($body=Null:C1517)
			return []
		: (Value type:C1509($body.choices)=Is collection:K8:32)
			return $body.choices.map(Formula:C1597(cs:C1710.OpenAIChoice.new($1.value)))
		Else 
			return []
	End case
