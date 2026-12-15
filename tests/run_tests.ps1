# Runs every test of tigr_posix from a clean checkout (Windows host with WSL, or on Linux with -Native):
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH] [-Distro Debian]
# 1. tests/layout_check.c   every structure offset and size the Tigr source hard-codes, against the system
#                           headers (gcc -fsyntax-only, in WSL)
# 2. tests/test_posix.tg    the library against the real kernel and libc and against coreutils, built with
#                           --target=linux-x64 and run in WSL (the exit status is checked: "posix: passed=N failed=0")
# tigr_posix is Linux only: there is nothing to run on a Windows target.
param([string]$Daomai = $(if ($env:DAOMAI) { $env:DAOMAI } else { 'daomai' }), [string]$Distro = 'Debian')
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('tigr-posix-tests-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$fail = 0
function ToWsl([string]$p) { '/mnt/' + $p.Substring(0, 1).ToLower() + ($p.Substring(2) -replace '\\', '/') }
Write-Host '== layout_check.c (gcc in WSL)'
wsl -d $Distro -- bash -c "cd '$(ToWsl $root)' && gcc -fsyntax-only -Wall tests/layout_check.c && echo layout ok"
if ($LASTEXITCODE -ne 0) { $fail++ }
Write-Host '== test_posix (linux-x64 in WSL)'
& $Daomai build (Join-Path $root 'tests\test_posix.tg') --target=linux-x64 --path $root --path (Join-Path $root 'tests') -o "$tmp\test_posix"
if ($LASTEXITCODE -ne 0) { $fail++ } else {
    $out = wsl -d $Distro -- bash -c "cd '$(ToWsl $root)' && timeout 300 '$(ToWsl $tmp)/test_posix'; echo exit=`$?"
    $out | ForEach-Object { Write-Host $_ }
    if (-not ($out -match 'posix: passed=\d+ failed=0') -or -not ($out -match '^exit=0$')) { $fail++ }
}
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if ($fail -gt 0) { Write-Host "FAILED: $fail"; exit 1 }
Write-Host 'ALL PASSED'