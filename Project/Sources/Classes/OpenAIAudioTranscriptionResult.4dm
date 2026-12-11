// Result class for audio transcription (speech-to-text)
// With `stream`, it is also the result of onTerminate, onResponse and onError: it reads the event stream.

Class extends OpenAIResult

// The body as an object. For a streamed transcription, the last event "transcript.text.done": it holds the complete text, the languages and the usage.
Function _objectBody() : Object
	var $body:=Super:C1706._objectBody()
	If ($body#Null:C1517)
		return $body
	End if

	var $events:=This:C1470._streamEvents()
	If ($events.length=0)
		return Null:C1517
	End if

	$body:=$events.query("type = :1"; "transcript.text.done").last()
	If ($body=Null:C1517)
		$body:={text: $events.extract("delta").join("")}  // the stream was cut before its end: the text received so far
	End if
	If (Not:C34(OB Is shared:C1759(This:C1470)))  // a shared copy, like the one of a worker, cannot cache without Use
		This:C1470._parsed:=$body
	End if
	return $body

	// The decoded data events of a streamed body. Empty if the body is not an event stream.
Function _streamEvents() : Collection
	var $events:=[]
	If ((This:C1470.request=Null:C1517) || (This:C1470.request.response=Null:C1517))
		return $events
	End if
	var $text:=This:C1470.textContent
	var $contentType : Text:=(This:C1470.headers=Null:C1517) ? "" : String:C10(This:C1470.headers["content-type"])
	If ((Position:C15("text/event-stream"; $contentType)=0) && (Position:C15("data:"; $text)#1))
		return $events
	End if

	// SSE allows CRLF, LF and bare CR as line separator
	$text:=Replace string:C233($text; Char:C90(Carriage return:K15:38)+Char:C90(Line feed:K15:40); Char:C90(Line feed:K15:40))
	$text:=Replace string:C233($text; Char:C90(Carriage return:K15:38); Char:C90(Line feed:K15:40))

	var $line : Text
	For each ($line; Split string:C1554($text; Char:C90(Line feed:K15:40)))
		If ((Position:C15("data:"; $line)#1) || (Position:C15("{"; $line)=0))
			continue  // other field, comment, or a data without json like "[DONE]"
		End if
		var $event : Variant:=Try(JSON Parse:C1218(Substring:C12($line; Position:C15("{"; $line))))
		If (Value type:C1509($event)=Is object:K8:27)
			$events.push($event)
		End if
	End for each

	return $events

// Get the transcription object from the response. Null on API error, or with the non-JSON response formats (text, srt, vtt).
Function get transcription() : cs:C1710.OpenAIAudioTranscription
	If (Not:C34(This:C1470.success))
		return Null:C1517
	End if

	var $body:=This:C1470._objectBody()
	If ($body=Null:C1517)
		return Null:C1517
	End if

	return cs:C1710.OpenAIAudioTranscription.new($body)

	// The transcribed text, whatever the response format. Empty on API error.
Function get text() : Text
	If (Not:C34(This:C1470.success))
		return ""
	End if

	var $transcription:=This:C1470.transcription
	If ($transcription#Null:C1517)
		return String:C10($transcription.text)
	End if

	// text, srt or vtt: the content without the trailing line feeds of the server
	var $text:=This:C1470.textContent
	var $last : Integer:=Length:C16($text)
	While (($last>0) && ((Character code:C91(Substring:C12($text; $last; 1))=Line feed:K15:40) || (Character code:C91(Substring:C12($text; $last; 1))=Carriage return:K15:38)))
		$last-=1
	End while
	return Substring:C12($text; 1; $last)

	// Get raw text content for non-JSON response formats (text, srt, vtt)
Function get textContent() : Text
	If ((This:C1470.request=Null:C1517) || (This:C1470.request.response=Null:C1517))
		return ""
	End if

	var $body : Variant:=This:C1470.request.response.body
	Case of
		: (Value type:C1509($body)=Is text:K8:3)
			return $body
		: ((Value type:C1509($body)=Is object:K8:27) && (OB Instance of:C1731($body; 4D:C1709.Blob)))
			return Convert to text:C1012($body; "UTF-8")
	End case

	return ""

