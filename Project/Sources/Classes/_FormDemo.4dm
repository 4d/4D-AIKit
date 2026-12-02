singleton Class constructor
	
Function get client : cs:C1710.OpenAI
	return Form:C1466.openAI
	
Function get model : Text
	return Form:C1466.models.currentValue
	
Function onLoad()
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
	Form:C1466.modelsByPage[9]:=["gpt-4o-mini-tts"; "tts-1"; "tts-1-hd"]  // speech models
	Form:C1466.modelsByPage[10]:=[]  // voices: the server chooses the model of a voice created from a prompt
	Form:C1466.modelsByPage[11]:=[]  // voice consents
	
	// audio
	Form:C1466.audioVoices:={values: ["alloy"; "ash"; "ballad"; "cedar"; "coral"; "echo"; "fable"; "marin"; "nova"; "onyx"; "sage"; "shimmer"; "verse"]; index: 0}
	Form:C1466.audioFormats:={values: ["mp3"; "wav"; "opus"; "aac"; "flac"]; index: 0}
	Form:C1466.transcriptionModels:={values: ["gpt-transcribe"; "gpt-4o-transcribe"; "gpt-4o-mini-transcribe"; "whisper-1"]; index: 0}
	Form:C1466.audioStatus:=""
	Form:C1466.transcription:=""
	
	// voices and voice consents
	Form:C1466.voicesList:=[]
	Form:C1466.voiceStatus:=""
	Form:C1466.consentsList:=[]
	Form:C1466.consentStatus:=""
	Form:C1466.consentDetail:=""
	Form:C1466.consentName:=""
	Form:C1466.consentLanguage:="en-US"
	
	Form:C1466.models:={values: Form:C1466.modelsByPage[1]; index: 0}
	
	Form:C1466.chats:=[]
	Form:C1466.roleEmoticon:=This:C1470.roleEmoticon
	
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
			
		: (FORM Get current page:C276=10)  // voices
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Describe a voice to create it from a prompt")
			
			This:C1470.refreshVoices()
			
		: (FORM Get current page:C276=11)  // voice consents
			
			OBJECT SET PLACEHOLDER:C1295(*; "userPrompt"; "Refresh the consent recordings")
			OBJECT SET ENABLED:C1123(*; "userPrompt"; False:C215)
			
			If (Length:C16(String:C10(Form:C1466.openAI.apiKey))>0)
				This:C1470.refreshConsents()
			End if 
			
	End case 
	
	
