# Windows 11 Eigenharp Pico quick recognition test

This is a quick-and-dirty way to check whether Windows 11 can see an Eigenharp Pico over USB before trying to make the full MEC Eigenharp path work on Windows.

The current CMake build intentionally disables Eigenharp support on Windows, so this check only verifies Windows Plug and Play recognition. It does not prove that MEC can stream Eigenharp data yet.

## Run the test

From a PowerShell prompt at the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\windows\eigenharp-pico-detect.ps1
```

A successful detection exits with code `0` and prints one or more candidate devices whose name, manufacturer, instance ID, or hardware IDs mention `Eigenharp`, `Eigenlabs`, or `Pico`.

If nothing is found, list present USB devices for troubleshooting:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\windows\eigenharp-pico-detect.ps1 -ListUsb
```

If Windows Device Manager shows the Pico but the script misses it, open the device properties, copy the four-digit VID and PID from the Hardware Ids tab, and pass them explicitly:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\windows\eigenharp-pico-detect.ps1 -Vid XXXX -Pid YYYY
```

## Build note

The top-level Windows CMake path currently sets `DISABLE_EIGENHARP=1`, `DISABLE_LIBUSB=1`, and related device flags. Use this script as a recognition smoke test only; enabling full Eigenharp runtime support on Windows still requires restoring the EigenLite/libusb pieces and validating the Windows driver path.
