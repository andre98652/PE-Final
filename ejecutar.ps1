param([ValidateSet('chrome','android','test','web','apk')][string]$Accion='chrome', [string]$Dispositivo='')
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$flutterSdk = Join-Path $env:USERPROFILE 'develop/flutter'
$dartExe = Join-Path $flutterSdk 'bin/cache/dart-sdk/bin/dart.exe'
$flutterTool = Join-Path $flutterSdk 'bin/cache/flutter_tools.snapshot'
if (-not (Test-Path -LiteralPath $flutterTool)) { throw 'Instala Flutter y ajusta flutterSdk en ejecutar.ps1.' }
if (Test-Path 'D:/Android-SDK') { $env:ANDROID_HOME='D:/Android-SDK'; $env:ANDROID_SDK_ROOT='D:/Android-SDK' }
if (Test-Path 'D:/Android/jbr') { $env:JAVA_HOME='D:/Android/jbr' }
switch ($Accion) {
  chrome { & $dartExe $flutterTool run -d chrome --web-port 7359 }
  android { if ($Dispositivo) { & $dartExe $flutterTool run -d $Dispositivo } else { & $dartExe $flutterTool run } }
  test { & $dartExe $flutterTool test }
  web { & $dartExe $flutterTool build web --release --no-web-resources-cdn }
  apk { & $dartExe $flutterTool build apk --release }
}
exit $LASTEXITCODE

