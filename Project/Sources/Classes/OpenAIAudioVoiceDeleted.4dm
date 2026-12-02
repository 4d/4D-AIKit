// Deletion status of a voice

// The ID of the deleted voice
property id : Text

// Whether the voice was successfully deleted
property deleted : Boolean

// The object type, which is always "audio.voice.deleted"
property object : Text

Class constructor($object : Object)
	If ($object=Null)
		return 
	End if 
	var $key : Text
	For each ($key; $object)
		This[$key]:=$object[$key]
	End for each 
