singleton Class constructor
	
Function get client : cs:C1710.OpenAI
	return Form:C1466.openAI
	
Function get model : Text
	return Form:C1466.models.currentValue
	
Function onLoad()
	Form:C1466.providers:={values: ["OpenAI"; "Ollama"]; index: 0}
	This:C1470.onProviderChange()

	Form:C1466.chats:=[]
	Form:C1466.roleEmoticon:=This:C1470.roleEmoticon

	// The client and the models of the selected provider: OpenAI, or a local Ollama server
Function onProviderChange()
	If (This:C1470.isOllama)
		This:C1470.useOllama()
	Else
		This:C1470.useOpenAI()
	End if

	Form:C1466.models:={values: Form:C1466.modelsByPage[FORM Get current page:C276]; index: 0}

Function get isOllama : Boolean
	return String:C10(Form:C1466.providers.currentValue)="Ollama"

Function useOllama()
	Form:C1466.openAI:=cs:C1710.OpenAI.new({baseURL: "http://127.0.0.1:11434/v1"; apiKey: "ollama"})  // the key is not checked

	// the chat models are the local ones, see onModelReceive; no image generation nor moderation
	Form:C1466.modelsByPage:=[]
	var $page : Integer
	For ($page; 1; 8)
		Form:C1466.modelsByPage[$page]:=[]
	End for
	Form:C1466.modelsByPage[9]:=["phonon"]  // ollama pull phonon

	// audio: phonon makes wav or pcm only, `ollama show phonon` lists all its voices
	Form:C1466.audioVoices:={values: ["default"; "Freya"; "Zoey"; "Easton"; "Harper"; "Hugh"; "Imogen"; "Miles"; "Teddy"]; index: 0}
	Form:C1466.audioFormats:={values: ["wav"; "pcm"]; index: 0}
	Form:C1466.transcriptionModels:={values: ["lfm3-audio"]; index: 0}  // a model with audio input: ollama pull lfm3-audio
	Form:C1466.audioStatus:=""
	Form:C1466.transcription:=""

	This:C1470.getModels()

Function useOpenAI()
	Form:C1466.openAI:=cs:C1710.OpenAI.new()
	
	If ((Length:C16(Form:C1466.openAI.apiKey)=0) && (Folder:C1567(fk home folder:K87:24).file(".openai").exists))
		Form:C1466.openAI.apiKey:=Folder:C1567(fk home folder:K87:24).file(".openai").getText()
	End if 
	
	Form:C1466.modelsByPage:=[]
	Form:C1466.modelsByPage[1]:=["gpt-4o-mini"; "gpt-4o"]
	Form:C1466.modelsByPage[2]:=["dall-e-2"; "dall-e-3"]
	Form:C1466.modelsByPage[3]:=["gpt-4o-mini"]
	Form:C1466.modelsByPage[4]:=["omni-moderation-latest"; "text-moderation-latest"; "text-moderation-stable"; "text-moderation-007"; "omni-moderation-2024-9-26"]
	Form:C1466.modelsByPage[5]:=[]
	Form:C1466.modelsByPage[6]:=["text-embedding-3-small"; "text-embedding-3-large"; "text-embedding-ada-002"]
	Form:C1466.modelsByPage[7]:=Form:C1466.modelsByPage[3]
	Form:C1466.modelsByPage[8]:=Form:C1466.modelsByPage[1]
	Form:C1466.modelsByPage[9]:=["gpt-4o-mini-tts"]  // speech models: OpenAI shuts them all down on 2027-01-06, use another server after
	
	// audio
	Form:C1466.audioVoices:={values: ["alloy"; "ash"; "ballad"; "cedar"; "coral"; "echo"; "fable"; "marin"; "nova"; "onyx"; "sage"; "shimmer"; "verse"]; index: 0}
	Form:C1466.audioFormats:={values: ["mp3"; "wav"; "opus"; "aac"; "flac"]; index: 0}
	Form:C1466.transcriptionModels:={values: ["gpt-transcribe"]; index: 0}  // the other OpenAI models shut down on 2027-02-26
	Form:C1466.audioStatus:=""
	Form:C1466.transcription:=""
	
