# rename-template.ps1
# Called by add-module.bat after copying src/hello template.
# Replaces target name, source path, comment, greeting, include guard, and header include.

param(
    [Parameter(Mandatory = $true)]
    [string]$ModuleDir,

    [Parameter(Mandatory = $true)]
    [string]$ModuleName
)

# Derive include guard name: test-demo -> TEST_DEMO_H
$guardName = ($ModuleName.ToUpper() -replace '-', '_') + '_H'

# --- Replace in CMakeLists.txt ---
$cmakePath = Join-Path $ModuleDir 'CMakeLists.txt'
if (-not (Test-Path $cmakePath)) {
    Write-Error "CMakeLists.txt not found: $cmakePath"
    exit 1
}

$content = Get-Content $cmakePath -Raw -Encoding UTF8
$content = $content -replace '# hello module', "# $ModuleName module"
$content = $content -replace 'Produces: hello', "Produces: $ModuleName"
$content = $content -replace 'add_executable\(hello', "add_executable($ModuleName"
$content = $content -replace 'target_include_directories\(hello', "target_include_directories($ModuleName"
$content = $content -replace 'src/hello\.cpp', 'src/main.cpp'
$content = $content -replace 'include/hello\.h', "include/$ModuleName.h"
Set-Content -Path $cmakePath -Value $content -Encoding UTF8 -NoNewline

# --- Replace greeting and header include in main.cpp ---
$cppPath = Join-Path $ModuleDir 'src\main.cpp'
if (-not (Test-Path $cppPath)) {
    Write-Error "main.cpp not found: $cppPath"
    exit 1
}

$content = Get-Content $cppPath -Raw -Encoding UTF8
$content = $content -replace 'Hello QNX SDP 8\.0 \(C\+\+20\)', "$ModuleName`: QNX SDP 8.0 (C++20)"
$content = $content -replace '#include "hello\.h"', "#include `"$ModuleName.h`""
Set-Content -Path $cppPath -Value $content -Encoding UTF8 -NoNewline

# --- Replace include guard in header (<module-name>.h) ---
$headerPath = Join-Path $ModuleDir "include\$ModuleName.h"
if (Test-Path $headerPath) {
    $content = Get-Content $headerPath -Raw -Encoding UTF8
    $content = $content -replace 'HELLO_H', $guardName
    Set-Content -Path $headerPath -Value $content -Encoding UTF8 -NoNewline
}

Write-Host "[RENAME] Target, greeting, header, and guard updated for module: $ModuleName"
