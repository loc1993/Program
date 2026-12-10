<#
.SYNOPSIS
    Trinh cai dat phan mem tu dong tu Google Drive (Menu phan nhom).
    Tac gia: lochk - 0932075493
    Ho tro chay truc tiep file .ps1 hoac qua lenh: irm <URL> | iex
#>

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Bat hien thi UTF-8 cho khung vien va tieng Viet trong Windows PowerShell
try {
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding           = [System.Text.Encoding]::UTF8
} catch {}

# === KIEM TRA & TU DONG XIN QUYEN ADMINISTRATOR ===
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    if ($PSCommandPath) {
        Write-Host "Đang yêu cầu quyền Administrator..." -ForegroundColor Yellow
        Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
        exit
    } else {
        Write-Error "Vui lòng mở Windows PowerShell bằng quyền Administrator (Run as Administrator) rồi chạy lại."
        return
    }
}

# === CAU HINH GIAO DIEN ===
$AuthorInfo = "lochk - 0932075493"
$BoxWidth   = 68

try { $Host.UI.RawUI.WindowTitle = "Auto Software Installer | $AuthorInfo" } catch {}

# === DANH SACH PHAN MEM THEO NHOM ===
$Groups = @(
    @{ Id = "G1"; Title = "[NHÓM 1] PHẦN MỀM CƠ BẢN" },
    @{ Id = "G2"; Title = "[NHÓM 2] PHẦN MỀM GIÁM SÁT" },
    @{ Id = "G3"; Title = "[NHÓM 3] PHẦN MỀM HỖ TRỢ" }
)

$Apps = @(
    # --- NHOM 1: PHAN MEM CO BAN ---
    @{
        Group      = "G1"
        Name       = "WinRAR (x64 7.22)"
        SizeLabel  = "~3.6 MB"
        FileId     = "1fX5jPtNxNFNK-aNQatCW6bRDHpxhJsuj"
        FileName   = "winrar-x64-722.exe"
        Type       = "Exe"
        SilentArgs = "/S"
    },
    @{
        Group      = "G1"
        Name       = "7-Zip (x64 26.02)"
        SizeLabel  = "~1.6 MB"
        FileId     = "11ccvgJ8v6p--e_Crm7OX4OfEUzgaQ9aZ"
        FileName   = "7z2602-x64.exe"
        Type       = "Exe"
        SilentArgs = "/S"
    },
    @{
        Group      = "G1"
        Name       = "CPU-Z (3.02.1)"
        SizeLabel  = "~4.6 MB"
        FileId     = "1C9QCnyO203t2aBbomAmQihj928okdmZI"
        FileName   = "cpu-z_3.02.1-en.exe"
        Type       = "Exe"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Group      = "G1"
        Name       = "UniKey (Portable + Shortcut)"
        SizeLabel  = "~2.4 MB"
        FileId     = "1jSNprWcstecj1gKOIcxUaU9DDVFIBuO8"
        FileName   = "UniKeyNT.exe"
        Type       = "Portable"
        InstallDir = "C:\Program Files\UniKey"
        Shortcut   = "UniKey"
    },

    # --- NHOM 2: PHAN MEM GIAM SAT ---
    @{
        Group      = "G2"
        Name       = "UltraViewer (6.6.133 VI)"
        SizeLabel  = "~3.5 MB"
        FileId     = "19w6LIJgjp4tsMcWJkZ3H8wXaqLF9LdES"
        FileName   = "UltraViewer_setup_6.6.133_vi.exe"
        Type       = "Exe"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Group      = "G2"
        Name       = "AnyDesk (Silent + Shortcut)"
        SizeLabel  = "~3.5 MB"
        FileId     = "1oLX5iEMquAxXDNKJ-grkOsggBtmeLls_"
        FileName   = "AnyDesk.exe"
        Type       = "Exe"
        SilentArgs = '--install "C:\Program Files (x86)\AnyDesk" --silent --start-with-win --create-shortcuts --create-desktop-icon'
    },

    # --- NHOM 3: PHAN MEM HO TRO ---
    @{
        Group      = "G3"
        Name       = "TreeSize Free"
        SizeLabel  = "~15.5 MB"
        FileId     = "1wozDxNfSe-_feWyiznbBOLxPU3jYQONs"
        FileName   = "TreeSizeFreeSetup.exe"
        Type       = "Exe"
        SilentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"
    },
    @{
        Group      = "G3"
        Name       = "Foxit PDF Reader"
        SizeLabel  = "~376.0 MB"
        FileId     = "1pIF8aXzhOuAfKM1Fto_wsdLnE_WWpDLO"
        FileName   = "FoxitPDFReader202611_L10N_Setup_Prom_x64.exe"
        Type       = "Exe"
        SilentArgs = "/SP- /VERYSILENT /SUPPRESSMSGBOXES /NORESTART"
    },
    @{
        Group      = "G3"
        Name       = "Google Chrome"
        SizeLabel  = "~11.2 MB"
        FileId     = "1uXtFBlr-UPPU939AgCHfWEvmNg8lG2z_"
        FileName   = "ChromeSetup.exe"
        Type       = "Exe"
        SilentArgs = "/silent /install"
    },
    @{
        Group      = "G3"
        Name       = "OpenVPN Connect (MSI)"
        SizeLabel  = "~110.6 MB"
        FileId     = "1S41SrqGWeyvfJBmIWp1T3SH_eAEYASw5"
        FileName   = "openvpn-connect-3.8.0.4528_signed.msi"
        Type       = "Msi"
        SilentArgs = "/qn /norestart"
    },
    @{
        Group      = "G3"
        Name       = "Zoom"
        SizeLabel  = "~173.5 MB"
        FileId     = "1tP91_yOVnKG262iU554VRNilPuwKVXIm"
        FileName   = "ZoomInstallerFull.exe"
        Type       = "Exe"
        SilentArgs = "/silent"
    }
)

