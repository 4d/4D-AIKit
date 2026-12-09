// API resource for OpenAI Audio endpoints
// https://developers.openai.com/api/reference/resources/audio

// The transcriptions (speech-to-text)
property transcriptions : cs:C1710.OpenAIAudioTranscriptionsAPI

// The speech generation (text-to-speech)
property speech : cs:C1710.OpenAIAudioSpeechAPI

Class extends OpenAIAPIResource

Class constructor($client : cs:C1710.OpenAI)
	Super:C1705($client)
	This:C1470.transcriptions:=cs:C1710.OpenAIAudioTranscriptionsAPI.new($client)
	This:C1470.speech:=cs:C1710.OpenAIAudioSpeechAPI.new($client)
