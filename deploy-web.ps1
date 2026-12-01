$ErrorActionPreference = "Stop"

Set-Location "C:\smart_glyco_app\IPM-6-APP"


$firebaseExe = "C:\Users\afons\AppData\Local\Microsoft\WinGet\Links\firebase.exe"
& $firebaseExe use smartglycoai
& $firebaseExe deploy --only hosting