# === HAM VE KHUNG GIAO DIEN ===
function Write-BoxBorder {
    param(
        [ValidateSet("Top", "DoubleMid", "SingleMid", "Bottom")]
        [string]$Style = "Top",
        [ConsoleColor]$Color = "Cyan"
    )
    $line = switch ($Style) {
        "Top"       { "╔" + ("═" * $BoxWidth) + "╗" }
        "DoubleMid" { "╠" + ("═" * $BoxWidth) + "╣" }
        "SingleMid" { "╟" + ("─" * $BoxWidth) + "╢" }
        "Bottom"    { "╚" + ("═" * $BoxWidth) + "╝" }
    }
    Write-Host $line -ForegroundColor $Color
}

function Write-BoxCenter {
    param(
        [string]$Text,
        [ConsoleColor]$TextColor = "White",
        [ConsoleColor]$BorderColor = "Cyan"
    )
    if ($Text.Length -gt $BoxWidth) { $Text = $Text.Substring(0, $BoxWidth) }
    $leftPad  = [Math]::Floor(($BoxWidth - $Text.Length) / 2)
    $rightPad = $BoxWidth - $Text.Length - $leftPad

    Write-Host "║" -NoNewline -ForegroundColor $BorderColor
    Write-Host ((" " * $leftPad) + $Text + (" " * $rightPad)) -NoNewline -ForegroundColor $TextColor
    Write-Host "║" -ForegroundColor $BorderColor
}

function Write-BoxText {
    param(
        [string]$Text,
        [ConsoleColor]$TextColor = "White",
        [ConsoleColor]$BorderColor = "Cyan"
    )
    if ($Text.Length -gt $BoxWidth) { $Text = $Text.Substring(0, $BoxWidth) }
    $padded = $Text.PadRight($BoxWidth)

    Write-Host "║" -NoNewline -ForegroundColor $BorderColor
    Write-Host $padded -NoNewline -ForegroundColor $TextColor
    Write-Host "║" -ForegroundColor $BorderColor
}

function Write-BoxAppRow {
    param(
        [int]$Number,
        [string]$Name,
        [string]$SizeLabel,
        [ConsoleColor]$BorderColor = "Cyan"
    )
    $numTag  = ("  [{0,2}] " -f $Number)
    $sizeTag = ("[ {0,9} ]  " -f $SizeLabel)
    $maxName = $BoxWidth - $numTag.Length - $sizeTag.Length
    $displayName = if ($Name.Length -gt $maxName) { $Name.Substring(0, $maxName - 3) + "..." } else { $Name.PadRight($maxName) }

    Write-Host "║" -NoNewline -ForegroundColor $BorderColor
    Write-Host $numTag -NoNewline -ForegroundColor Yellow
    Write-Host $displayName -NoNewline -ForegroundColor White
    Write-Host $sizeTag -NoNewline -ForegroundColor DarkGray
    Write-Host "║" -ForegroundColor $BorderColor
}

