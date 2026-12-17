// Tools of test_openai_audio_cases: callbacks recording, requests rebuilt as the audio API sends them, synthetic responses
// The callbacks of an asynchronous call run in a worker: they record their result here, the test process waits on the signal.

property names : Collection  // name of each recorded callback, in call order
property results : Collection  // result received by each recorded callback
property times : Collection  // Milliseconds of each recorded callback
property signal : 4D:C1709.Signal
property elapsed : Integer  // time taken by the last call(), in ms
property error : Text  // error thrown by the last call()
property done : Boolean  // True when the last call() has returned

shared singleton Class constructor
	
Function init()
	Use (This:C1470)
		This:C1470.names:=New shared collection:C1527()
		This:C1470.results:=New shared collection:C1527()
		This:C1470.times:=New shared collection:C1527()
		This:C1470.signal:=New signal:C1641("audio")
		This:C1470.elapsed:=-1
		This:C1470.error:=""
		This:C1470.done:=False:C215
	End use 
	
	// Record a callback. $last: trigger the signal
Function add($name : Text; $result : Object; $last : Boolean)
	If (($result#Null:C1517) && OB Instance of:C1731($result; cs:C1710.OpenAIResult) && ($result.request#Null:C1517))
		$result._requestSharable()
	End if 
	Use (This:C1470)
		This:C1470.names.push($name)
		This:C1470.times.push(Milliseconds:C459)
		This:C1470.results.push(($result=Null:C1517) ? Null:C1517 : OB Copy:C1225($result; ck shared:K85:29; This:C1470))
	End use 
	If ($last)
		This:C1470.signal.trigger()
	End if 
	
	// Wait for the signal. Not shared: the callbacks must be able to record while waiting.
Function wait($ms : Integer) : Boolean
	return This:C1470.signal.wait($ms/1000)
	
Function count($name : Text) : Integer
	return This:C1470.names.countValues($name)
	
	// The result of the first callback with this name, Null if not called
Function get($name : Text) : Object
	var $index:=This:C1470.names.indexOf($name)
	return ($index<0) ? Null:C1517 : This:C1470.results[$index]
	
	// Position of the first or last call of a callback, -1 if not called
Function first($name : Text) : Integer
	return This:C1470.names.indexOf($name)
	
Function last($name : Text) : Integer
	return This:C1470.names.lastIndexOf($name)
	
	// Run in a worker: call $object[$function] with $arguments, measure the time and catch the error. Trigger the signal if $signal.
Function call($object : Object; $function : Text; $arguments : Collection; $signal : Boolean)
	var $start:=Milliseconds:C459
	var $error : Text
	Try
		$object[$function].apply($object; $arguments)
	Catch
		$error:=(Last errors:C1799.length>0) ? String:C10(Last errors:C1799.first().message) : "error"
	End try
	Use (This:C1470)
		This:C1470.elapsed:=Milliseconds:C459-$start
		This:C1470.error:=$error
		This:C1470.done:=True:C214
	End use 
	If ($signal)
		This:C1470.signal.trigger()
	End if 
	
	// MARK:- errors
	
	// Run a formula and return the message of the error it throws, "" if none
Function errorOf($formula : 4D:C1709.Function) : Text
	var $message : Text
	var $value : Variant
	Try
		// the result is assigned: in compiled mode, a call as a statement of a formula reading an attribute raises "A ':=' was expected"
		$value:=$formula.call()
	Catch
		$message:=(Last errors:C1799.length>0) ? String:C10(Last errors:C1799.first().message) : "error"
	End try
	return $message
	
	// Run a formula and return the errors it throws, [] if none
Function errorsOf($formula : 4D:C1709.Function) : Collection
	var $errors:=[]
	var $value : Variant
	Try
		$value:=$formula.call()  // assigned, see errorOf
	Catch
		$errors:=Last errors:C1799.copy()
	End try
	return $errors
	
	// MARK:- requests, as the audio API builds them
	
	// The multipart body that audio.transcriptions.create() sends, as text (binary bytes of the audio are not readable)
Function transcriptionForm($client : cs:C1710.OpenAI; $file : Variant; $model : Text; $parameters : Object) : Text
	var $params : Object:=OB Instance of:C1731($parameters; cs:C1710.OpenAIAudioTranscriptionParameters) ? $parameters : cs:C1710.OpenAIAudioTranscriptionParameters.new($parameters)
	var $filename : Text:=(Length:C16(String:C10($params.format))>0) ? ("audio."+$params.format) : ""
	var $part:=cs:C1710._AudioUtils.me.filePart($file; $filename)
	var $body : Object:=$params.body()
	$body.model:=$model
	var $resolved:=$client._resolveModelFromBody($body)
	If (Length:C16(String:C10($resolved.model))>0)
		$body.model:=$resolved.model
	End if 
	return Convert to text:C1012($client._formData($body; ($part=Null:C1517) ? {} : {file: $part}; "BOUNDARY"); "UTF-8")
	
	// The JSON body that audio.speech.create() sends
Function speechBody($client : cs:C1710.OpenAI; $input : Text; $model : Text; $voice : Variant; $parameters : Object) : Object
	var $params : Object:=OB Instance of:C1731($parameters; cs:C1710.OpenAIAudioSpeechParameters) ? $parameters : cs:C1710.OpenAIAudioSpeechParameters.new($parameters)
	var $body : Object:=$params.body()
	$body.input:=$input
	$body.model:=$model
	$body.voice:=$voice
	var $resolved:=$client._resolveModelFromBody($body)
	If (Length:C16(String:C10($resolved.model))>0)
		$body.model:=$resolved.model
	End if 
	return $body
	
	// True if the multipart form has the field with the value
Function hasField($form : Text; $name : Text; $value : Text) : Boolean
	return Position:C15("--BOUNDARY\r\nContent-Disposition: form-data; name=\""+$name+"\"\r\n\r\n"+$value+"\r\n"; $form; *)>0
	
	// True if the multipart form has a field with this name, whatever its value
Function hasFieldName($form : Text; $name : Text) : Boolean
	return Position:C15("Content-Disposition: form-data; name=\""+$name+"\""; $form; *)>0
	
	// Number of fields with this name
Function fieldCount($form : Text; $name : Text) : Integer
	var $count; $position : Integer
	var $pattern:="Content-Disposition: form-data; name=\""+$name+"\""
	$position:=Position:C15($pattern; $form; *)
	While ($position>0)
		$count+=1
		$position:=Position:C15($pattern; $form; $position+Length:C16($pattern); *)
	End while 
	return $count
	
	// The file name of the audio part of the multipart form, "" if none
Function fileName($form : Text) : Text
	var $pattern:="name=\"file\"; filename=\""
	var $position:=Position:C15($pattern; $form; *)
	If ($position=0)
		return ""
	End if 
	var $start:=$position+Length:C16($pattern)
	return Substring:C12($form; $start; Position:C15("\""; $form; $start; *)-$start)
	
	// The Content-Type of the audio part of the multipart form, "" if none
Function fileContentType($form : Text) : Text
	var $position:=Position:C15("name=\"file\"; filename=\""; $form; *)
	If ($position=0)
		return ""
	End if 
	var $start:=Position:C15("Content-Type: "; $form; $position; *)
	If ($start=0)
		return ""
	End if 
	$start+=Length:C16("Content-Type: ")
	return Substring:C12($form; $start; Position:C15("\r\n"; $form; $start; *)-$start)
	
	// MARK:- synthetic responses
	
	// A request with a received response, to set as the `request` of a result
Function request($status : Integer; $contentType : Text; $body : Variant) : Object
	var $headers:={}
	If (Length:C16($contentType)>0)
		$headers["content-type"]:=$contentType
	End if 
	return {url: "http://127.0.0.1:1/v1/audio"; response: {status: $status; headers: $headers; rawHeaders: $headers; body: $body}; errors: []}
	
Function transcriptionResult($status : Integer; $contentType : Text; $body : Variant) : cs:C1710.OpenAIAudioTranscriptionResult
	var $result:=cs:C1710.OpenAIAudioTranscriptionResult.new()
	$result.request:=This:C1470.request($status; $contentType; $body)
	return $result
	
Function speechResult($status : Integer; $contentType : Text; $body : Variant) : cs:C1710.OpenAIAudioSpeechResult
	var $result:=cs:C1710.OpenAIAudioSpeechResult.new()
	$result.request:=This:C1470.request($status; $contentType; $body)
	return $result
	
	// An event stream of a transcription: one delta per piece, then the done event with the complete text
Function sse($pieces : Collection; $withDone : Boolean) : Text
	var $sse : Text
	var $piece : Text
	For each ($piece; $pieces)
		$sse+="data: "+JSON Stringify:C1217({type: "transcript.text.delta"; delta: $piece})+"\r\n\r\n"
	End for each 
	If ($withDone)
		$sse+="data: "+JSON Stringify:C1217({type: "transcript.text.done"; text: $pieces.join(""); usage: {type: "duration"; seconds: 5}})+"\r\n\r\n"
		$sse+="data: [DONE]\r\n\r\n"
	End if 
	return $sse
	
	// MARK:- audio
	
	// A PCM wav of silence, 16 kHz mono 16 bits: $seconds of audio, or $size bytes when $size > 0
Function silentWav($seconds : Real; $size : Integer) : 4D:C1709.Blob
	var $dataSize : Integer:=($size>0) ? ($size-44) : Int:C8($seconds*32000)
	var $wav : Blob
	TEXT TO BLOB:C554("RIFF"; $wav; Mac text without length:K22:10; *)
	LONGINT TO BLOB:C550(36+$dataSize; $wav; PC byte ordering:K22:3; *)
	TEXT TO BLOB:C554("WAVEfmt "; $wav; Mac text without length:K22:10; *)
	LONGINT TO BLOB:C550(16; $wav; PC byte ordering:K22:3; *)
	INTEGER TO BLOB:C548(1; $wav; PC byte ordering:K22:3; *)  // PCM
	INTEGER TO BLOB:C548(1; $wav; PC byte ordering:K22:3; *)  // mono
	LONGINT TO BLOB:C550(16000; $wav; PC byte ordering:K22:3; *)
	LONGINT TO BLOB:C550(32000; $wav; PC byte ordering:K22:3; *)
	INTEGER TO BLOB:C548(2; $wav; PC byte ordering:K22:3; *)
	INTEGER TO BLOB:C548(16; $wav; PC byte ordering:K22:3; *)
	TEXT TO BLOB:C554("data"; $wav; Mac text without length:K22:10; *)
	LONGINT TO BLOB:C550($dataSize; $wav; PC byte ordering:K22:3; *)
	SET BLOB SIZE:C606($wav; BLOB size:C605($wav)+$dataSize; 0)
	return 4D:C1709.Blob.new($wav)
	
	// A blob from a text, in UTF-8
Function blobOf($text : Text) : 4D:C1709.Blob
	var $bytes : Blob
	TEXT TO BLOB:C554($text; $bytes; UTF8 text without length:K22:17)
	return 4D:C1709.Blob.new($bytes)
	
	// True if both blobs have the same bytes
Function sameBlob($blob1 : 4D:C1709.Blob; $blob2 : 4D:C1709.Blob) : Boolean
	If (($blob1=Null:C1517) || ($blob2=Null:C1517))
		return False:C215
	End if 
	If ($blob1.size#$blob2.size)
		return False:C215
	End if 
	var $bytes1 : Blob:=$blob1
	var $bytes2 : Blob:=$blob2
	return Generate digest:C1147($bytes1; SHA256 digest:K66:4)=Generate digest:C1147($bytes2; SHA256 digest:K66:4)
	
	// Text in lowercase, without punctuation, for comparing transcriptions
Function words($text : Text) : Text
	var $result:=Lowercase:C14($text)
	var $character : Text
	For each ($character; ["."; ","; "!"; "?"; ";"; ":"; "'"; "\""; "-"; "\r"; "\n"])
		$result:=Replace string:C233($result; $character; " "; *)
	End for each 
	While (Position:C15("  "; $result; *)>0)
		$result:=Replace string:C233($result; "  "; " "; *)
	End while 
	While (($result#"") && ($result[[1]]=" "))
		$result:=Substring:C12($result; 2)
	End while 
	While (($result#"") && ($result[[Length:C16($result)]]=" "))
		$result:=Substring:C12($result; 1; Length:C16($result)-1)
	End while 
	return $result
	
	// True if the transcription contains all the words of the expected sentence
Function says($text : Text; $expected : Text) : Boolean
	var $said:=" "+This:C1470.words($text)+" "
	var $word : Text
	For each ($word; Split string:C1554(This:C1470.words($expected); " "; sk ignore empty strings:K86:1))
		If (Position:C15(" "+$word+" "; $said)=0)
			return False:C215
		End if 
	End for each 
	return True:C214
	