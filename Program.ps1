<#
.SYNOPSIS
    Menu tu dong tai va cai dat phan mem tu Google Drive.
    Ho tro chay truc tiep file .ps1 hoac qua lenh: irm <URL> | iex
#>

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# === KIEM TRA & TU DONG XIN QUYEN ADMINISTRATOR ===
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    if ($PSCommandPath) {
        Write-Host "Dang yeu cau quyen Administrator..." -ForegroundColor Yellow
        Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
        exit
    } else {
        Write-Error "Vui long mo Windows PowerShell bang quyen Administrator (Run as Administrator) roi chay lai."
        return
    }
}

# === DANH SACH PHAN MEM ===
$Apps = @(
    @{
        Name       = "WinRAR (x64 7.22)"
        FileId     = "1fX5jPtNxNFNK-aNQatCW6bRDHpxhJsuj"
        FileName   = "winrar-x64-722.exe"
        Type       = "Installer"
        SilentArgs = "/S"
    },
    @{
        Name       = "UniKey (Portable + Tao Shortcut)"
        FileId     = "1jSNprWcstecj1gKOIcxUaU9DDVFIBuO8"
        FileName   = "UniKeyNT.exe"
        Type       = "Portable"
        InstallDir = "C:\Program Files\UniKey"
        Shortcut   = "UniKey"
    },
    @{
        Name       = "UltraViewer (6.6.133 VI)"
        FileId     = "19w6LIJgjp4tsMcWJkZ3H8wXaqLF9LdES"
        FileName   = "UltraViewer_setup_6.6.133_vi.exe"
        Type       = "Installer"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Name       = "TreeSize Free"
        FileId     = "1wozDxNfSe-_feWyiznbBOLxPU3jYQONs"
        FileName   = "TreeSizeFreeSetup.exe"
        Type       = "Installer"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Name       = "Foxit PDF Reader (~376 MB)"
        FileId     = "1pIF8aXzhOuAfKM1Fto_wsdLnE_WWpDLO"
        FileName   = "FoxitPDFReader202611_L10N_Setup_Prom_x64.exe"
        Type       = "Installer"
        SilentArgs = "/SP- /VERYSILENT /SUPPRESSMSGBOXES /NORESTART"
    },
    @{
        Name       = "CPU-Z (3.02.1)"
        FileId     = "1C9QCnyO203t2aBbomAmQihj928okdmZI"
        FileName   = "cpu-z_3.02.1-en.exe"
        Type       = "Installer"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Name       = "Google Chrome"
        FileId     = "1uXtFBlr-UPPU939AgCHfWEvmNg8lG2z_"
        FileName   = "ChromeSetup.exe"
        Type       = "Installer"
        SilentArgs = "/silent /install"
    },
    @{
        Name       = "7-Zip (x64 26.02)"
        FileId     = "11ccvgJ8v6p--e_Crm7OX4OfEUzgaQ9aZ"
        FileName   = "7z2602-x64.exe"
        Type       = "Installer"
        SilentArgs = "/S"
    }
)

# === HAM HO TRO ===
function Download-FromGoogleDrive {
    param(
        [Parameter(Mandatory)] [string]$FileId,
        [Parameter(Mandatory)] [string]$OutFile
    )

    $url = "https://drive.usercontent.google.com/download?id=$FileId&export=download&confirm=t"
    $curlCmd = Get-Command "curl.exe" -ErrorAction SilentlyContinue

    if ($curlCmd) {
        & $curlCmd.Source -L --fail --progress-bar -o $OutFile $url
        if ($LASTEXITCODE -ne 0) {
            throw "curl.exe tai file that bai (ExitCode: $LASTEXITCODE)."
        }
    } else {
        $oldProgress = $ProgressPreference
        $ProgressPreference = 'SilentlyContinue'
        try {
            Invoke-WebRequest -Uri $url -OutFile $OutFile -UseBasicParsing
        } finally {
            $ProgressPreference = $oldProgress
        }
    }

    if (-not (Test-Path $OutFile)) {
        throw "Khong tim thay file sau khi tai."
    }

    # Kiem tra header 'MZ' de dam bao file la .exe hop le (khong phai trang HTML bao loi)
    $fs = [System.IO.File]::OpenRead($OutFile)
    try {
        $b1 = $fs.ReadByte()
        $b2 = $fs.ReadByte()
    } finally {
        $fs.Close()
    }

    if ($b1 -ne 0x4D -or $b2 -ne 0x5A) {
        throw "File tai ve khong phai file .exe hop le (kiem tra lai quyen chia se hoac han muc Google Drive)."
    }
}

function New-AppShortcut {
    param(
        [Parameter(Mandatory)] [string]$ShortcutPath,
        [Parameter(Mandatory)] [string]$TargetPath,
        [Parameter(Mandatory)] [string]$WorkingDir
    )

    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($ShortcutPath)
    $sc.TargetPath = $TargetPath
    $sc.WorkingDirectory = $WorkingDir
    $sc.IconLocation = "$TargetPath,0"
    $sc.Save()
}

