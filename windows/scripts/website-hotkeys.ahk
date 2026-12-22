#Requires AutoHotkey v2.0
#SingleInstance Force

ChromePath := "chrome.exe"

OpenInChrome(url) {
    global ChromePath
    if ProcessExist("chrome.exe") {
        Run '"' ChromePath '" "' url '"'
        WinWait("ahk_exe chrome.exe",, 3)
        WinActivate("ahk_exe chrome.exe")
    } else {
        Run '"' ChromePath '"'
        Sleep 3000
        Run '"' ChromePath '" "' url '"'
    }
}

#1::OpenInChrome("https://www.notion.so/jchamberlin/Next-Actions-14eafe0dcf0380318975d9ef2d2a6368?pvs=32")
#2::OpenInChrome("https://calendar.notion.so/")
#3::OpenInChrome("https://www.notion.so/jchamberlin/In-Tray-148afe0dcf0380579f65fa17c5be51da")
#4::OpenInChrome("https://www.notion.so/jchamberlin/Second-Brain-3-6e70047fb94245eb87d3761cf3cd2855")
#6::OpenInChrome("https://github.com/jonathan-chamberlin?tab=repositories")
