// Tools of test_openai_audio_cases: callbacks recording, requests rebuilt as the audio API sends them, synthetic responses
// The callbacks of an asynchronous call run in a worker: they record their result here, the test process waits on the signal.

property names : Collection  // name of each recorded callback, in call order
property results : Collection  // result received by each recorded callback
property times : Collection  // Milliseconds of each recorded callback
property signal : 4D.Signal
property elapsed : Integer  // time taken by the last call(), in ms
property error : Text  // error thrown by the last call()
property done : Boolean  // True when the last call() has returned

shared singleton Class constructor
	
Function init()
	Use (This)
		This.names:=New shared collection()
		This.results:=New shared collection()
		This.times:=New shared collection()
		This.signal:=New signal("audio")
		This.elapsed:=-1
		This.error:=""
		This.done:=False
	End use 
	
	// Record a callback. $last: trigger the signal
Function add($name : Text; $result : Object; $last : Boolean)
	If (($result#Null) && OB Instance of($result; cs.OpenAIResult) && ($result.request#Null))
		$result._requestSharable()
	End if 
	Use (This)
		This.names.push($name)
		This.times.push(Milliseconds)
		This.results.push(($result=Null) ? Null : OB Copy($result; ck shared; This))
	End use 
	If ($last)
		This.signal.trigger()
	End if 
	
	// Wait for the signal. Not shared: the callbacks must be able to record while waiting.
Function wait($ms : Integer) : Boolean
	return This.signal.wait($ms/1000)
	
Function count($name : Text) : Integer
	return This.names.countValues($name)
	
	// The result of the first callback with this name, Null if not called
Function get($name : Text) : Object
	var $index:=This.names.indexOf($name)
	return ($index<0) ? Null : This.results[$index]
	
	// Position of the first or last call of a callback, -1 if not called
Function first($name : Text) : Integer
	return This.names.indexOf($name)
	
Function last($name : Text) : Integer
	return This.names.lastIndexOf($name)
	
	// Run in a worker: call $object[$function] with $arguments, measure the time and catch the error. Trigger the signal if $signal.
Function call($object : Object; $function : Text; $arguments : Collection; $signal : Boolean)
	var $start:=Milliseconds
	var $error : Text
	Try
		$object[$function].apply($object; $arguments)
	Catch
		$error:=(Last errors.length>0) ? String(Last errors.first().message) : "error"
	End try
	Use (This)
		This.elapsed:=Milliseconds-$start
		This.error:=$error
		This.done:=True
	End use 
	If ($signal)
		This.signal.trigger()
	End if 
	
	// MARK:- errors
	
	// Run a formula and return the message of the error it throws, "" if none
Function errorOf($formula : 4D.Function) : Text
	var $message : Text
	Try
		$formula.call()
	Catch
		$message:=(Last errors.length>0) ? String(Last errors.first().message) : "error"
	End try
	return $message
	
	// Run a formula and return the errors it throws, [] if none
Function errorsOf($formula : 4D.Function) : Collection
	var $errors:=[]
	Try
		$formula.call()
	Catch
		$errors:=Last errors.copy()
	End try
	return $errors
	
	// MARK:- requests, as the audio API builds them
	
	// The multipart body that audio.transcriptions.create() sends, as text (binary bytes of the audio are not readable)
Function transcriptionForm($client : cs.OpenAI; $file : Variant; $model : Text; $parameters : Object) : Text
	var $params:=OB Instance of($parameters; cs.OpenAIAudioTranscriptionParameters) ? $parameters : cs.OpenAIAudioTranscriptionParameters.new($parameters)
	var $filename : Text:=(Length(String($params.format))>0) ? ("audio."+$params.format) : ""
	var $part:=cs._AudioUtils.me.filePart($file; $filename)
	var $body:=$params.body()
	$body.model:=$model
	var $resolved:=$client._resolveModelFromBody($body)
	If (Length(String($resolved.model))>0)
		$body.model:=$resolved.model
	End if 
	return Convert to text($client._formData($body; ($part=Null) ? {} : {file: $part}; "BOUNDARY"); "UTF-8")
	
	// The JSON body that audio.speech.create() sends
Function speechBody($client : cs.OpenAI; $input : Text; $model : Text; $voice : Variant; $parameters : Object) : Object
	var $params:=OB Instance of($parameters; cs.OpenAIAudioSpeechParameters) ? $parameters : cs.OpenAIAudioSpeechParameters.new($parameters)
	var $body:=$params.body()
	$body.input:=$input
	$body.model:=$model
	$body.voice:=$voice
	var $resolved:=$client._resolveModelFromBody($body)
	If (Length(String($resolved.model))>0)
		$body.model:=$resolved.model
	End if 
	return $body
	
	// True if the multipart form has the field with the value
Function hasField($form : Text; $name : Text; $value : Text) : Boolean
	return Position("--BOUNDARY\r\nContent-Disposition: form-data; name=\""+$name+"\"\r\n\r\n"+$value+"\r\n"; $form; *)>0
	
	// True if the multipart form has a field with this name, whatever its value
Function hasFieldName($form : Text; $name : Text) : Boolean
	return Position("Content-Disposition: form-data; name=\""+$name+"\""; $form; *)>0
	
	// Number of fields with this name
Function fieldCount($form : Text; $name : Text) : Integer
	var $count; $position : Integer
	var $pattern:="Content-Disposition: form-data; name=\""+$name+"\""
	$position:=Position($pattern; $form; *)
	While ($position>0)
		$count+=1
		$position:=Position($pattern; $form; $position+Length($pattern); *)
	End while 
	return $count
	
	// The file name of the audio part of the multipart form, "" if none
Function fileName($form : Text) : Text
	var $pattern:="name=\"file\"; filename=\""
	var $position:=Position($pattern; $form; *)
	If ($position=0)
		return ""
	End if 
	var $start:=$position+Length($pattern)
	return Substring($form; $start; Position("\""; $form; $start; *)-$start)
	
	// The Content-Type of the audio part of the multipart form, "" if none
Function fileContentType($form : Text) : Text
	var $position:=Position("name=\"file\"; filename=\""; $form; *)
	If ($position=0)
		return ""
	End if 
	var $start:=Position("Content-Type: "; $form; $position; *)
	If ($start=0)
		return ""
	End if 
	$start+=Length("Content-Type: ")
	return Substring($form; $start; Position("\r\n"; $form; $start; *)-$start)
	
	// MARK:- synthetic responses
	
	// A request with a received response, to set as the `request` of a result
Function request($status : Integer; $contentType : Text; $body : Variant) : Object
	var $headers:={}
	If (Length($contentType)>0)
		$headers["content-type"]:=$contentType
	End if 
	return {url: "http://127.0.0.1:1/v1/audio"; response: {status: $status; headers: $headers; rawHeaders: $headers; body: $body}; errors: []}
	
Function transcriptionResult($status : Integer; $contentType : Text; $body : Variant) : cs.OpenAIAudioTranscriptionResult
	var $result:=cs.OpenAIAudioTranscriptionResult.new()
	$result.request:=This.request($status; $contentType; $body)
	return $result
	
Function speechResult($status : Integer; $contentType : Text; $body : Variant) : cs.OpenAIAudioSpeechResult
	var $result:=cs.OpenAIAudioSpeechResult.new()
	$result.request:=This.request($status; $contentType; $body)
	return $result
	
	// An event stream of a transcription: one delta per piece, then the done event with the complete text
Function sse($pieces : Collection; $withDone : Boolean) : Text
	var $sse : Text
	var $piece : Text
	For each ($piece; $pieces)
		$sse+="data: "+JSON Stringify({type: "transcript.text.delta"; delta: $piece})+"\r\n\r\n"
	End for each 
	If ($withDone)
		$sse+="data: "+JSON Stringify({type: "transcript.text.done"; text: $pieces.join(""); usage: {type: "duration"; seconds: 5}})+"\r\n\r\n"
		$sse+="data: [DONE]\r\n\r\n"
	End if 
	return $sse
	
	// MARK:- audio
	
	// A PCM wav of silence, 16 kHz mono 16 bits: $seconds of audio, or $size bytes when $size > 0
Function silentWav($seconds : Real; $size : Integer) : 4D.Blob
	var $dataSize : Integer:=($size>0) ? ($size-44) : Int($seconds*32000)
	var $wav : Blob
	TEXT TO BLOB("RIFF"; $wav; Mac text without length; *)
	LONGINT TO BLOB(36+$dataSize; $wav; PC byte ordering; *)
	TEXT TO BLOB("WAVEfmt "; $wav; Mac text without length; *)
	LONGINT TO BLOB(16; $wav; PC byte ordering; *)
	INTEGER TO BLOB(1; $wav; PC byte ordering; *)  // PCM
	INTEGER TO BLOB(1; $wav; PC byte ordering; *)  // mono
	LONGINT TO BLOB(16000; $wav; PC byte ordering; *)
	LONGINT TO BLOB(32000; $wav; PC byte ordering; *)
	INTEGER TO BLOB(2; $wav; PC byte ordering; *)
	INTEGER TO BLOB(16; $wav; PC byte ordering; *)
	TEXT TO BLOB("data"; $wav; Mac text without length; *)
	LONGINT TO BLOB($dataSize; $wav; PC byte ordering; *)
	SET BLOB SIZE($wav; BLOB size($wav)+$dataSize; 0)
	return 4D.Blob.new($wav)
	
	// A blob from a text, in UTF-8
Function blobOf($text : Text) : 4D.Blob
	var $bytes : Blob
	TEXT TO BLOB($text; $bytes; UTF8 text without length)
	return 4D.Blob.new($bytes)
	
	// True if both blobs have the same bytes
Function sameBlob($blob1 : 4D.Blob; $blob2 : 4D.Blob) : Boolean
	If (($blob1=Null) || ($blob2=Null))
		return False
	End if 
	If ($blob1.size#$blob2.size)
		return False
	End if 
	var $bytes1 : Blob:=$blob1
	var $bytes2 : Blob:=$blob2
	return Generate digest($bytes1; SHA256 digest)=Generate digest($bytes2; SHA256 digest)
	
	// Text in lowercase, without punctuation, for comparing transcriptions
Function words($text : Text) : Text
	var $result:=Lowercase($text)
	var $character : Text
	For each ($character; [".";",";"!";"?";";";":";"'";"\"";"-";"\r";"\n"])
		$result:=Replace string($result; $character; " "; *)
	End for each 
	While (Position("  "; $result; *)>0)
		$result:=Replace string($result; "  "; " "; *)
	End while 
	While (($result#"") && ($result[[1]]=" "))
		$result:=Substring($result; 2)
	End while 
	While (($result#"") && ($result[[Length($result)]]=" "))
		$result:=Substring($result; 1; Length($result)-1)
	End while 
	return $result
	
	// True if the transcription contains all the words of the expected sentence
Function says($text : Text; $expected : Text) : Boolean
	var $said:=" "+This.words($text)+" "
	var $word : Text
	For each ($word; Split string(This.words($expected); " "; sk ignore empty strings))
		If (Position(" "+$word+" "; $said)=0)
			return False
		End if 
	End for each 
	return True
