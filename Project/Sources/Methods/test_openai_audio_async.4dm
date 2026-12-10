//%attributes = {"invisible":true}
var $client:=TestOpenAI()
If ($client=Null:C1517)
	return   // skip test
End if 
var $models:=cs:C1710._TestModels.new($client)

// The audio to transcribe: the speech models are not always available, see _TestModels
var $audioFile:=File:C1566("/PACKAGE/Tests/audio/speech.wav")
ASSERT:C1129($audioFile.exists; "Missing test audio file "+$audioFile.path)

If (Length:C16($models.speech)>0)
	
	// MARK:- Test Speech Generation (async)
	cs:C1710._TestSignal.me.init()
	
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.speech.create("Hello, this is an async test."; $models.speech; $models.voices[0]; {formula: Formula:C1597(cs:C1710._TestSignal.me.trigger($1))})))
	
	cs:C1710._TestSignal.me.wait(15*1000)
	
	var $result : cs:C1710.OpenAIAudioSpeechResult:=cs:C1710._TestSignal.me.result
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech (async): "+JSON Stringify:C1217($result.errors)))
		
		// Verify we got audio data back
		var $audioBlob:=$result.asBlob()
		If (Asserted:C1132($audioBlob#Null:C1517; "Async audio blob must not be null"))
			ASSERT:C1129($audioBlob.size>0; "Async audio blob must have data")
		End if 
		
		// Verify MIME type
		var $mimeType:=$result.mimeType
		ASSERT:C1129(Length:C16($mimeType)>0; "MIME type must be present")
		
	End if 
	
	cs:C1710._TestSignal.me.reset()
	
	// MARK:- Test Speech with parameters (async)
	cs:C1710._TestSignal.me.init()
	
	var $params:=cs:C1710.OpenAIAudioSpeechParameters.new()
	$params.response_format:=$models.speechFormat
	$params.speed:=$models.speechSpeed
	$params.formula:=Formula:C1597(cs:C1710._TestSignal.me.trigger($1))
	
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.speech.create("Faster async speech."; $models.speech; $models.voices[2]; $params)))
	
	cs:C1710._TestSignal.me.wait(15*1000)
	
	$result:=cs:C1710._TestSignal.me.result
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech with params (async)"))
		$audioBlob:=$result.asBlob()
		ASSERT:C1129($audioBlob#Null:C1517; "Async audio blob must not be null")
		ASSERT:C1129($audioBlob.size>0; "Async audio blob must have data")
	End if 
	
	cs:C1710._TestSignal.me.reset()
	
End if 

// MARK:- Test Transcription (async)
If ($audioFile.exists)
	
	cs:C1710._TestSignal.me.init()
	
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.transcriptions.create($audioFile; $models.transcriptions; {formula: Formula:C1597(cs:C1710._TestSignal.me.trigger($1))})))
	
	cs:C1710._TestSignal.me.wait(30*1000)  // Transcription may take longer
	
	var $transcriptResult : cs:C1710.OpenAIAudioTranscriptionResult:=cs:C1710._TestSignal.me.result
	If (Asserted:C1132(Bool:C1537($transcriptResult.success); "Cannot transcribe audio (async): "+JSON Stringify:C1217($transcriptResult.errors)))
		
		// Verify transcription text
		var $text:=$transcriptResult.text
		ASSERT:C1129(Length:C16($text)>0; "Async transcription text must not be empty")
		
		// Verify transcription object
		var $transcription:=$transcriptResult.transcription
		If (Asserted:C1132($transcription#Null:C1517; "Async transcription object must not be null"))
			ASSERT:C1129(Length:C16($transcription.text)>0; "Async transcription text in object must not be empty")
		End if 
		
	End if 
	
	cs:C1710._TestSignal.me.reset()
	
End if 

// MARK:- Test Transcription with parameters (async)
If ($audioFile.exists)
	
	cs:C1710._TestSignal.me.init()
	
	var $transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
	$transcriptParams.prompt:="A test of 4D AIKit."
	$transcriptParams.response_format:="json"
	$transcriptParams.formula:=Formula:C1597(cs:C1710._TestSignal.me.trigger($1))
	
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)))
	
	cs:C1710._TestSignal.me.wait(30*1000)
	
	$transcriptResult:=cs:C1710._TestSignal.me.result
	If (Asserted:C1132(Bool:C1537($transcriptResult.success); "Cannot transcribe with params (async)"))
		ASSERT:C1129(Length:C16($transcriptResult.text)>0; "Async transcription text must not be empty")
	End if 
	
	cs:C1710._TestSignal.me.reset()
	
