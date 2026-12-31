on run
	set appPath to POSIX path of (path to me)
	set folderPath to do shell script "dirname " & quoted form of appPath
	set script_ to appPath & "Contents/Resources/convert.sh"
	try
		set res to do shell script "/bin/bash " & quoted form of script_ & " " & quoted form of folderPath
	on error errMsg
		display alert "Receipts to PDF failed" message errMsg as critical
		return
	end try
	set AppleScript's text item delimiters to "|"
	set parts to text items of res
	set okN to item 1 of parts
	set failN to item 2 of parts
	set skipN to item 3 of parts
	set msg to okN & " converted"
	if skipN is not "0" then set msg to msg & ", " & skipN & " already done"
	if failN is not "0" then set msg to msg & ", " & failN & " failed"
	do shell script "open " & quoted form of (folderPath & "/PDFs")
	if failN is not "0" then
		display alert "Receipts to PDF" message msg & ". Details are in PDFs/log.txt" as warning
	else
		display notification msg with title "Receipts to PDF"
	end if
end run
