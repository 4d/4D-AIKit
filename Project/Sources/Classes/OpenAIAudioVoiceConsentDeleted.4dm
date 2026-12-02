// Deletion status of a consent recording

// The ID of the deleted consent recording
property id : Text

// Whether the consent recording was successfully deleted
property deleted : Boolean

// The object type, which is always "audio.voice_consent"
property object : Text

Class constructor($object : Object)
	If ($object=Null)
		return 
	End if 
	var $key : Text
	For each ($key; $object)
		This[$key]:=$object[$key]
	End for each 
