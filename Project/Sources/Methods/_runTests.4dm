//%attributes = {}
// $resultFile: optional, updated before each test, to know where we are if the run is stopped or too long
#DECLARE($quiet : Boolean; $resultFile : 4D:C1709.File) : Object
var $tests : Object

$tests:={success: False:C215; status: "running"}

ARRAY TEXT:C222($tTxt_tests; 0)
METHOD GET NAMES:C1166($tTxt_tests; "test_@")
$tests.tests:=[]
ARRAY TO COLLECTION:C1563($tests.tests; $tTxt_tests)

$tests.tests:=$tests.tests.map(Formula:C1597({name: $1.value; status: "not run"}))

var $methodOnError:=Method called on error:C704

var $test : Object
For each ($test; $tests.tests)
	
	$test.status:="running"
	If ($resultFile#Null:C1517)
		Try($resultFile.setText(JSON Stringify:C1217($tests; *)))
	End if 
	
	var $start:=Milliseconds:C459
	
	ON ERR CALL:C155("_onTestErrors"; ek global:K92:2)
	_onTestErrors(True:C214)
	
	Try(Formula from string:C1601($test.name).call())
	
	$test.errors:=Last errors:C1799 || ((Storage:C1525.errors.last#Null:C1517) ? Storage:C1525.errors.last.copy() : Null:C1517)
	If ($test.errors#Null:C1517)
		// TRACE
	End if 
	$test.success:=($test.errors=Null:C1517)
	$test.duration:=Milliseconds:C459-$start
	$test.status:="done"
	
	ON ERR CALL:C155($methodOnError; ek global:K92:2)
	
End for each 

$tests.success:=Not:C34($tests.tests.some(Formula:C1597(Not:C34($1.value.success))))
$tests.status:="done"

If (Not:C34($quiet))
	ASSERT:C1129($tests.success; JSON Stringify:C1217($tests; *))
End if 

return $tests