Function onClicked()
	
	If ((Length:C16(String:C10(Form:C1466.prompt))=0) && (FORM Get current page:C276#5) && (FORM Get current page:C276#11))
		ALERT:C41("Please fill the prompt")
		return 
	End if 
	
	If (Shift down:C543)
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
			
		: (FORM Get current page:C276=10)  // voices
			
			This:C1470.createVoiceFromPrompt()
			
		: (FORM Get current page:C276=11)  // voice consents
			
			This:C1470.refreshConsents()
			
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
		If (FORM Get current page:C276=5)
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
	
	// a custom voice is sent as {id: "voice_…"}, a built-in one by its name
	var $voice:=cs:C1710.OpenAIAudioVoice.new(String:C10(Form:C1466.audioVoices.currentValue) || "alloy").reference
	
	This:C1470.client.audio.speech.create(Form:C1466.prompt; This:C1470.model; $voice; $parameters)
	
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

	// MARK:- Voices

	// Click on a button of the voices or voice consents pages
Function onVoiceAction($name : Text)
	Case of
		: ($name="VoicesRefreshButton")
			This.refreshVoices()
		: ($name="VoicesUseButton")
			This.useVoiceForSpeech()
		: ($name="VoicesDeleteButton")
			This.deleteVoice()
		: ($name="VoicesForgetButton")
			This.forgetVoice()
		: ($name="VoicesSampleButton")
			This.createVoiceFromSample(String(Form.selectedConsent.id))
		: ($name="VoicesAddButton")
			This.addVoiceId()
		: ($name="VoicesSaveButton")
			This.saveVoices()
		: ($name="VoicesLoadButton")
			This.loadVoices()
		: ($name="ConsentsRefreshButton")
			This.refreshConsents()
		: ($name="ConsentsRetrieveButton")
			This.retrieveConsent()
		: ($name="ConsentsRenameButton")
			This.renameConsent()
		: ($name="ConsentsDeleteButton")
			This.deleteConsent()
		: ($name="ConsentsVoiceButton")
			If (Form.selectedConsent=Null)
				ALERT("Select a consent recording first")
			Else
				This.createVoiceFromSample(String(Form.selectedConsent.id))
			End if
		: ($name="ConsentsFileInput")
			This.selectConsentFile()
		: ($name="ConsentsUploadButton")
			This.uploadConsent()
	End case

	// The built-in voices of the server, then the custom voices of the client (no request for OpenAI)
Function refreshVoices()
	This.client.audio.voices.list({formula: Formula(cs._FormDemo.me.onVoicesReceive($1))})

Function onVoicesReceive($result : cs.OpenAIAudioVoiceListResult)

	If ($result.success)

		Form.voicesList:=$result.voices
		Form.voiceStatus:=String(Form.voicesList.length)+" voices, of which "+String(This.client.audio.voices.custom.length)+" custom"

		// the voices to choose on the Audio page
		var $ids : Collection:=Form.voicesList.extract("id")
		If ($ids.length>0)
			var $index : Integer:=$ids.indexOf(String(Form.audioVoices.currentValue))
			Form.audioVoices:={values: $ids; index: ($index<0) ? 0 : $index}
		End if

	Else

		Form.voiceStatus:="Voices could not be listed"
		ALERT(JSON Stringify($result.errors))

	End if

	// Select the voice on the Audio page
Function useVoiceForSpeech()
	If (Form.selectedVoice=Null)
		ALERT("Select a voice first")
		return
	End if

	var $ids : Collection:=Form.audioVoices.values.copy()
	var $index:=$ids.indexOf(Form.selectedVoice.id)
	If ($index<0)
		$ids.push(Form.selectedVoice.id)
		$index:=$ids.length-1
	End if
	Form.audioVoices:={values: $ids; index: $index}

	FORM GOTO PAGE(9)

	// Create a voice from the prompt: the description of the voice
Function createVoiceFromPrompt()
	var $name:=Request("Name of the new voice"; "")
	If ((OK=0) || (Length($name)=0))
		This.enableSendButton(True)
		return
	End if

	var $parameters:=cs.OpenAIAudioVoiceParameters.new({\
		type: "prompt"; \
		prompt: Form.prompt; \
		formula: Formula(cs._FormDemo.me.onVoiceCreated($1))})
	If (Length(String(This.model))>0)
		$parameters.model:=This.model
	End if

	Form.voiceStatus:="Creating the voice "+$name+" from a prompt…"
	This.client.audio.voices.create($name; $parameters)

	// Create a voice from an audio sample, authorized by a consent recording
Function createVoiceFromSample($consentId : Text)
	If (Not(This.ensureApiKey()))
		return
	End if

	If (Length($consentId)=0)
		var $default : Text:=(Form.consentsList.length>0) ? String(Form.consentsList[0].id) : ""
		$consentId:=Request("ID of the consent recording (see the Voice consents page)"; $default)
		If ((OK=0) || (Length($consentId)=0))
			return
		End if
	End if

	var $document : Text:=Select document(Folder(fk home folder).platformPath; ".flac;.mp3;.mp4;.mpeg;.mpga;.m4a;.ogg;.wav;.webm"; "Select the audio sample of the voice (at most 60 seconds)"; 0)
	If (OK=0)
		return
	End if
	var $sample:=File(Document; fk platform path)

	var $name:=Request("Name of the new voice"; $sample.name)
	If ((OK=0) || (Length($name)=0))
		return
	End if

	Form.voiceStatus:="Creating the voice "+$name+" from "+$sample.fullName+"…"
	This.client.audio.voices.create($name; {\
		audio_sample: $sample; \
		consent: $consentId; \
		formula: Formula(cs._FormDemo.me.onVoiceCreated($1))})

Function onVoiceCreated($result : cs.OpenAIAudioVoiceResult)

	This.enableSendButton(True)

	If ($result.success)

		// an asynchronous creation does not add the voice to the custom voices
		This.client.audio.voices.add($result.voice)
		Form.voiceStatus:="Voice created: "+String($result.voice.id)
		This.refreshVoices()

	Else

		Form.voiceStatus:="Voice creation failed"
		ALERT(JSON Stringify($result.errors))

	End if

	// Add a voice created elsewhere, by its ID
Function addVoiceId()
	var $id:=Request("ID of the voice (voice_…)"; "")
	If ((OK=0) || (Length($id)=0))
		return
	End if

	This.client.audio.voices.add($id)
	This.refreshVoices()

	// Delete the custom voice on the server
Function deleteVoice()
	If (Form.selectedVoice=Null)
		ALERT("Select a voice first")
		return
	End if

	If (Not(Bool(Form.selectedVoice.custom)))
		ALERT("Only custom voices can be deleted")
		return
	End if

	CONFIRM("Delete the voice "+String(Form.selectedVoice.name)+" on the server?")
	If (OK=0)
		return
	End if

	If (Not(This.ensureApiKey()))
		return
	End if

	var $id : Text:=Form.selectedVoice.id
	This.client.audio.voices.delete($id; {formula: Formula(cs._FormDemo.me.onVoiceDeleted($1; $id))})

Function onVoiceDeleted($result : cs.OpenAIAudioVoiceDeletedResult; $id : Text)

	If ($result.success)

		// an asynchronous deletion does not remove the voice from the custom voices
		This.client.audio.voices.remove($id)
		Form.voiceStatus:="Voice deleted: "+$id
		This.refreshVoices()

	Else

		ALERT(JSON Stringify($result.errors))

	End if

	// Remove the custom voice from the client only: it stays on the server
Function forgetVoice()
	If (Form.selectedVoice=Null)
		ALERT("Select a voice first")
		return
	End if

	If (This.client.audio.voices.remove(String(Form.selectedVoice.id)))
		This.refreshVoices()
	Else
		ALERT("Only custom voices can be forgotten")
	End if

	// Save the custom voices into a JSON file, to load them in another session
Function saveVoices()
	var $default : Text:=Folder(fk desktop folder).platformPath+"voices.json"
	var $document : Text:=Select document($default; ".json"; "Save the custom voices"; File name entry)
	If (OK=0)
		return
	End if

	var $file:=File(Document; fk platform path)
	If (This.client.audio.voices.save($file))
		Form.voiceStatus:=String(This.client.audio.voices.custom.length)+" custom voices saved into "+$file.path
	Else
		ALERT("The voices could not be saved into "+$file.path)
	End if

Function loadVoices()
	var $document : Text:=Select document(Folder(fk desktop folder).platformPath; ".json"; "Load custom voices"; 0)
	If (OK=0)
		return
	End if

	var $file:=File(Document; fk platform path)
	If (This.client.audio.voices.load($file))
		This.refreshVoices()
	Else
		ALERT("No voices in "+$file.path)
	End if

	// MARK:- Voice consents

Function refreshConsents()
	This.client.audio.voiceConsents.list({limit: 100; formula: Formula(cs._FormDemo.me.onConsentsReceive($1))})

Function onConsentsReceive($result : cs.OpenAIAudioVoiceConsentListResult)

	This.enableSendButton(True)

	If ($result.success)

		Form.consentsList:=$result.consents || []
		Form.consentStatus:=String(Form.consentsList.length)+" consent recordings"+($result.has_more ? " (more on the server)" : "")

	Else

		Form.consentStatus:="Consent recordings could not be listed"
		ALERT(JSON Stringify($result.errors))

	End if

Function selectConsentFile()
	var $document : Text:=Select document(Folder(fk home folder).platformPath; ".flac;.mp3;.mp4;.mpeg;.mpga;.m4a;.ogg;.wav;.webm"; "Select the consent recording"; 0)
	If (OK=1)
		Form.consentFile:=File(Document; fk platform path)
		If (Length(String(Form.consentName))=0)
			Form.consentName:=Form.consentFile.name
		End if
	End if

	// Upload the consent recording: the voice owner reading the consent phrase
Function uploadConsent()
	Case of
		: (Form.consentFile=Null)
			ALERT("Select the consent recording")
			return
		: (Length(String(Form.consentName))=0)
			ALERT("Fill the name of the consent recording")
			return
		: (Length(String(Form.consentLanguage))=0)
			ALERT("Fill the language of the consent phrase, ie. en-US")
			return
	End case

	If (Not(This.ensureApiKey()))
		return
	End if

	Form.consentStatus:="Uploading "+Form.consentFile.fullName+"…"
	This.client.audio.voiceConsents.create(Form.consentFile; Form.consentName; Form.consentLanguage; {formula: Formula(cs._FormDemo.me.onConsentReceive($1))})

	// Get the consent recording from the server
Function retrieveConsent()
	If (Form.selectedConsent=Null)
		ALERT("Select a consent recording first")
		return
	End if

	This.client.audio.voiceConsents.retrieve(Form.selectedConsent.id; {formula: Formula(cs._FormDemo.me.onConsentReceive($1))})

Function renameConsent()
	If (Form.selectedConsent=Null)
		ALERT("Select a consent recording first")
		return
	End if

	var $name:=Request("New name of the consent recording"; String(Form.selectedConsent.name))
	If ((OK=0) || (Length($name)=0))
		return
	End if

	This.client.audio.voiceConsents.update(Form.selectedConsent.id; $name; {formula: Formula(cs._FormDemo.me.onConsentReceive($1))})

	// Result of create, retrieve and update
Function onConsentReceive($result : cs.OpenAIAudioVoiceConsentResult)

	If ($result.success)

		Form.consentDetail:=JSON Stringify($result.consent; *)
		Form.consentStatus:="Consent recording "+String($result.consent.id)
		This.refreshConsents()

	Else

		Form.consentStatus:="Request failed"
		ALERT(JSON Stringify($result.errors))

	End if

Function deleteConsent()
	If (Form.selectedConsent=Null)
		ALERT("Select a consent recording first")
		return
	End if

	CONFIRM("Delete the consent recording "+String(Form.selectedConsent.name)+"?")
	If (OK=0)
		return
	End if

	This.client.audio.voiceConsents.delete(Form.selectedConsent.id; {formula: Formula(cs._FormDemo.me.onConsentDeleted($1))})

Function onConsentDeleted($result : cs.OpenAIAudioVoiceConsentDeletedResult)

	If ($result.success)

		Form.consentDetail:=JSON Stringify($result.deleted; *)
		Form.consentStatus:="Consent recording deleted"
		This.refreshConsents()

	Else

		ALERT(JSON Stringify($result.errors))

	End if