function Show-Menu {
    Clear-Host
    Write-BoxBorder -Style Top -Color Cyan
    Write-BoxCenter -Text "TRÌNH TẢI & CÀI ĐẶT PHẦN MỀM TỰ ĐỘNG" -TextColor Yellow
    Write-BoxCenter -Text "Tác giả: $AuthorInfo" -TextColor Green
    Write-BoxBorder -Style DoubleMid -Color Cyan

    for ($g = 0; $g -lt $Groups.Count; $g++) {
        $grp = $Groups[$g]
        if ($g -gt 0) {
            Write-BoxBorder -Style SingleMid -Color DarkCyan
        }

        Write-BoxText -Text ("  " + $grp.Title) -TextColor Cyan

        for ($i = 0; $i -lt $Apps.Count; $i++) {
            if ($Apps[$i].Group -eq $grp.Id) {
                Write-BoxAppRow -Number ($i + 1) -Name $Apps[$i].Name -SizeLabel $Apps[$i].SizeLabel
            }
        }
    }

    Write-BoxBorder -Style DoubleMid -Color Cyan
    Write-BoxText -Text "  [G1] Nhóm 1 (1-4)  │  [G2] Nhóm 2 (5-6)  │  [G3] Nhóm 3 (7-11)" -TextColor DarkYellow
    Write-BoxText -Text "  [A]  Cài TẤT CẢ    │  [0]  Thoát chương trình" -TextColor Green
    Write-BoxBorder -Style Bottom -Color Cyan
    Write-Host "  Hướng dẫn: Nhập 1 số (1), nhiều số (1,3,6), khoảng (1-4), hoặc G1/G2/G3/A" -ForegroundColor DarkGray
}

