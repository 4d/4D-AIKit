
property embeddings : Text:="text-embedding-ada-002"
property chats : Text:="gpt-4o-mini"
property images : Text:="dall-e-2"
property moderation : Text:="omni-moderation-latest"

// audio
property speech : Text  // empty if the server has no speech model: the speech tests are skipped
property voices : Collection  // three voices of the speech model
property speechFormat : Text:="opus"  // a format other than the default one
property speechSpeed : Real:=1.25
property transcriptions : Text:="gpt-transcribe"
property transcriptionFormats : Collection  // the supported response_format values

Class constructor($client : cs:C1710.OpenAI)
	
	// gpt-transcribe has only the json and text formats
	This:C1470.speech:="gpt-4o-mini-tts"
	This:C1470.voices:=["alloy"; "echo"; "nova"]
	This:C1470.transcriptionFormats:=["json"; "text"]
	
	Case of
		: (Position:C15("api.openai.com"; $client.baseURL)>0)

			// OpenAI shuts down all its /audio/speech models on 2027-01-06: no speech model left to test.
			// A mock or another compatible server keeps the speech tests.
			If (Current date:C33>=!2027-01-06!)
				This:C1470.speech:=""
			End if

		: ((Position:C15("ollama"; $client.baseURL)>0) || (Position:C15(":11434"; $client.baseURL)>0))
			
			This:C1470.embeddings:="nomic-embed-text"
			This:C1470.chats:="llama3"
			
			// ollama pull phonon; ollama pull lfm3-audio
			This:C1470.speech:="phonon"
			This:C1470.voices:=["default"; "Freya"; "Zoey"]
			This:C1470.speechFormat:="pcm"  // wav (default) or pcm only
			This:C1470.speechSpeed:=1  // only 1
			This:C1470.transcriptions:="lfm3-audio"
			This:C1470.transcriptionFormats:=["json"; "text"; "verbose_json"]
			
		: (Position:C15("mistral"; $client.baseURL)>0)
			
			This:C1470.embeddings:="mistral-embed"
			This:C1470.chats:="ministral-3b-2410"
			
		: (Position:C15("api.anthropic.com"; $client.baseURL)>0)
			
			This:C1470.embeddings:=""
			This:C1470.chats:="claude-haiku-4-5"
			
		: (Position:C15("googleapis"; $client.baseURL)>0)
			
			This:C1470.embeddings:="gemini-embedding-001"
			This:C1470.chats:="gemini-3-flash-preview"
			
	End case 
	
	// XXX: could check $client.models.list()