# Builds MouseMacros.exe with the C# compiler that ships with Windows (.NET Framework 4.x). No SDK needed.
# Run make-icon.ps1 first if you change the icon.
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$src = Join-Path $PSScriptRoot "src"
$out = Join-Path $PSScriptRoot "MouseMacros.exe"
$ico = Join-Path $src "app.ico"
& $csc /nologo /target:winexe /optimize+ /out:$out `
    /win32icon:$ico "/resource:$ico,app.ico" `
    /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Web.Extensions.dll `
    (Join-Path $src "Program.cs") (Join-Path $src "UI.cs")
if ($LASTEXITCODE -eq 0) { Write-Host "Built $out" }
