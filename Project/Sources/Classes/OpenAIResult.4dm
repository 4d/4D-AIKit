// The HTTP request used
property request : 4D:C1709.HTTPRequest

// Cache if parsed response
property _parsed : Object

// to force terminated'
property _terminated : Boolean

// to force errors'
property _errors : Collection

// Errors on SSE packets skipped during a stream, set on the terminate result.
property _streamErrors : Collection

// True if success ie. response receive and no API errors.
Function get success : Boolean
	If ((This:C1470.request=Null:C1517) || (This:C1470.request.response=Null:C1517))
		return False:C215
	End if 
	return (300>This:C1470.request.response.status) && (This:C1470.request.response.status>=200)
	
	// True if the requested is terminated
Function get terminated : Boolean
	return This:C1470._terminated || ((This.request#Null) && This.request.terminated)
	
Function _objectBody() : Object
	If (This:C1470._parsed#Null:C1517)
		return This:C1470._parsed
	End if 
	Case of 
		: ((This:C1470.request=Null:C1517) || (This:C1470.request.response=Null:C1517))
			return Null:C1517
		: (This:C1470.request.response.body=Null:C1517)
			return Null:C1517
		: (Value type:C1509(This:C1470.request.response.body)=Is object:K8:27)
			If (OB Instance of:C1731(This:C1470.request.response.body; 4D:C1709.Blob))
				return Null:C1517  // binary content, not a parsed body
			End if
			return This:C1470.request.response.body
		: (Value type:C1509(This:C1470.request.response.body)=Is text:K8:3)  // sometime not decoded, maybe some errors do not return content type
			Case of 
				: (Length:C16(This:C1470.request.response.body)=0)
					return Null:C1517
					//%W-533.1
				: (This:C1470.request.response.body[[1]]="<")  // html/xml
					//%W+533.1
					return Null:C1517
				Else 
					Try
						var $parsed:=(JSON Parse:C1218(This:C1470.request.response.body))
						If (Value type:C1509($parsed)=Is object:K8:27)
							If (Not:C34(OB Is shared:C1759(This:C1470)))  // a shared copy cannot cache without Use
								This:C1470._parsed:=$parsed
							End if 
							return $parsed
						End if 
					Catch
						// ignore
						Try(True:C214)  // reset errors stack
					End try
			End case 
			
	End case 
	
	// List of errors if any
Function get errors : Collection
	
	If (This:C1470._errors#Null:C1517)
		return This:C1470._errors
	End if 
	
	If ((This:C1470.request.errors#Null:C1517) && (This:C1470.request.errors.length>0))
		return This:C1470.request.errors
	End if 
	
	If (This:C1470.request.response=Null:C1517)
		return []
	End if 
	
	var $body:=This:C1470._objectBody()
	If ((($body#Null:C1517) && ($body.error#Null:C1517)) || (This:C1470.request.response.status>=300))
		return [cs:C1710.OpenAIError.new(This:C1470.request.response; $body)]
	End if

	If ((This:C1470._streamErrors#Null:C1517) && (This:C1470._streamErrors.length>0))
		return This:C1470._streamErrors  // success could be True: data is there but incomplete
	End if

	return []
	
Function throw()
	var $error : Object
	For each ($error; This:C1470.errors || [])
		throw:C1805($error)
	End for each 
	
	// The response headers
Function get headers : Object
	If (This:C1470.request.response=Null:C1517)
		return Null:C1517
	End if 
	return This:C1470.request.response.headers
	
	// RateLimit information
	// https://developers.openai.com/api/docs/guides/rate-limits
Function get rateLimit : Object
	If (This:C1470.headers=Null:C1517)
		return Null:C1517
	End if 
	// https://developers.openai.com/api/docs/guides/rate-limits#rate-limits-in-headers
	return {limit: {request: (This:C1470.headers["x-ratelimit-limit-requests"]#Null:C1517) ? Num:C11(This:C1470.headers["x-ratelimit-limit-requests"]) : Null:C1517; \
		tokens: (This:C1470.headers["x-ratelimit-limit-tokens"]#Null:C1517) ? Num:C11(This:C1470.headers["x-ratelimit-limit-tokens"]) : Null:C1517}; \
		remaining: {request: (This:C1470.headers["x-ratelimit-remaining-requests"]#Null:C1517) ? Num:C11(This:C1470.headers["x-ratelimit-remaining-requests"]) : Null:C1517; \
		tokens: (This:C1470.headers["x-ratelimit-remaining-tokens"]#Null:C1517) ? Num:C11(This:C1470.headers["x-ratelimit-remaining-tokens"]) : Null:C1517}; \
		reset: {request: This:C1470.headers["x-ratelimit-reset-requests"]; tokens: This:C1470.headers["x-ratelimit-reset-tokens"]}}
	
Function get usage : Object
	var $body:=This:C1470._objectBody()
	If ($body=Null:C1517)
		return Null:C1517
	End if 
	return $body.usage
	
Function _shouldRetry() : Boolean
	If (This:C1470.request.response=Null:C1517)
		return False:C215
	End if 
	
	If ((This:C1470.headers#Null:C1517) && (This:C1470.headers["x-should-retry"]#Null:C1517))
		return This:C1470.headers["x-should-retry"]="true"  // XXX could check if false
	End if 
	
	return ((This:C1470.request.response.status=408) || (This:C1470.request.response.status=409) || (This:C1470.request.response.status=429) || (This:C1470.request.response.status>=500))
	
Function _retryAfterValue : Integer
	If (This:C1470.headers=Null:C1517)
		return 0
	End if 
	
	If (This:C1470.headers["retry-after-ms"]#Null:C1517)
		return Num:C11(This:C1470.headers["retry-after-ms"])/1000
	End if 
	
	If (This:C1470.headers["retry-after"]=Null:C1517)
		return 0
	End if 
	
	If (Match regex:C1019("^[0-9]+$"; This:C1470.headers["retry-after"]))
		return Num:C11(This:C1470.headers["retry-after"])
	End if 
	
	var $date:=Date:C102(This:C1470.headers["retry-after"])
	var $time:=Time:C179(This:C1470.headers["retry-after"])
	
	return ($date-Current date:C33)*86400+($time-Current time:C178)
	
Function _failWith($errors : Collection)
	This:C1470._errors:=$errors
	This:C1470._terminated:=True:C214
	
	// MARK:- utils
	
	// http request seems to not be sharable
Function _requestSharable()
	This:C1470.request:={agent: Null:C1517; \
		dataType: This:C1470.request.dataType; \
		encoding: This:C1470.request.encoding; \
		errors: This:C1470.request.errors; \
		headers: This:C1470.request.headers; \
		method: This:C1470.request.method; \
		protocol: This:C1470.request.protocol; \
		response: This:C1470.request.response; \
		returnResponseBody: This:C1470.request.returnResponseBody; \
		terminate: Formula:C1597(1); \
		terminated: This:C1470.request.terminated; \
		timeout: This:C1470.request.timeout; \
		url: This:C1470.request.url; \
		wait: Formula:C1597(1)}
	
	
	