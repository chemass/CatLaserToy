# PowerShell script to build and run tests on Windows
# Usage: .\build_and_run.ps1

param(
    [switch]$Clean,
    [switch]$Coverage,
    [switch]$Profiler,
    [string]$TestSuite = "all"
)

Write-Host "Cat Laser Toy - Test Builder for Windows" -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Green

$compiler = Get-Command g++.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($compiler) {
    $CXX = $compiler.Source
}
elseif (Test-Path "C:\msys64\ucrt64\bin\g++.exe") {
    $CXX = "C:\msys64\ucrt64\bin\g++.exe"
}
else {
    Write-Host "Error: g++ not found. Install the MSYS2 UCRT64 GCC package and add its bin directory to PATH." -ForegroundColor Red
    Write-Host "In the MSYS2 UCRT64 terminal: pacman -S mingw-w64-ucrt-x86_64-gcc" -ForegroundColor Yellow
    exit 1
}
$env:PATH = "$(Split-Path $CXX -Parent);$env:PATH"
$gccVersion = & $CXX --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Could not run $CXX" -ForegroundColor Red
    exit 1
}
Write-Host "Found G++: $($gccVersion[0])" -ForegroundColor Green

# Compiler settings
$CXXFLAGS = @("-std=c++11", "-Wall", "-Wextra", "-O2", "-g", "-DNOGDI")
$INCLUDES = @("-I$PSScriptRoot", "-I$(Split-Path $PSScriptRoot -Parent)")

if ($Coverage) {
    $CXXFLAGS += "--coverage"
}

if ($Profiler) {
    $CXXFLAGS += "-pg"
}

# Clean if requested
if ($Clean) {
    Write-Host "Cleaning build artifacts..." -ForegroundColor Yellow
    Remove-Item -Path "$PSScriptRoot\*.exe" -ErrorAction SilentlyContinue
    Remove-Item -Path "$PSScriptRoot\*.o" -ErrorAction SilentlyContinue
    Remove-Item -Path "$PSScriptRoot\*.gcda" -ErrorAction SilentlyContinue
    Remove-Item -Path "$PSScriptRoot\*.gcno" -ErrorAction SilentlyContinue
    Write-Host "Clean completed." -ForegroundColor Green
    if ($TestSuite -eq "clean") { exit 0 }
}

# Build function
function Invoke-TestBuild {
    param($TestName, $Sources)
    
    Write-Host "Building $TestName..." -ForegroundColor Yellow
    $outputPath = Join-Path $PSScriptRoot "$TestName.exe"
    $sourcePaths = @($Sources | ForEach-Object { Join-Path $PSScriptRoot $_ })
    Write-Host "  Compiler: $CXX" -ForegroundColor Gray
    & $CXX @CXXFLAGS @INCLUDES -o $outputPath @sourcePaths | Out-Host
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build failed for $TestName" -ForegroundColor Red
        return $false
    }
    else {
        Write-Host "  OK Build successful" -ForegroundColor Green
        return $true
    }
}

# Run test function
function Invoke-TestRun {
    param($TestName)
    
    $testPath = Join-Path $PSScriptRoot "$TestName.exe"
    if (Test-Path $testPath) {
        Write-Host "Running $TestName..." -ForegroundColor Yellow
        & $testPath | Out-Host
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  OK Tests passed" -ForegroundColor Green
            return $true
        }
        else {
            Write-Host "  FAIL Tests failed" -ForegroundColor Red
            return $false
        }
    }
    else {
        Write-Host "  FAIL Test executable not found: $TestName.exe" -ForegroundColor Red
        return $false
    }
}

$BuildSuccess = $true
$TestSuccess = $true

# Build and run tests based on TestSuite parameter
if ($TestSuite -eq "geometry" -or $TestSuite -eq "all") {
    $result = Invoke-TestBuild "test_geometry" @("..\Geometry.cpp", "test_geometry.cpp")
    $BuildSuccess = $BuildSuccess -and $result
    if ($result) {
        $result = Invoke-TestRun "test_geometry"
        $TestSuccess = $TestSuccess -and $result
    }
}

if ($TestSuite -eq "patterns" -or $TestSuite -eq "all") {
    $result = Invoke-TestBuild "test_patterns" @("..\Geometry.cpp", "..\PatternGenerator.cpp", "test_patterns.cpp")
    $BuildSuccess = $BuildSuccess -and $result
    if ($result) {
        $result = Invoke-TestRun "test_patterns"
        $TestSuccess = $TestSuccess -and $result
    }
}

if ($TestSuite -eq "motion" -or $TestSuite -eq "all") {
    $result = Invoke-TestBuild "test_motion_system" @("..\Geometry.cpp", "..\MotionPlanner.cpp", "..\PatternGenerator.cpp", "test_motion_system.cpp")
    $BuildSuccess = $BuildSuccess -and $result
    if ($result) {
        $result = Invoke-TestRun "test_motion_system"
        $TestSuccess = $TestSuccess -and $result
    }
}

if ($TestSuite -ne "geometry" -and $TestSuite -ne "patterns" -and $TestSuite -ne "motion" -and $TestSuite -ne "all") {
    Write-Host "Unknown test suite: $TestSuite" -ForegroundColor Red
    Write-Host "Available options: all, geometry, patterns, motion" -ForegroundColor Yellow
    exit 1
}

# Coverage report
if ($Coverage -and $BuildSuccess -and $TestSuccess) {
    Write-Host "Generating coverage report..." -ForegroundColor Yellow
    Push-Location $PSScriptRoot
    try {
        # Run gcov on all source files with coverage data
        $sourceFiles = @(
            "..\Geometry.cpp",
            "..\PatternGenerator.cpp",
            "..\MotionPlanner.cpp",
            "..\MotionExecutor.cpp"
        )
        & gcov -p @sourceFiles 2>&1 | Out-Host
        # Note: gcov may return non-zero even on success if some .gcda files don't match, 
        # but it still generates .gcov files. We consider it success if any .gcov files were created.
        $gcovFiles = Get-ChildItem -Path $PSScriptRoot -Filter "*.gcov" -ErrorAction SilentlyContinue
        if ($gcovFiles.Count -gt 0) {
            Write-Host "  OK Coverage report generated ($($gcovFiles.Count) .gcov files)" -ForegroundColor Green
        }
        else {
            Write-Host "  FAIL No coverage data files generated" -ForegroundColor Red
            $TestSuccess = $false
        }
    }
    catch {
        Write-Host "  FAIL Could not run gcov: $_" -ForegroundColor Red
        $TestSuccess = $false
    }
    finally {
        Pop-Location
    }
}

# Summary
Write-Host "`n=======================================" -ForegroundColor Green
if ($BuildSuccess -and $TestSuccess) {
    Write-Host "All tests completed successfully!" -ForegroundColor Green
    exit 0
}
else {
    if (-not $BuildSuccess) {
        Write-Host "Build failed!" -ForegroundColor Red
    }
    if (-not $TestSuccess) {
        Write-Host "Tests failed!" -ForegroundColor Red
    }
    exit 1
}