Function onPageChange()
	Form:C1466.models:={values: Form:C1466.modelsByPage[FORM Get current page:C276]; index: 0}
	
	OBJECT SET ENABLED:C1123(*; "userPrompt"; True:C214)
	OBJECT SET VISIBLE:C603(*; "userPrompt"; True:C214)
	
	Case of 
		: ((FORM Get current page:C276=1) || (FORM Get current page:C276=7))  // chat
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Talk to your assistant")
			
		: (FORM Get current page:C276=2)  // image
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Describe the image to generate")
			
		: (FORM Get current page:C276=3)  // vision
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Ask anything about the image. ex: Could you describe the image")
			
		: (FORM Get current page:C276=4)  // moderation
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Propose sentence to analyse")
			
		: (FORM Get current page:C276=5)  // model
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Connect and refresh model")
			OBJECT SET ENABLED:C1123(*; "userPrompt"; False:C215)
			
		: (FORM Get current page:C276=6)  // embeddings
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Sentence to vectorize")
			
		: (FORM Get current page:C276=8)  // files
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Ask a question about the selected file...")
			
			// Load files when entering the page
			This:C1470.getFiles()
			
		: (FORM Get current page:C276=9)  // audio
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Text to read aloud")
			
	End case 
	
	
Function onClicked()
	
	If ((Length:C16(String:C10(Form:C1466.prompt))=0) && (FORM Get current page:C276#5))
		ALERT:C41("Please fill the prompt")
		return 
	End if 
	
	If (Shift down:C543 && Not:C34(This:C1470.isOllama))
		Form:C1466.openAI.apiKey:=""
		
		If ((Folder:C1567(fk home folder:K87:24).file(".openai").exists))
			Form:C1466.openAI.apiKey:=Folder:C1567(fk home folder:K87:24).file(".openai").getText()
			This:C1470.getModels()
		End if 
		
	End if 
	
	If (Not:C34(This:C1470.ensureApiKey()))
		return 
	End if 
	
	This:C1470.enableSendButton(False:C215)
	
	Case of 
		: (FORM Get current page:C276=1)  // chat
			
			This:C1470.sendChat()
			
		: (FORM Get current page:C276=2)  // image
			
			This:C1470.sendImage()
			
		: (FORM Get current page:C276=3)  // vision
			
			This:C1470.sendVision()
			
		: (FORM Get current page:C276=4)  // moderation
			
			This:C1470.sendModeration()
			
		: (FORM Get current page:C276=5)  // model
			
			This:C1470.getModels()
			
		: (FORM Get current page:C276=6)  // embeddings
			
			This:C1470.sendEmbeddings()
			
		: (FORM Get current page:C276=7)  // chat helper
			
			This:C1470.sendChatHelper()
			
		: (FORM Get current page:C276=8)  // files
			
			This:C1470.askFileQuestion()
			
		: (FORM Get current page:C276=9)  // audio
			
			This:C1470.sendSpeech()
			
	End case 
	
	Form:C1466.prompt:=""
	
	
	// True if the client has an API key, after asking it if needed
Function ensureApiKey() : Boolean
	If (Length:C16(String:C10(Form:C1466.openAI.apiKey))>0)
		return True:C214
	End if 
	
	ALERT:C41("Your must configure")
	var $key:=Request:C163("Open API key"; "")
	If ((OK=1) && (Length:C16($key)>0))
		Form:C1466.openAI.apiKey:=$key
		This:C1470.getModels()
		return True:C214
	End if 
	return False:C215
	
Function enableSendButton($enable : Boolean)
	OBJECT SET ENABLED:C1123(*; "SendButton"; $enable)
	
	OBJECT SET TITLE:C194(*; "SendButton"; $enable ? "➤✨" : "⏳✨")
	
	// MARK:- Chat
Function _formatChat()
	
	var $chat:=""
	var $message : Object
	For each ($message; Form:C1466.messages)
		
		
		$chat+=This:C1470.roleEmoticon($message.role)+" "
		Case of 
			: ($message.content#Null:C1517)
				$chat+=$message.content+" \n\n"
				
			: ($message.tool_calls#Null:C1517)
				
				$chat+="...["+$message.tool_calls.map(Formula:C1597($1.value.function.name)).join(",")+"] \n\n"
				
			Else 
				
		End case 
		
	End for each 
	
	If (Length:C16(String:C10(Form:C1466.streamed))>0)
		$chat+="🤖 "+String:C10(Form:C1466.streamed)
	End if 
	
	Form:C1466.chat:=$chat
	
Function sendChat()
	
	var $options : cs:C1710.OpenAIChatCompletionsParameters:={\
		stream: Bool:C1537(Form:C1466.stream); \
		model: This:C1470.model; \
		formula: Formula:C1597(Bool:C1537(Form:C1466.stream) ? cs:C1710._FormDemo.me.onStreamChatReceive($1) : cs:C1710._FormDemo.me.onChatReceive($1))}
	
	If ($options.stream)
		$options.stream_options:={include_usage: True:C214}
	End if 
	
	If (Bool:C1537(Form:C1466.tools))
		
		var $tool:={type: "function"; \
			function: {name: "get_database_table"; description: "Get the database table list."; parameters: {}; required: []; additionalProperties: False:C215}; \
			strict: True:C214}
		$options.tools:=[$tool]
	End if 
	
	
	If (Form:C1466.messages=Null:C1517)
		Form:C1466.messages:=[cs:C1710.OpenAIMessage.new({role: "system"; content: "You are a helpful assistant."})]
	End if 
	
	Form:C1466.messages.push({role: "user"; content: Form:C1466.prompt})
	
	Form:C1466.streamed:=""
	This:C1470._formatChat()
	
	This:C1470.client.chat.completions.create(Form:C1466.messages; $options)
	
Function onChatReceive($result : cs:C1710.OpenAIChatCompletionsResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		var $assistant:=$result.choice.message
		
		Form:C1466.messages.push($assistant)
		
		This:C1470._formatChat()
		
		If ($assistant.tool_calls#Null:C1517)
			// XXX: here we respond to the one tool installed, we must execute a tool according to its name
			var $toolReponse:=cs:C1710.OpenAIMessage.new()
			$toolReponse.role:="tool"
			$toolReponse.tool_call_id:=$assistant.tool_calls.first().id
			$toolReponse.content:=JSON Stringify:C1217(OB Keys:C1719(ds:C1482))
			
			Form:C1466.messages.push($toolReponse)
			
			var $options : cs:C1710.OpenAIChatCompletionsParameters:={\
				stream: Bool:C1537(Form:C1466.stream); \
				model: This:C1470.model; \
				formula: Formula:C1597(Bool:C1537(Form:C1466.stream) ? cs:C1710._FormDemo.me.onStreamChatReceive($1) : cs:C1710._FormDemo.me.onChatReceive($1))}
			
			If ($options.stream)
				$options.stream_options:={include_usage: True:C214}
			End if 
			
			This:C1470.client.chat.completions.create(Form:C1466.messages; $options)
			
		End if 
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function onStreamChatReceive($result : cs:C1710.OpenAIChatCompletionsStreamResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		If ($result.terminated)
			
			Form:C1466.messages.push({role: "assistant"; content: Form:C1466.streamed})
			Form:C1466.streamed:=""
			
		Else 
			
			If ($result.choice#Null:C1517)  // could be null if usage send
				var $morceau:=$result.choice.delta.text
				Form:C1466.streamed+=$morceau
			End if 
			
		End if 
		
		This:C1470._formatChat()
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	// MARK:- model
	
Function getModels()
	var $options : cs:C1710.OpenAIParameters:={\
		formula: Formula:C1597(cs:C1710._FormDemo.me.onModelReceive($1))}
	
	This:C1470.client.models.list($options)
	
Function onModelReceive($result : cs:C1710.OpenAIModelListResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		Form:C1466.modelsRemote:=$result.models
		
		Form:C1466.modelsByPage[5]:=Form:C1466.modelsRemote.extract("id").sort()
		If (This:C1470.isOllama)  // the local models for the chat, vision, embeddings and files pages, except the audio ones
			var $audioModels : Collection:=Form:C1466.modelsByPage[9].combine(Form:C1466.transcriptionModels.values)
			var $chatModels : Collection:=Form:C1466.modelsByPage[5].filter(Formula:C1597($audioModels.indexOf(Split string:C1554($1.value; ":")[0])<0))
			var $page : Integer
			For each ($page; [1; 3; 6; 7; 8])
				Form:C1466.modelsByPage[$page]:=$chatModels
			End for each
		End if
		If ((FORM Get current page:C276=5) || This:C1470.isOllama)
			Form:C1466.models:={values: Form:C1466.modelsByPage[FORM Get current page:C276]; index: 0}
		End if 
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	
	// MARK:- image
	
Function sendImage()
	var $options : cs:C1710.OpenAIImageParameters:={\
		response_format: "b64_json"; \
		size: "512x512"; \
		model: This:C1470.model; \
		formula: Formula:C1597(cs:C1710._FormDemo.me.onImageReceive($1))}
	
	This:C1470.client.images.generate(Form:C1466.prompt; $options)
	
Function onImageReceive($result : cs:C1710.OpenAIImagesResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		Form:C1466.picture:=$result.image.asPicture()
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	// MARK:- Vision
Function sendVision()
	var $options:={\
		model: This:C1470.model; \
		formula: Formula:C1597(cs:C1710._FormDemo.me.onVisionReceive($1))}
	
	This:C1470.client.chat.vision.fromFile(Form:C1466.visionFile).prompt(Form:C1466.prompt; $options)
	
Function onVisionReceive($result : cs:C1710.OpenAIChatCompletionsResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		Form:C1466.vision:=$result.choice.message.text
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	
Function onVisionCliked()
	
	var $res:=Select document:C905(Folder:C1567(fk home folder:K87:24).platformPath; ".png"; "Select an image to analyse"; 0)
	If (OK=1)
		Form:C1466.visionFile:=File:C1566(Document; fk platform path:K87:2)
	End if 
	
Function onVisionDroped()
	// XXX file ?
	
	// MARK:- Moderation
Function sendModeration()
	var $options:={\
		formula: Formula:C1597(cs:C1710._FormDemo.me.onModerationReceive($1))}
	
	This:C1470.client.moderations.create(Form:C1466.prompt; This:C1470.model; $options)
	
Function onModerationReceive($result : cs:C1710.OpenAIModerationResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		Form:C1466.moderation:=JSON Stringify:C1217($result.moderation.results; *)
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	// MARK:- Embeddings
	
Function sendEmbeddings()
	var $options : cs:C1710.OpenAIEmbeddingsParameters:={\
		formula: Formula:C1597(cs:C1710._FormDemo.me.onEmbeddingsReceive($1))}
	
	This:C1470.client.embeddings.create(Form:C1466.prompt; This:C1470.model; $options)
	
Function onEmbeddingsReceive($result : cs:C1710.OpenAIEmbeddingsResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		Form:C1466.embeddings:=JSON Stringify:C1217($result.embeddings; *)+"\n"+JSON Stringify:C1217($result.embedding.embedding.toCollection(); *)
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	
	
	// MARK:- ChatHelper
	
Function roleEmoticon($role : Text) : Text
	Case of 
		: ($role="assistant")
			return "🤖"
		: ($role="user")
			return "👤"
		: ($role="tool")
			return "🛠️"
		Else 
			return ""
	End case 
	
Function createChatHelper()
	var $name:=Request:C163("Chat name?")
	If (Length:C16($name)=0)
		$name:="Chat "+String:C10(Form:C1466.chats.length+1)
	End if 
	
	var $stream:=Shift down:C543
	
	var $chat:=This:C1470.client.chat.create("You are a helpful assistant."; {stream: $stream; onTerminate: Formula:C1597(cs:C1710._FormDemo.me.onChatHelperReceive($1)); onData: Formula:C1597(cs:C1710._FormDemo.me.onChatHelperReceiveStream($1))})
	
	Form:C1466.chats.push({name: $name; chat: $chat})
	
	If (Form:C1466.chats.length=1)
		Form:C1466.currentChatIndex:=1
	End if 
	
Function removeChatHelper()
	
	If (Form:C1466.currentChatIndex>0)
		Form:C1466.chats.remove(Form:C1466.currentChatIndex-1)
	End if 
	
Function sendChatHelper()
	If (Form:C1466.currentChat=Null:C1517)
		This:C1470.enableSendButton(True:C214)
		ALERT:C41("Select or create a chat")
		return 
	End if 
	Form:C1466.currentChat.chat.prompt(Form:C1466.prompt)
	
Function onChatHelperReceive($result : cs:C1710.OpenAIChatCompletionsResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
	
Function onChatHelperReceiveStream($result : cs:C1710.OpenAIChatCompletionsStreamResult)
	
	// XXX: want to do something?
	
	// MARK:- Files
	
Function getFiles()
	var $options : cs:C1710.OpenAIParameters:={\
		formula: Formula:C1597(cs:C1710._FormDemo.me.onFilesReceive($1))}
	
	This:C1470.client.files.list($options)
	
Function onFilesReceive($result : cs:C1710.OpenAIFileListResult)
	
	If ($result.success)
		
		Form:C1466.filesRemote:=$result.files
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function uploadFile()
	
	var $res:=Select document:C905(Folder:C1567(fk home folder:K87:24).platformPath; "*.*"; "Select a file to upload"; 0)
	If (OK=1)
		var $file:=File:C1566(Document; fk platform path:K87:2)
		
		// Ask for purpose
		var $purpose:=Request:C163("File purpose (assistants, batch, fine-tune, vision, user_data, evals)"; "assistants")
		If (OK=0) || (Length:C16($purpose)=0)
			return 
		End if 
		
		var $options : cs:C1710.OpenAIParameters:={\
			formula: Formula:C1597(cs:C1710._FormDemo.me.onFileUploadReceive($1))}
		
		This:C1470.client.files.create($file; $purpose; $options)
	End if 
	
Function onFileUploadReceive($result : cs:C1710.OpenAIFileResult)
	
	If ($result.success)
		
		ALERT:C41("File uploaded successfully: "+$result.file.filename)
		
		// Refresh the file list
		cs:C1710._FormDemo.me.getFiles()
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function deleteFile()
	
	If (Form:C1466.selectedFile=Null:C1517)
		ALERT:C41("Please select a file to delete")
		return 
	End if 
	
	If (Not:C34(Shift down:C543))
		var $confirm:=Request:C163("Type 'DELETE' to confirm deletion of: "+Form:C1466.selectedFile.filename)
		If ($confirm#"DELETE")
			return 
		End if 
	End if 
	
	var $options : cs:C1710.OpenAIParameters:={\
		formula: Formula:C1597(cs:C1710._FormDemo.me.onFileDeleteReceive($1))}
	
	This:C1470.client.files.delete(Form:C1466.selectedFile.id; $options)
	
Function onFileDeleteReceive($result : cs:C1710.OpenAIFileDeletedResult)
	
	If ($result.success)
		
		ALERT:C41("File deleted successfully")
		
		// Refresh the file list
		cs:C1710._FormDemo.me.getFiles()
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function downloadFile()
	
	If (Form:C1466.selectedFile=Null:C1517)
		ALERT:C41("Please select a file to download")
		return 
	End if 
	
	// Ask user where to save the file
	var $defaultPath : Text:=Folder:C1567(fk desktop folder:K87:19).platformPath+Form:C1466.selectedFile.filename
	var $savePath : Text:=Select document:C905($defaultPath; "*"; "Save file as"; File name entry:K24:17)
	
	If (OK=0)
		return   // User cancelled
	End if 
	
	var $saveFile:=File:C1566(Document; fk platform path:K87:2)
	var $options:={formula: Formula:C1597(cs:C1710._FormDemo.me.onFileDownloadReceive($1; $saveFile))}
	
	This:C1470.client.files._content(Form:C1466.selectedFile.id; $options)
	
Function onFileDownloadReceive($result : cs:C1710.OpenAIResult; $saveFile : 4D:C1709.File)
	
	If ($result.success)
		
		If ($result.request.response.body#Null:C1517)
			
			// Save the content depending on the type
			Case of 
				: (Value type:C1509($result.request.response.body)=Is text:K8:3)
					$saveFile.setText($result.request.response.body)
					
				: (Value type:C1509($result.request.response.body)=Is BLOB:K8:12)
					$saveFile.setContent($result.request.response.body)
					
				Else 
					ALERT:C41("Unexpected content type")
					return 
			End case 
			
			ALERT:C41("File downloaded successfully to: "+$saveFile.path)
			
		Else 
			
			ALERT:C41("File content is empty")
			
		End if 
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function askFileQuestion()
	
	If (Form:C1466.selectedFile=Null:C1517)
		ALERT:C41("Please select a file first")
		This:C1470.enableSendButton(True:C214)
		return 
	End if 
	
	If (Length:C16(String:C10(Form:C1466.prompt))=0)
		ALERT:C41("Please enter a question")
		
		This:C1470.enableSendButton(True:C214)
		return 
	End if 
	
	// Get the selected model for file chat
	var $model : Text:=Form:C1466.models.currentValue
	If (Length:C16($model)=0)
		$model:="gpt-4o-mini"
	End if 
	
	// Initialize chat messages(no histoy)
	Form:C1466.fileMessages:=[cs:C1710.OpenAIMessage.new({role: "system"; content: "You are a helpful assistant."})]
	
	// Add user question to messages
	
	Form:C1466.fileMessages.push({role: "user"; content: [{type: "file"; file: {file_id: Form:C1466.selectedFile.id}}; {type: "text"; text: Form:C1466.prompt}]})
	
	// Format and display the conversation
	This:C1470._formatFileChat()
	
	var $options : cs:C1710.OpenAIChatCompletionsParameters:={\
		model: $model; \
		onTerminate: Formula:C1597(cs:C1710._FormDemo.me.onFileChatReceive($1))}
	
	This:C1470.client.chat.completions.create(Form:C1466.fileMessages; $options)
	
Function onFileChatReceive($result : cs:C1710.OpenAIChatCompletionsResult)
	
	If ($result.success)
		
		var $assistant:=$result.choice.message
		Form:C1466.fileMessages.push($assistant)
		
		This:C1470._formatFileChat()
		
	Else 
		
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	This:C1470.enableSendButton(True:C214)
	
Function _formatFileChat()
	
	var $chat:=""
	
	If (Form:C1466.fileMessages#Null:C1517)
		var $message : Object
		For each ($message; Form:C1466.fileMessages)
			
			$chat+=This:C1470.roleEmoticon($message.role)+" "
			
			If ($message.content#Null:C1517)
				Case of 
					: (Value type:C1509($message.content)=Is text:K8:3)
						$chat+=$message.content+"\n\n"
					: (Value type:C1509($message.content)=Is collection:K8:32)
						var $input : Object
						For each ($input; $message.content)
							
							Case of 
								: (String:C10($input.type)="file")
									
									var $fileName:="(unknown)"
									
									var $file : Object:=Form:C1466.filesRemote.filter(Formula:C1597($1.value.id=$input.file.file_id)).first()
									If ($file#Null:C1517)
										$fileName:=$file.filename
									End if 
									
									$chat+="📄 Selected File : "+$fileName+"(ID : "+$input.file.file_id+")\n\n"
									
								Else 
									$chat+=String:C10($input.text)+"\n\n"
							End case 
							
							
						End for each 
						
					: (Value type:C1509($message.content)=Is object:K8:27)
						TRACE:C157
				End case 
			End if 
			
		End for each 
	End if 
	
	Form:C1466.fileChat:=$chat
	
	// MARK:- Audio
	
	// Text to speech: the prompt is the text to read, with the model, the voice and the format of the page
Function sendSpeech()
	Form:C1466.audioStatus:="Generating speech…"
	Form:C1466.speechFormat:=String:C10(Form:C1466.audioFormats.currentValue) || "mp3"
	
	var $parameters:=cs:C1710.OpenAIAudioSpeechParameters.new({\
		response_format: Form:C1466.speechFormat; \
		formula: Formula:C1597(cs:C1710._FormDemo.me.onSpeechReceive($1))})
	
	This:C1470.client.audio.speech.create(Form:C1466.prompt; This:C1470.model; String:C10(Form:C1466.audioVoices.currentValue) || "alloy"; $parameters)
	
Function onSpeechReceive($result : cs:C1710.OpenAIAudioSpeechResult)
	
	This:C1470.enableSendButton(True:C214)
	
	If ($result.success)
		
		var $file:=Folder:C1567(Temporary folder:C486; fk platform path:K87:2).file("AIKitDemo_speech."+String:C10(Form:C1466.speechFormat))
		If ($result.saveToDisk($file))
			Form:C1466.speechFile:=$file
			Form:C1466.audioFile:=$file  // ready to be transcribed
			Form:C1466.audioStatus:="Speech generated: "+String:C10($file.size)+" bytes, "+$result.mimeType
		Else 
			Form:C1466.audioStatus:="No audio in the response"
		End if 
		
	Else 
		
		Form:C1466.audioStatus:="Speech failed"
		ALERT:C41(JSON Stringify:C1217($result.errors))
		
	End if 
	
Function playSpeech()
	If (Form:C1466.speechFile=Null:C1517)
		ALERT:C41("Generate a speech first")
		return 
	End if 
	PLAY:C290(Form:C1466.speechFile.platformPath; 0)  // asynchronous
	
Function showSpeechOnDisk()
	If (Form:C1466.speechFile=Null:C1517)
		ALERT:C41("Generate a speech first")
		return 
	End if 
	SHOW ON DISK:C922(Form:C1466.speechFile.platformPath)
	
	// Speech to text
Function selectAudioFile()
	var $document : Text:=Select document:C905(Folder:C1567(fk home folder:K87:24).platformPath; ".flac;.mp3;.mp4;.mpeg;.mpga;.m4a;.ogg;.wav;.webm"; "Select an audio file to transcribe"; 0)
	If (OK=1)
		Form:C1466.audioFile:=File:C1566(Document; fk platform path:K87:2)
	End if 
	
Function transcribeAudio()
	If (Form:C1466.audioFile=Null:C1517)
		ALERT:C41("Select an audio file, or generate a speech first")
		return 
	End if 
	
	If (Not:C34(This:C1470.ensureApiKey()))
		return 
	End if 
	
	Form:C1466.transcription:=""
	Form:C1466.audioStatus:="Transcribing "+Form:C1466.audioFile.fullName+"…"
	
	var $parameters : Object
	If (Bool:C1537(Form:C1466.audioStream))
		$parameters:={stream: True:C214; \
			onData: Formula:C1597(cs:C1710._FormDemo.me.onTranscriptionDelta($1)); \
			onTerminate: Formula:C1597(cs:C1710._FormDemo.me.onTranscriptionStreamEnd($1))}
	Else 
		$parameters:={formula: Formula:C1597(cs:C1710._FormDemo.me.onTranscriptionReceive($1))}
	End if 
	
	This:C1470.client.audio.transcriptions.create(Form:C1466.audioFile; String:C10(Form:C1466.transcriptionModels.currentValue) || "gpt-transcribe"; $parameters)
	
Function onTranscriptionReceive($result : cs:C1710.OpenAIAudioTranscriptionResult)
	
	If ($result.success)
		Form:C1466.transcription:=$result.text
		Form:C1466.audioStatus:="Transcribed"
	Else 
		Form:C1466.audioStatus:="Transcription failed"
		ALERT:C41(JSON Stringify:C1217($result.errors))
	End if 
	
Function onTranscriptionDelta($result : Object)
	If (String:C10($result.data.type)="transcript.text.delta")
		Form:C1466.transcription+=String:C10($result.data.delta)
	End if 
	
Function onTranscriptionStreamEnd($result : Object)
	
	If ($result.success)
		// the last event has the full text, also when the server ignores `stream`
		Form:C1466.transcription:=String:C10($result.data.text)
		Form:C1466.audioStatus:="Transcribed (stream)"
	Else 
		Form:C1466.audioStatus:="Transcription failed"
		ALERT:C41(JSON Stringify:C1217($result.errors))
	End if 
