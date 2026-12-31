' Runs fetch_news.ps1 without showing a console window
Set s = CreateObject("WScript.Shell")
p = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\")) & "fetch_news.ps1"
WScript.Quit s.Run("powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & p & """", 0, True)
