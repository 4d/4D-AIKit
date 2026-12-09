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
	
	// MARK:- Test Speech Generation (Text-to-Speech)
	var $result:=$client.audio.speech.create("Hello, this is a test of the text to speech API."; $models.speech; $models.voices[0])
	
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech: "+JSON Stringify:C1217($result.errors)))
		
		// Verify we got audio data back
		var $audioBlob:=$result.asBlob()
		If (Asserted:C1132($audioBlob#Null:C1517; "Audio blob must not be null"))
			ASSERT:C1129($audioBlob.size>0; "Audio blob must have data")
		End if 
		
		// Verify MIME type
		var $mimeType:=$result.mimeType
		ASSERT:C1129(Length:C16($mimeType)>0; "MIME type must be present")
		ASSERT:C1129(Position:C15("audio"; $mimeType)>0; "MIME type should contain 'audio'")
		
	End if 
	
	// MARK:- Test Speech with different voice
	$result:=$client.audio.speech.create("Testing different voices."; $models.speech; $models.voices[1])
	
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech with voice "+$models.voices[1]))
		$audioBlob:=$result.asBlob()
		ASSERT:C1129($audioBlob#Null:C1517; "Audio blob must not be null")
		ASSERT:C1129($audioBlob.size>0; "Audio blob must have data")
	End if 
	
	// MARK:- Test Speech with parameters (response format and speed)
	var $params:=cs:C1710.OpenAIAudioSpeechParameters.new()
	$params.response_format:=$models.speechFormat
	$params.speed:=$models.speechSpeed
	
	$result:=$client.audio.speech.create("This is faster speech in another format."; $models.speech; $models.voices[2]; $params)
	
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech with parameters"))
		$audioBlob:=$result.asBlob()
		ASSERT:C1129($audioBlob#Null:C1517; "Audio blob must not be null")
		ASSERT:C1129($audioBlob.size>0; "Audio blob must have data")
	End if 
	
	// MARK:- Test saving audio to disk
	var $testDataFolder:=Folder:C1567(Temporary folder:C486; fk platform path:K87:2).folder("OpenAI_Test_Audio")
	If (Not:C34($testDataFolder.exists))
		$testDataFolder.create()
	End if 
	
	$result:=$client.audio.speech.create("Save this audio to disk."; $models.speech; $models.voices[0])
	
	If (Asserted:C1132(Bool:C1537($result.success); "Cannot generate speech for save test"))
		var $speechFile:=$testDataFolder.file("test_speech."+cs:C1710._AudioUtils.me.format($result.asBlob()))  // mp3 by default, wav with ollama
		var $saved:=$result.saveToDisk($speechFile)
		ASSERT:C1129($saved; "Audio should be saved successfully")
		ASSERT:C1129($speechFile.exists; "Audio file should exist")
		ASSERT:C1129($speechFile.size>0; "Saved audio file should have data")
	End if 
	
	$testDataFolder.delete(fk recursive:K87:7)
	
End if 

/*// MARK:- Test invalid voice (should fail)
Try
$result:=$client.audio.speech.create("Invalid voice test"; "tts-1"; "invalid_voice")
ASSERT(False; "Should have thrown error for invalid voice")
Catch
ASSERT(True; "Correctly throws error for invalid voice")
End try*/

// MARK:- Test Transcription
var $resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions)

If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe audio: "+JSON Stringify:C1217($resultTranscription.errors)))
	
	// Verify transcription text
	var $text:=$resultTranscription.text
	ASSERT:C1129(Length:C16($text)>0; "Transcription text must not be empty")
	ASSERT:C1129(Position:C15("transcription"; $text)>0; "Unexpected transcription: "+$text)
	
	// Verify transcription object
	var $transcription:=$resultTranscription.transcription
	If (Asserted:C1132($transcription#Null:C1517; "Transcription object must not be null"))
		ASSERT:C1129(Length:C16($transcription.text)>0; "Transcription text in object must not be empty")
	End if 
	
End if 

// MARK:- Test Transcription with prompt parameter
var $transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
$transcriptParams.prompt:="A test of 4D AIKit."
$transcriptParams.response_format:="json"

$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)

If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with prompt parameter: "+JSON Stringify:C1217($resultTranscription.errors)))
	ASSERT:C1129(Length:C16($resultTranscription.text)>0; "Transcription text must not be empty")
End if 

// MARK:- Test Transcription with text response format (textContent)
If ($models.transcriptionFormats.indexOf("text")>=0)
	
	$transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
	$transcriptParams.response_format:="text"
	
	$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)
	
	If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with text format"))
		var $textContent:=$resultTranscription.textContent
		ASSERT:C1129(Length:C16($textContent)>0; "textContent must not be empty for text format")
		ASSERT:C1129(Length:C16($resultTranscription.text)>0; "text must not be empty for text format")
		ASSERT:C1129($resultTranscription.transcription=Null:C1517; "No transcription object for text format")
	End if 
	
End if 

// MARK:- Test Transcription with SRT response format (textContent)
If ($models.transcriptionFormats.indexOf("srt")>=0)
	
	$transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
	$transcriptParams.response_format:="srt"
	
	$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)
	
	If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with srt format"))
		// For SRT format, use textContent
		$textContent:=$resultTranscription.textContent
		ASSERT:C1129(Length:C16($textContent)>0; "textContent must not be empty for srt format")
		// SRT format should contain timestamp markers like "00:00:00"
		ASSERT:C1129(Position:C15("-->"; $textContent)>0; "SRT content should contain timestamp markers")
	End if 
	
End if 

// MARK:- Test Transcription with VTT response format (textContent)
If ($models.transcriptionFormats.indexOf("vtt")>=0)
	
	$transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
	$transcriptParams.response_format:="vtt"
	
	$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)
	
	If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with vtt format"))
		// For VTT format, use textContent
		$textContent:=$resultTranscription.textContent
		ASSERT:C1129(Length:C16($textContent)>0; "textContent must not be empty for vtt format")
		// VTT format should start with WEBVTT header
		ASSERT:C1129(Position:C15("WEBVTT"; $textContent)>0; "VTT content should contain WEBVTT header")
	End if 
	
End if 

// MARK:- Test Transcription with timestamps (verbose_json)
If ($models.transcriptionFormats.indexOf("verbose_json")>=0)
	
	$transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
	$transcriptParams.response_format:="verbose_json"
	$transcriptParams.temperature:=0.2
	
	$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)
	
	If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with timestamps: "+JSON Stringify:C1217($resultTranscription.errors)))
		$transcription:=$resultTranscription.transcription
		If (Asserted:C1132($transcription#Null:C1517; "Transcription object must not be null"))
			ASSERT:C1129($transcription.segments.length>0; "Segments must be returned")
			ASSERT:C1129($transcription.duration>0; "Duration must be returned")
		End if 
	End if 
	
End if 

// MARK:- Test Transcription with keywords and languages (collection parameters)
$transcriptParams:=cs:C1710.OpenAIAudioTranscriptionParameters.new()
$transcriptParams.keywords:=["4D"; "AIKit"]
$transcriptParams.languages:=["en"]

$resultTranscription:=$client.audio.transcriptions.create($audioFile; $models.transcriptions; $transcriptParams)

If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe with keywords: "+JSON Stringify:C1217($resultTranscription.errors)))
	ASSERT:C1129(Length:C16($resultTranscription.text)>0; "Transcription text must not be empty")
End if 

// MARK:- Test Transcription of a blob without file name
$resultTranscription:=$client.audio.transcriptions.create($audioFile.getContent(); $models.transcriptions)

If (Asserted:C1132(Bool:C1537($resultTranscription.success); "Cannot transcribe a blob: "+JSON Stringify:C1217($resultTranscription.errors)))
	ASSERT:C1129(Length:C16($resultTranscription.text)>0; "Transcription text must not be empty")
End if 

// MARK:- Test API error
var $badResult:=$client.audio.speech.create("Hello"; "bad"; $models.voices[0])
If (Asserted:C1132(Not:C34($badResult.success); "A bad model must fail"))
	ASSERT:C1129($badResult.errors.length>0; "A bad model must give errors")
	ASSERT:C1129($badResult.asBlob()=Null:C1517; "No blob on API error")
End if 
