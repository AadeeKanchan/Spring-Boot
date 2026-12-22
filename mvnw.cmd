@echo off
@rem Apache Maven Wrapper (only-script) launcher for Windows
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "PROPS=%SCRIPT_DIR%.mvn\wrapper\maven-wrapper.properties"

if not exist "%PROPS%" (
    echo ERROR: "%PROPS%" not found. 1>&2
    exit /b 1
)

for /f "usebackq tokens=1,* delims==" %%A in ("%PROPS%") do (
    if "%%A"=="distributionUrl" set "DIST_URL=%%B"
)

if not defined DIST_URL (
    echo ERROR: distributionUrl missing in "%PROPS%". 1>&2
    exit /b 1
)

for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$url = '%DIST_URL%';" ^
    "$sha = ([System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash([System.Text.Encoding]::UTF8.GetBytes($url))).Replace('-','').ToLower());" ^
    "$file = Split-Path -Leaf $url;" ^
    "$distName = ($file -replace '-bin\.zip$','');" ^
    "$base = Join-Path $env:USERPROFILE ('.m2\wrapper\dists\' + $distName + '\' + $sha);" ^
    "$mvn = Join-Path $base 'bin\mvn.cmd';" ^
    "if (-not (Test-Path $mvn)) {" ^
    "  [Console]::Error.WriteLine('Downloading Maven from ' + $url + '...');" ^
    "  New-Item -ItemType Directory -Force -Path $base | Out-Null;" ^
    "  $zip = Join-Path $env:TEMP ('maven-' + $sha + '.zip');" ^
    "  Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing;" ^
    "  $tmp = Join-Path $base '_tmp';" ^
    "  if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }" ^
    "  Expand-Archive -Path $zip -DestinationPath $tmp -Force;" ^
    "  $inner = Get-ChildItem -Directory $tmp | Select-Object -First 1;" ^
    "  Get-ChildItem -Force $inner.FullName | Move-Item -Destination $base -Force;" ^
    "  Remove-Item -Recurse -Force $tmp, $zip;" ^
    "}" ^
    "Write-Output $mvn"`) do set "MVN_CMD=%%P"

if not defined MVN_CMD (
    echo ERROR: Failed to resolve Maven path. 1>&2
    exit /b 1
)

if not exist "%MVN_CMD%" (
    echo ERROR: Maven executable not found at "%MVN_CMD%". 1>&2
    exit /b 1
)

call "%MVN_CMD%" %*
exit /b %ERRORLEVEL%
