param(
    [string]$Repo = "7otx/7oX",
    [switch]$NoLaunch
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if ($Repo -like "OWNER/*") {
    throw "请先把 install.ps1 里的 OWNER 改成你的 GitHub 用户名。"
}

$headers = @{ "User-Agent" = "7oX-Installer" }
$api = "https://api.github.com/repos/$Repo/releases/latest"
Write-Host "正在读取最新 Release：$api"
$release = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 30
$asset = $release.assets | Where-Object { $_.name -like "7oX_v*.exe" } | Select-Object -First 1
if (-not $asset) {
    $asset = $release.assets | Where-Object { $_.name -like "7oX_*.exe" } | Select-Object -First 1
}
if (-not $asset) {
    throw "最新 Release 中没有找到 7oX 安装包。"
}

$tmp = Join-Path $env:TEMP ("7oX-" + [guid]::NewGuid().ToString("N") + ".exe")
try {
    Write-Host "正在下载：$($asset.name)"
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $tmp -UseBasicParsing -TimeoutSec 600

    $expected = ""
    $checksumAsset = $release.assets | Where-Object { $_.name -eq "checksums.txt" } | Select-Object -First 1
    if ($checksumAsset) {
        $checksumText = (Invoke-WebRequest -Uri $checksumAsset.browser_download_url -UseBasicParsing -TimeoutSec 30).Content
        $allHashes = @()
        foreach ($line in ($checksumText -split "`r?`n")) {
            if ($line -match '^([0-9A-Fa-f]{64})\s+\*?(.+)$') {
                $name = $Matches[2].Trim()
                $hash = $Matches[1].ToUpperInvariant()
                $allHashes += $hash
                if ($name -eq $asset.name) { $expected = $hash; break }
            }
        }
        if (-not $expected -and $allHashes.Count -eq 1) { $expected = $allHashes[0] }
    }

    if ($expected) {
        $actual = (Get-FileHash -Path $tmp -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($actual -ne $expected) {
            throw "SHA-256 校验失败：期望 $expected，实际 $actual"
        }
        Write-Host "SHA-256 校验通过"
    } else {
        Write-Warning "Release 中没有 checksums.txt 或没有找到对应校验值，跳过哈希校验。"
    }

    Write-Host "正在安装 7oX..."
    $args = @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-")
    $proc = Start-Process -FilePath $tmp -ArgumentList $args -Wait -PassThru
    if ($proc.ExitCode -ne 0 -and $proc.ExitCode -ne 3010) {
        throw "安装程序退出码：$($proc.ExitCode)"
    }

    if (-not $NoLaunch) {
        $launch = Join-Path $env:LOCALAPPDATA "Programs\7oXTest\launch.vbs"
        if (Test-Path -LiteralPath $launch) {
            Write-Host "正在启动 7oX..."
            Start-Process -FilePath "wscript.exe" -ArgumentList @("`"$launch`"")
        } else {
            Write-Warning "安装完成，但未找到 $launch，请手动启动 7oX。"
        }
    }
    Write-Host "完成。"
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
}
