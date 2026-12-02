@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1

call :ensure_node
if errorlevel 1 goto failed
where.exe dotnet.exe >nul 2>&1
if errorlevel 1 goto missing_dotnet

echo Installing Tailwind CSS and development tools...
call npm.cmd ci --include=dev
if not "%errorlevel%"=="0" goto failed

echo Restoring and building the Blazor app...
dotnet build
if not "%errorlevel%"=="0" goto failed

echo.
echo Setup complete. Run: npm.cmd run dev
echo In VS Code, open this folder and search @recommended in Extensions.
set "setup_exit=0"
goto finish

:missing_dotnet
echo Install the .NET 11 SDK, then open setup.cmd again.

:failed
echo.
echo Setup failed. See the message above for details.
set "setup_exit=1"

:finish
popd
if /i not "%~1"=="/nopause" pause
exit /b %setup_exit%

:ensure_node
call :find_node
if not errorlevel 1 exit /b 0

echo Downloading Node.js 24 LTS and npm from nodejs.org...
call :install_node
if errorlevel 1 exit /b 1

call :find_node
if not errorlevel 1 exit /b 0
echo Node.js or npm could not be found. Open a new terminal and run setup.cmd again.
exit /b 1

:find_node
where.exe node.exe >nul 2>&1 && where.exe npm.cmd >nul 2>&1 && exit /b 0

rem The current terminal does not inherit PATH changes from the installer.
if defined ProgramW6432 (
    call :use_node_path "%ProgramW6432%\nodejs"
    if not errorlevel 1 exit /b 0
)
call :use_node_path "%ProgramFiles%\nodejs"
exit /b %errorlevel%

:use_node_path
if exist "%~1\node.exe" if exist "%~1\npm.cmd" (
    set "PATH=%~1;%PATH%"
    exit /b 0
)
exit /b 1

:install_node
powershell.exe -NoProfile -Command ^
    "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';" ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;" ^
    "$processor = $env:PROCESSOR_ARCHITEW6432; if (!$processor) { $processor = $env:PROCESSOR_ARCHITECTURE };" ^
    "$arch = switch ($processor) { 'AMD64' { 'x64' } 'ARM64' { 'arm64' } default { throw 'Node.js 24 requires x64 or ARM64 Windows.' } };" ^
    "$dist = 'https://nodejs.org/dist';" ^
    "$checksums = (Invoke-WebRequest -UseBasicParsing -Uri ($dist + '/latest-v24.x/SHASUMS256.txt') -TimeoutSec 60).Content;" ^
    "if ($checksums -notmatch ('(?m)^([a-f0-9]{64})[ \t]+(node-(v24\.\d+\.\d+)-' + $arch + '\.msi)\r?$')) { throw 'Node.js installer was not found in the official checksums.' };" ^
    "$expectedHash = $Matches[1]; $fileName = $Matches[2]; $version = $Matches[3];" ^
    "$installer = [IO.Path]::Combine([IO.Path]::GetTempPath(), ('blazor-node-' + [guid]::NewGuid().ToString('N') + '.msi'));" ^
    "try {" ^
    "    Invoke-WebRequest -UseBasicParsing -Uri ($dist + '/' + $version + '/' + $fileName) -OutFile $installer -TimeoutSec 300;" ^
    "    $sha256 = [Security.Cryptography.SHA256]::Create(); $stream = [IO.File]::OpenRead($installer);" ^
    "    try { $actualHash = [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace('-', '') } finally { $stream.Dispose(); $sha256.Dispose() };" ^
    "    if ($actualHash -ne $expectedHash) { throw 'Node.js installer SHA-256 verification failed.' };" ^
    "    [Console]::WriteLine('Installing Node.js ' + $version + '. Accept the Windows administrator prompt if it appears.');" ^
    "    $msiexec = [IO.Path]::Combine($env:SystemRoot, 'System32\msiexec.exe'); $msiPath = '{0}{1}{0}' -f [char]34, $installer;" ^
    "    $result = Start-Process -FilePath $msiexec -ArgumentList @('/i', $msiPath, '/quiet', '/norestart') -Verb RunAs -WindowStyle Hidden -Wait -PassThru;" ^
    "    if ($result.ExitCode -eq 3010) { throw 'Restart Windows to finish the Node.js installation, then rerun setup.cmd.' };" ^
    "    if ($result.ExitCode -ne 0) { throw ('Node.js installer exit code: ' + $result.ExitCode) };" ^
    "} finally { [IO.File]::Delete($installer) };"
if not "%errorlevel%"=="0" (
    echo The Node.js installation could not be completed.
    exit /b 1
)
exit /b 0
