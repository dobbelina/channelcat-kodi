#Requires AutoHotkey v2.0
#SingleInstance Force
SetWorkingDir(A_ScriptDir)

;@Ahk2Exe-SetCopyright    Dobbelina
;@Ahk2Exe-SetDescription  MPV player Parser
;@Ahk2Exe-SetFileVersion   1.0.0.0
;@Ahk2Exe-SetProductName   MPVParser.exe
;@Ahk2Exe-SetProductVersion   1.0.0.0

if (A_Args.Length < 1)
    ExitApp()

Incoming0 := A_Args[1]
Incoming  := UrlDecode(Incoming0)
ExtraArgs := (A_Args.Length >= 2) ? A_Args[2] : ""

Link    := ""
Uagent  := ""
Referer := ""

if RegExMatch(Incoming, "^[a-zA-Z]{1,5}:.*?(?=[|]|$)", &Link0)
    Link := '"' . Link0[0] . '"'

if RegExMatch(Incoming, "(?i)(?<=user-agent=)(.*?)(?=&|$)", &Uagent0)
    Uagent := '--user-agent="' . Uagent0[0] . '"'

if RegExMatch(Incoming, "(?i)(?<=Referer=)(.*?)(?=&|$)", &Referer0)
    Referer := '--referrer="' . Referer0[0] . '"'

A_Clipboard := Incoming . "`n`n" . ExtraArgs . "`n`n" . Uagent . "`n`n" . Referer . "`n`n" . Link

Run("mpv.exe " . ExtraArgs . " " . Uagent . " " . Referer . " " . Link)

ExitApp()

UrlDecode(str) {
    pos := 1
    while (pos := RegExMatch(str, "i)(?:%[\da-f]{2})+", &m, pos)) {
        bytes := StrLen(m[0]) // 3
        buf := Buffer(bytes, 0)
        Loop bytes {
            hex := SubStr(m[0], (A_Index - 1) * 3 + 2, 2)
            NumPut("UChar", Integer("0x" . hex), buf, A_Index - 1)
        }
        decoded := StrGet(buf, bytes, "UTF-8")
        str := SubStr(str, 1, pos - 1) . decoded . SubStr(str, pos + StrLen(m[0]))
        pos += StrLen(decoded)
    }
    return str
}