function Install-AppItem {
    param([hashtable]$App)

    $tempDir  = Join-Path $env:TEMP ("ProgramInstaller_" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
    $filePath = Join-Path $tempDir $App.FileName

    Write-Host "`n----------------------------------------" -ForegroundColor DarkGray
    Write-Host "[$($App.Name)] Dang tai tu Google Drive..." -ForegroundColor Cyan

    try {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        Download-FromGoogleDrive -FileId $App.FileId -OutFile $filePath

        $sizeMB = [Math]::Round((Get-Item $filePath).Length / 1MB, 2)
        Write-Host "[$($App.Name)] Da tai xong ($sizeMB MB)." -ForegroundColor Gray

        if ($App.Type -eq "Portable") {
            Write-Host "[$($App.Name)] Dang sao chep vao $($App.InstallDir) va tao shortcut..." -ForegroundColor Yellow

            New-Item -ItemType Directory -Path $App.InstallDir -Force | Out-Null
            $destExe = Join-Path $App.InstallDir $App.FileName

            # Dong tien trinh dang chay neu co de tranh loi ghi de file
            $procName = [System.IO.Path]::GetFileNameWithoutExtension($App.FileName)
            Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

            Copy-Item -Path $filePath -Destination $destExe -Force

            $desktopLink   = Join-Path ([Environment]::GetFolderPath('Desktop')) "$($App.Shortcut).lnk"
            $startMenuLink = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) "$($App.Shortcut).lnk"

            New-AppShortcut -ShortcutPath $desktopLink   -TargetPath $destExe -WorkingDir $App.InstallDir
            New-AppShortcut -ShortcutPath $startMenuLink -TargetPath $destExe -WorkingDir $App.InstallDir

            Write-Host "[$($App.Name)] Cai dat thanh cong! (Da tao shortcut Desktop & Start Menu)" -ForegroundColor Green
            return $true
        }
        else {
            Write-Host "[$($App.Name)] Dang cai dat ngam..." -ForegroundColor Yellow
            $proc = Start-Process -FilePath $filePath -ArgumentList $App.SilentArgs -Wait -PassThru

            if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
                Write-Host "[$($App.Name)] Cai dat thanh cong! (ExitCode: $($proc.ExitCode))" -ForegroundColor Green
                return $true
            } else {
                Write-Warning "[$($App.Name)] Trinh cai dat ket thuc voi ma: $($proc.ExitCode)"
                return $false
            }
        }
    }
    catch {
        Write-Host "[$($App.Name)] LOI: $_" -ForegroundColor Red
        return $false
    }
    finally {
        if (Test-Path $tempDir) {
            Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Resolve-Selection {
    param(
        [string]$InputText,
        [int]$MaxCount
    )

    $indices = New-Object System.Collections.Generic.List[int]

    if ($InputText -match '^[Aa]$') {
        for ($i = 0; $i -lt $MaxCount; $i++) { $indices.Add($i) }
        return $indices
    }

    $tokens = $InputText -split '[,\s]+' | Where-Object { $_ -ne '' }
    foreach ($tok in $tokens) {
        if ($tok -match '^(\d+)-(\d+)$') {
            $start = [int]$Matches[1]
            $end   = [int]$Matches[2]
            if ($start -gt $end) { $tmp = $start; $start = $end; $end = $tmp }
            for ($n = $start; $n -le $end; $n++) {
                if ($n -ge 1 -and $n -le $MaxCount -and -not $indices.Contains($n - 1)) {
                    $indices.Add($n - 1)
                }
            }
        }
        elseif ($tok -match '^\d+$') {
            $n = [int]$tok
            if ($n -ge 1 -and $n -le $MaxCount -and -not $indices.Contains($n - 1)) {
                $indices.Add($n - 1)
            } else {
                Write-Warning "Lua chon '$tok' nam ngoai pham vi (1-$MaxCount)."
            }
        }
        else {
            Write-Warning "Bo qua ky tu khong hop le: '$tok'"
        }
    }

    return $indices
}

# === VONG LAP MENU CHINH ===
do {
    Clear-Host
    Write-Host "==============================================" -ForegroundColor Cyan
    Write-Host "        MENU CAI DAT PHAN MEM TU DONG         " -ForegroundColor Yellow
    Write-Host "==============================================" -ForegroundColor Cyan

    for ($i = 0; $i -lt $Apps.Count; $i++) {
        Write-Host ("  [{0}] {1}" -f ($i + 1), $Apps[$i].Name)
    }

    Write-Host "----------------------------------------------" -ForegroundColor DarkGray
    Write-Host "  [A] Cai dat TAT CA" -ForegroundColor Green
    Write-Host "  [0] Thoat" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Cyan
    Write-Host "Meo: Co the chon nhieu muc, VD: 1,3,6 hoac 1-4" -ForegroundColor DarkGray

    $choice = (Read-Host "`nNhap lua chon cua ban").Trim()

    if ($choice -eq "0" -or $choice -match '^[Qq]$') {
        Write-Host "Da thoat chuong trinh." -ForegroundColor Gray
        break
    }

    if ([string]::IsNullOrWhiteSpace($choice)) { continue }

    $pickedIndices = @(Resolve-Selection -InputText $choice -MaxCount $Apps.Count)

    if ($pickedIndices.Count -eq 0) {
        Write-Warning "Khong co phan mem nao hop le duoc chon."
        Start-Sleep -Seconds 2
        continue
    }

    $okList   = @()
    $failList = @()

    foreach ($idx in $pickedIndices) {
        $app = $Apps[$idx]
        $ok = Install-AppItem -App $app
        if ($ok) { $okList += $app.Name } else { $failList += $app.Name }
    }

    Write-Host "`n================= KET QUA ====================" -ForegroundColor Cyan
    Write-Host ("Thanh cong ({0}): {1}" -f $okList.Count, ($(if ($okList.Count) { $okList -join ", " } else { "Khong co" }))) -ForegroundColor Green
    if ($failList.Count -gt 0) {
        Write-Host ("That bai   ({0}): {1}" -f $failList.Count, ($failList -join ", ")) -ForegroundColor Red
    }
    Write-Host "==============================================" -ForegroundColor Cyan

    Read-Host "`nNhan Enter de quay lai menu" | Out-Null
} while ($true)
