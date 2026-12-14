# Builds GMFFmpeg.dll with CMake (Visual Studio 2022 generator) and puts them in the extension folder.
# Usage: ffmpeg_build.ps1 -Root <repo folder>
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
Set-Location "$Root\source\GMFFmpeg_gml\extensions\GMFFmpeg\source"
cmake --preset win-x64-release 2>&1 | Select-Object -Last 3
cmake --build --preset win-x64-release 2>&1 | Select-String -Pattern 'error|warning C|-> |Build succeeded|FAILED' | Select-Object -First 60
# the post-build copy only runs when something relinked: copy every time
$b = 'out\build\win-x64-release'
Copy-Item "$b\Release\GMFFmpeg.dll", "third_party\ffmpeg\lib\windows-x64\*.dll" .. -Force
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
