# Ensure the script runs as Administrator
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please run PowerShell as Administrator!"
    Pause
    Exit
}

Write-Host "1. Cleaning User and Windows Temp folders..." -ForegroundColor Cyan
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "2. Cleaning Downloads and Desktop installers..." -ForegroundColor Cyan
Remove-Item -Path "$env:USERPROFILE\Downloads\*" -Recurse -Force -ErrorAction SilentlyContinue
Get-ChildItem -Path "$env:USERPROFILE\Desktop" -Include *.exe,*.msi,*.zip,*.7z -Recurse | Remove-Item -Force -ErrorAction SilentlyContinue

Write-Host "3. Clearing Windows Update & Delivery Optimization caches..." -ForegroundColor Cyan
Stop-Service -Name wuauserv, bits, dosvc -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
Start-Service -Name wuauserv, bits, dosvc -ErrorAction SilentlyContinue

Write-Host "4. Emptying Recycle Bin..." -ForegroundColor Cyan
Clear-RecycleBin -Force -ErrorAction SilentlyContinue

Write-Host "5. Running Sysprep to exit Audit Mode into OOBE..." -ForegroundColor Green
# Choose ONE of the two lines below by removing the '#' from the one you want:

# OPTION A: Keep drivers and current hardware setup (Recommended for same PC)
Start-Process -FilePath "C:\Windows\System32\Sysprep\sysprep.exe" -ArgumentList "/oobe /reboot" -Wait

# OPTION B: Wipe Administrator profile & hardware drivers (For imaging/cloning to other PCs)
# Start-Process -FilePath "C:\Windows\System32\Sysprep\sysprep.exe" -ArgumentList "/oobe /generalize /reboot" -Wait
