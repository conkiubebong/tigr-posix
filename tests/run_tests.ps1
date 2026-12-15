# Runs every test of tigr_posix from a clean checkout:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH] [-Distro Debian]
# 1. tests/layout_check.c   every structure offset and size the Tigr source hard-codes, against the system
#                           headers (gcc -fsyntax-only)
# 2. tests/test_posix.tg    the library against the real kernel and libc and against coreutils, built with
#                           --target=linux-x64 and run (the exit status is checked: "posix: passed=N failed=0")
# tigr_posix is Linux only: there is nothing to run on a Windows target. On Windows the steps run in WSL
# (needs the -Distro distribution); on Linux they run directly. Windows without that distribution skips with a notice.
param([string]$Daomai = $(if ($env:DAOMAI) { $env:DAOMAI } else { 'daomai' }), [string]$Distro = 'Debian')
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('tigr_posix-tests-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$fail = 0
$native = [bool]$IsLinux
function ToWsl([string]$p) { '/mnt/' + $p.Substring(0, 1).ToLower() + ($p.Substring(2) -replace '\\', '/') }
if (-not $native) {
    $distros = @((& wsl.exe -l -q 2>$null) -join '' -replace "`0", '' -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if (-not ($distros -contains $Distro)) {
        Write-Host "SKIP: WSL distribution '$Distro' is not installed here, so the Linux-only tests cannot run"
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
        exit 0
    }
}
Write-Host '== layout_check.c (gcc)'
if ($native) { & bash -c "cd '$root' && gcc -fsyntax-only -Wall tests/layout_check.c && echo layout ok" }
else { wsl -d $Distro -- bash -c "cd '$(ToWsl $root)' && gcc -fsyntax-only -Wall tests/layout_check.c && echo layout ok" }
if ($LASTEXITCODE -ne 0) { $fail++ }
Write-Host '== test_posix (linux-x64)'
& $Daomai build (Join-Path $root 'tests/test_posix.tg') --target=linux-x64 --path $root --path (Join-Path $root 'tests') -o "$tmp/test_posix"
if ($LASTEXITCODE -ne 0) { $fail++ } else {
    if ($native) { & chmod +x "$tmp/test_posix"; $out = & bash -c "cd '$root' && timeout 300 '$tmp/test_posix'; echo exit=`$?" }
    else { $out = wsl -d $Distro -- bash -c "cd '$(ToWsl $root)' && timeout 300 '$(ToWsl $tmp)/test_posix'; echo exit=`$?" }
    $out | ForEach-Object { Write-Host $_ }
    if (-not ($out -match 'posix: passed=\d+ failed=0') -or -not ($out -match '^exit=0$')) { $fail++ }
}
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if ($fail -gt 0) { Write-Host "FAILED: $fail"; exit 1 }
Write-Host 'ALL PASSED'