End if 

// MARK:- Test Transcription streaming (async)
If ($audioFile.exists)
	
	cs:C1710._TestSignal.me.init()
	
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.transcriptions.create($audioFile; $models.transcriptions; {stream: True:C214; onData: Formula:C1597(cs:C1710._TestSignal.me.pushChunk($1)); onTerminate: Formula:C1597(cs:C1710._TestSignal.me.trigger($1))})))
	
	cs:C1710._TestSignal.me.wait(30*1000)
	
	// onTerminate receives the same result as the synchronous call
	var $streamResult : cs:C1710.OpenAIAudioTranscriptionResult:=cs:C1710._TestSignal.me.result
	var $streamChunks:=cs:C1710._TestSignal.me.chunks
	ASSERT:C1129(OB Instance of:C1731($streamResult; cs:C1710.OpenAIAudioTranscriptionResult); "onTerminate must receive a transcription result: "+OB Class:C1730($streamResult).name)
	If (Asserted:C1132(Bool:C1537($streamResult.success); "Cannot stream transcription (async): "+JSON Stringify:C1217($streamResult.errors)))
		ASSERT:C1129(Length:C16($streamResult.text)>0; "The streamed result must have the complete text")
		If (Asserted:C1132($streamResult.transcription#Null:C1517; "The streamed result must have a transcription"))
			ASSERT:C1129($streamResult.transcription.text=$streamResult.text; "transcription.text must be the complete text")
		End if 
	End if 
	If (Asserted:C1132(($streamChunks#Null:C1517) && ($streamChunks.length>0); "No chunk received for transcription streaming"))
		var $firstChunk : cs:C1710.OpenAIAudioTranscriptionStreamResult:=$streamChunks[0]
		ASSERT:C1129(OB Instance of:C1731($firstChunk; cs:C1710.OpenAIAudioTranscriptionStreamResult); "onData must receive a transcription stream result: "+OB Class:C1730($firstChunk).name)
		ASSERT:C1129($firstChunk.type="transcript.text.delta"; "First event must be a delta: "+JSON Stringify:C1217($firstChunk.data))
		ASSERT:C1129($streamChunks[$streamChunks.length-1].done; "Last event must be done: "+JSON Stringify:C1217($streamChunks[$streamChunks.length-1].data))
		// the pieces of text received in onData make the complete text
		var $deltas : Text:=$streamChunks.extract("data.delta").join("")
		ASSERT:C1129($deltas=$streamResult.text; "Deltas must make the complete text: ["+$deltas+"] vs ["+$streamResult.text+"]")
	End if

	cs:C1710._TestSignal.me.reset()

End if

// MARK:- Test Transcription streaming with onData only (async)
If ($audioFile.exists)

	cs:C1710._TestSignal.me.init()

	// no onTerminate: onData alone makes the call asynchronous, the signal is triggered by the last event
	CALL WORKER:C1389(Current method name:C684; Formula:C1597($client.audio.transcriptions.create($audioFile; $models.transcriptions; {stream: True:C214; onData: Formula:C1597(cs:C1710._TestSignal.me.pushChunk($1; $1.done))})))

	cs:C1710._TestSignal.me.wait(30*1000)

	$streamChunks:=cs:C1710._TestSignal.me.chunks
	If (Asserted:C1132(($streamChunks#Null:C1517) && ($streamChunks.length>0); "No chunk received for transcription streaming with onData only"))
		var $lastChunk : cs:C1710.OpenAIAudioTranscriptionStreamResult:=$streamChunks[$streamChunks.length-1]
		ASSERT:C1129($lastChunk.done; "onData must receive the done event: "+JSON Stringify:C1217($lastChunk.data))
		ASSERT:C1129(Length:C16($lastChunk.text)>0; "The done event must have the text: "+JSON Stringify:C1217($lastChunk.data))
	End if

	cs:C1710._TestSignal.me.reset()

End if
