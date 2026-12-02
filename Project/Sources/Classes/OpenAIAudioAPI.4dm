// API resource for OpenAI Audio endpoints
// https://developers.openai.com/api/reference/resources/audio

// The transcriptions (speech-to-text)
property transcriptions : cs:C1710.OpenAIAudioTranscriptionsAPI

// The speech generation (text-to-speech)
property speech : cs:C1710.OpenAIAudioSpeechAPI

// The custom voices: create and delete
property voices : cs:C1710.OpenAIAudioVoicesAPI

// The consent recordings needed to create a voice from an audio sample
property voiceConsents : cs:C1710.OpenAIAudioVoiceConsentsAPI

Class extends OpenAIAPIResource

Class constructor($client : cs:C1710.OpenAI)
	Super:C1705($client)
	This:C1470.transcriptions:=cs:C1710.OpenAIAudioTranscriptionsAPI.new($client)
	This:C1470.speech:=cs:C1710.OpenAIAudioSpeechAPI.new($client)
	This:C1470.voices:=cs:C1710.OpenAIAudioVoicesAPI.new($client)
	This:C1470.voiceConsents:=cs:C1710.OpenAIAudioVoiceConsentsAPI.new($client)
