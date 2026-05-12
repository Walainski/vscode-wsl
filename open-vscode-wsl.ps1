param([string]$p)

try {
    if (!$p) { throw "No path supplied." }

    $p = $p -replace '^\\\\wsl(\.localhost|\$)\\', ''
    $parts = $p -split '\\', 2

    if ($parts.Count -lt 2) {
        throw "Not a valid WSL UNC path: $p"
    }

    $distro = $parts[0]
    $linuxPath = "/" + ($parts[1] -replace '\\', '/')
    $uri = "vscode-remote://wsl+$distro$linuxPath"

    $code = Join-Path $env:LOCALAPPDATA "Programs\Microsoft VS Code\Code.exe"

    if (!(Test-Path $code)) {
        throw "Could not find VS Code: $code"
    }

    Start-Process $code -ArgumentList @("--folder-uri", $uri)
}
catch {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show($_.Exception.Message, "Open in VS Code WSL Error")
}