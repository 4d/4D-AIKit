// Singleton with utilities for audio files and blobs
singleton Class constructor
	
	// The audio format of a blob, read from its first bytes: wav, ogg, flac, m4a, webm or mp3.
	// mp3 is the default: ID3 tag and MPEG frame sync are not reliable signatures, and it is the most common.
Function format($blob : 4D:C1709.Blob) : Text
	If ($blob=Null:C1517)
		return "mp3"
	End if 
	
	var $bytes : Blob:=$blob.slice(0; 12)
	var $size : Integer:=BLOB size:C605($bytes)
	
	Case of 
		: (This:C1470._hasSignature($bytes; 0; "RIFF"))
			return "wav"
		: (This:C1470._hasSignature($bytes; 0; "OggS"))
			return "ogg"
		: (This:C1470._hasSignature($bytes; 0; "fLaC"))
			return "flac"
		: (This:C1470._hasSignature($bytes; 4; "ftyp"))
			return "m4a"  // MP4 family
		: ($size<2)
			return "mp3"
		: (($bytes{0}=0x001A) && ($bytes{1}=0x0045))
			return "webm"  // EBML header
	End case 
	
	return "mp3"
	
	// The file name to send an audio blob with: the server identifies the audio format with its extension.
Function filename($blob : 4D:C1709.Blob) : Text
	return "audio."+This:C1470.format($blob)
	
	// The part to send an audio file or blob in a multipart request, Null if it is not one of them.
	// $filename, if any, is the file name sent to the server: its extension tells the audio format.
Function filePart($file : Variant; $filename : Text) : Object
	Case of 
		: (Value type:C1509($file)=Is BLOB)
			$file:=4D:C1709.Blob.new($file)
		: (Value type:C1509($file)#Is object)
			return Null:C1517
		: (OB Instance of:C1731($file; 4D:C1709.File))
			return {file: $file; filename: (Length:C16($filename)>0) ? $filename : $file.fullName}
		: (Not:C34(OB Instance of:C1731($file; 4D:C1709.Blob)))
			return Null:C1517
	End case 
	
	return {file: $file; filename: (Length:C16($filename)>0) ? $filename : This:C1470.filename($file)}
	
	// True if the bytes contain the ASCII signature at the offset (case sensitive).
Function _hasSignature($bytes : Blob; $offset : Integer; $signature : Text) : Boolean
	var $length : Integer:=Length:C16($signature)
	If (BLOB size:C605($bytes)<($offset+$length))
		return False:C215
	End if 
	
	var $index : Integer
	For ($index; 1; $length)
		If ($bytes{$offset+$index-1}#Character code:C91($signature[[$index]]))
			return False:C215
		End if 
	End for 
	
	return True:C214
	