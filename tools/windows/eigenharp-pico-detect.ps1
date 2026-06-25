<#
.SYNOPSIS
Quick-and-dirty Eigenharp Pico USB recognition check for Windows 11.

.DESCRIPTION
Enumerates present Windows Plug and Play devices and looks for USB devices whose
friendly name, manufacturer, description, or hardware IDs mention Eigenharp,
Eigenlabs, or Pico. You can also pass known USB VID/PID values when you have
them from Device Manager.

.EXAMPLE
powershell -ExecutionPolicy Bypass -File .\tools\windows\eigenharp-pico-detect.ps1

.EXAMPLE
powershell -ExecutionPolicy Bypass -File .\tools\windows\eigenharp-pico-detect.ps1 -Vid 1234 -Pid abcd
#>
[CmdletBinding()]
param(
    [ValidatePattern('^[0-9a-fA-F]{4}$')]
    [string]$Vid,

    [ValidatePattern('^[0-9a-fA-F]{4}$')]
    [string]$Pid,

    [switch]$ListUsb
)

$ErrorActionPreference = 'Stop'

function Format-HardwareIds {
    param($Ids)
    if ($null -eq $Ids) { return '' }
    return ($Ids -join '; ')
}

$devices = Get-PnpDevice -PresentOnly | ForEach-Object {
    $device = $_
    $hardwareIds = @(Get-PnpDeviceProperty -InstanceId $device.InstanceId -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction SilentlyContinue).Data
    [pscustomobject]@{
        Status       = $device.Status
        Class        = $device.Class
        FriendlyName = $device.FriendlyName
        Manufacturer = $device.Manufacturer
        InstanceId   = $device.InstanceId
        HardwareIds  = $hardwareIds
    }
}

$terms = @('Eigenharp', 'Eigenlabs', 'Pico')
$matches = $devices | Where-Object {
    $haystack = @($_.FriendlyName, $_.Manufacturer, $_.InstanceId, (Format-HardwareIds $_.HardwareIds)) -join ' '
    $nameMatch = $false
    foreach ($term in $terms) {
        if ($haystack -match [regex]::Escape($term)) {
            $nameMatch = $true
            break
        }
    }

    $vidPidMatch = $false
    if ($Vid -and $Pid) {
        $vidPidPattern = ('VID_{0}&PID_{1}' -f $Vid.ToUpperInvariant(), $Pid.ToUpperInvariant())
        $vidPidMatch = $haystack.ToUpperInvariant().Contains($vidPidPattern)
    }

    $nameMatch -or $vidPidMatch
}

if ($matches) {
    Write-Host 'Eigenharp Pico candidate device(s) found:' -ForegroundColor Green
    $matches | Sort-Object Class,FriendlyName | Format-Table Status,Class,FriendlyName,Manufacturer,InstanceId -AutoSize
    Write-Host ''
    Write-Host 'Hardware IDs:' -ForegroundColor Cyan
    $matches | ForEach-Object {
        Write-Host ('- {0}' -f $_.FriendlyName)
        Write-Host ('  {0}' -f (Format-HardwareIds $_.HardwareIds))
    }
    exit 0
}

Write-Host 'No Eigenharp Pico candidate was found among present PnP devices.' -ForegroundColor Yellow
Write-Host 'Try unplugging/replugging the Pico, then run this script again.'
Write-Host 'If Device Manager shows the Pico, rerun with -Vid XXXX -Pid YYYY from its Hardware Ids tab.'

if ($ListUsb) {
    Write-Host ''
    Write-Host 'Present USB-class / USB-enumerated devices:' -ForegroundColor Cyan
    $devices |
        Where-Object { $_.Class -eq 'USB' -or $_.InstanceId -like 'USB\*' } |
        Sort-Object Class,FriendlyName |
        Format-Table Status,Class,FriendlyName,Manufacturer,InstanceId -AutoSize
}

exit 1