# === HAM TAI & CAI DAT ===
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
            throw "curl.exe tải file thất bại (ExitCode: $LASTEXITCODE)."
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
        throw "Không tìm thấy file sau khi tải."
    }

    # Kiem tra chu ky file (magic bytes) de tranh tai nham trang HTML bao loi Google Drive
    $ext = [System.IO.Path]::GetExtension($OutFile).ToLower()
    $bytes = New-Object byte[] 4
    $fs = [System.IO.File]::OpenRead($OutFile)
    try {
        $read = $fs.Read($bytes, 0, 4)
    } finally {
        $fs.Close()
    }

    if ($ext -eq ".msi") {
        if ($read -lt 4 -or $bytes[0] -ne 0xD0 -or $bytes[1] -ne 0xCF -or $bytes[2] -ne 0x11 -or $bytes[3] -ne 0xE0) {
            throw "File tải về không phải bộ cài .msi hợp lệ (kiểm tra quyền chia sẻ hoặc hạn mức Google Drive)."
        }
    } else {
        if ($read -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
            throw "File tải về không phải file .exe hợp lệ (kiểm tra quyền chia sẻ hoặc hạn mức Google Drive)."
        }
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

    Write-Host ""
    Write-BoxBorder -Style SingleMid -Color DarkGray
    Write-Host "  >> [$($App.Name)] Đang tải từ Google Drive..." -ForegroundColor Cyan

    try {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        Download-FromGoogleDrive -FileId $App.FileId -OutFile $filePath

        $sizeMB = [Math]::Round((Get-Item $filePath).Length / 1MB, 2)
        Write-Host "  >> [$($App.Name)] Tải xong ($sizeMB MB)." -ForegroundColor Gray

        if ($App.Type -eq "Portable") {
            Write-Host "  >> [$($App.Name)] Đang chép vào $($App.InstallDir) và tạo shortcut..." -ForegroundColor Yellow

            New-Item -ItemType Directory -Path $App.InstallDir -Force | Out-Null
            $destExe = Join-Path $App.InstallDir $App.FileName

            $procName = [System.IO.Path]::GetFileNameWithoutExtension($App.FileName)
            Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

            Copy-Item -Path $filePath -Destination $destExe -Force

            $desktopLink   = Join-Path ([Environment]::GetFolderPath('Desktop')) "$($App.Shortcut).lnk"
            $startMenuLink = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) "$($App.Shortcut).lnk"

            New-AppShortcut -ShortcutPath $desktopLink   -TargetPath $destExe -WorkingDir $App.InstallDir
            New-AppShortcut -ShortcutPath $startMenuLink -TargetPath $destExe -WorkingDir $App.InstallDir

            Write-Host "  [OK] $($App.Name) đã cài đặt xong (có shortcut Desktop & Start Menu)!" -ForegroundColor Green
            return $true
        }
        elseif ($App.Type -eq "Msi") {
            Write-Host "  >> [$($App.Name)] Đang cài đặt ngầm gói MSI..." -ForegroundColor Yellow
            $msiArgs = "/i `"$filePath`" $($App.SilentArgs)"
            $proc = Start-Process -FilePath "msiexec.exe" -ArgumentList $msiArgs -Wait -PassThru

            if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
                Write-Host "  [OK] $($App.Name) cài đặt thành công! (ExitCode: $($proc.ExitCode))" -ForegroundColor Green
                return $true
            } else {
                Write-Warning "  [!] $($App.Name) kết thúc với mã: $($proc.ExitCode)"
                return $false
            }
        }
        else {
            Write-Host "  >> [$($App.Name)] Đang cài đặt ngầm..." -ForegroundColor Yellow
            $proc = Start-Process -FilePath $filePath -ArgumentList $App.SilentArgs -Wait -PassThru

            if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
                Write-Host "  [OK] $($App.Name) cài đặt thành công! (ExitCode: $($proc.ExitCode))" -ForegroundColor Green
                return $true
            } else {
                Write-Warning "  [!] $($App.Name) kết thúc với mã: $($proc.ExitCode)"
                return $false
            }
        }
    }
    catch {
        Write-Host "  [LỖI] $($App.Name): $_" -ForegroundColor Red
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
        [array]$AppList
    )

    $maxCount = $AppList.Count
    $indices  = New-Object System.Collections.Generic.List[int]

    if ($InputText -match '^[Aa]$') {
        for ($i = 0; $i -lt $maxCount; $i++) { $indices.Add($i) }
        return $indices
    }

    $tokens = $InputText -split '[,\s]+' | Where-Object { $_ -ne '' }
    foreach ($tok in $tokens) {
        if ($tok -match '^[Gg]([1-3])$') {
            $grpId = "G" + $Matches[1]
            for ($i = 0; $i -lt $maxCount; $i++) {
                if ($AppList[$i].Group -eq $grpId -and -not $indices.Contains($i)) {
                    $indices.Add($i)
                }
            }
        }
        elseif ($tok -match '^(\d+)-(\d+)$') {
            $start = [int]$Matches[1]
            $end   = [int]$Matches[2]
            if ($start -gt $end) { $tmp = $start; $start = $end; $end = $tmp }
            for ($n = $start; $n -le $end; $n++) {
                if ($n -ge 1 -and $n -le $maxCount -and -not $indices.Contains($n - 1)) {
                    $indices.Add($n - 1)
                }
            }
        }
        elseif ($tok -match '^\d+$') {
            $n = [int]$tok
            if ($n -ge 1 -and $n -le $maxCount -and -not $indices.Contains($n - 1)) {
                $indices.Add($n - 1)
            } else {
                Write-Warning "Lựa chọn '$tok' nằm ngoài phạm vi (1-$maxCount)."
            }
        }
        else {
            Write-Warning "Bỏ qua ký tự không hợp lệ: '$tok'"
        }
    }

    return $indices
}

# === VONG LAP MENU CHINH ===
do {
    Show-Menu
    $choice = (Read-Host "`n  Nhập lựa chọn của bạn").Trim()

    if ($choice -eq "0" -or $choice -match '^[Qq]$') {
        Write-Host "`n  Đã thoát chương trình. Cảm ơn bạn đã sử dụng!" -ForegroundColor Gray
        break
    }

    if ([string]::IsNullOrWhiteSpace($choice)) { continue }

    $pickedIndices = @(Resolve-Selection -InputText $choice -AppList $Apps)

    if ($pickedIndices.Count -eq 0) {
        Write-Warning "  Không có phần mềm nào hợp lệ được chọn."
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

    Write-Host ""
    Write-BoxBorder -Style Top -Color Cyan
    Write-BoxCenter -Text "KẾT QUẢ CÀI ĐẶT" -TextColor Yellow
    Write-BoxBorder -Style SingleMid -Color Cyan
    Write-BoxText -Text ("  Thành công : {0}/{1}" -f $okList.Count, $pickedIndices.Count) -TextColor Green
    if ($failList.Count -gt 0) {
        Write-BoxText -Text ("  Thất bại   : {0}" -f $failList.Count) -TextColor Red
        foreach ($f in $failList) {
            Write-BoxText -Text ("    - $f") -TextColor Red
        }
    }
    Write-BoxBorder -Style Bottom -Color Cyan

    Read-Host "`n  Nhấn Enter để quay lại menu" | Out-Null
} while ($true)
