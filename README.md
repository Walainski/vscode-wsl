### Explanation

VS Code’s built-in `Open with Code` Explorer integration is unreliable 
for WSL2 UNC/network paths such as `\\wsl$\Ubuntu\home\solero\wand` and 
`\\wsl.localhost\Ubuntu\home\solero\wand`. For example, manually pasting 
`\\wsl$\Ubuntu\home\solero\wand` into the Windows Explorer address bar and 
then right-clicking a folder may correctly open VS Code in `WSL: Ubuntu` mode, 
while accessing the exact same directory through a Quick Access shortcut, 
pinned folder, `.lnk` shortcut, or Explorer sidebar item may silently do nothing 
when `Open with Code` is clicked. Although the displayed path appears identical, 
Explorer often internally converts these locations into shell namespace objects 
instead of passing a real UNC filesystem path to the VS Code shell extension, 
causing the WSL detection logic to fail.

Another major problem is that the standard VS Code launcher chain eventually 
invokes `code.cmd`, which internally uses `cmd.exe`. CMD cannot start in UNC 
working directories. For example, opening a context menu inside 
`\\wsl.localhost\Ubuntu\home\solero\wand` may produce errors such as 
`CMD.EXE was started with the above path as the current directory. 
UNC paths are not supported. Defaulting to Windows directory.` 
This can cause VS Code to silently fail, open in normal Windows 
filesystem mode instead of WSL remote mode, or open the wrong working 
directory entirely. Mapped drives such as `Z:\wand` are also problematic 
because VS Code sees them only as ordinary Windows network shares rather 
than Linux-backed WSL filesystems, so they lose automatic WSL remote detection 
and open in normal Windows mode.

This project bypasses the stock Explorer integration completely by registering a 
custom Explorer context menu entry which receives the raw WSL UNC path directly, 
dynamically extracts the distro name (for example `Ubuntu` or `Ubuntu-24.04`), 
converts the UNC path into a Linux path such as `/home/solero/wand`, constructs 
a VS Code Remote URI like `vscode-remote://wsl+Ubuntu/home/solero/wand`, and 
launches `Code.exe` directly instead of `code.cmd`. In practice this means 
right-clicking a folder like `\\wsl$\Ubuntu\home\solero\wand\houdini-frontend` 
and selecting `Open in VS Code (WSL)` will reliably open VS Code directly into 
the correct `WSL: Ubuntu` remote environment even when the directory was accessed 
via Quick Access, shortcuts, or other Explorer navigation methods that normally 
break the built-in VS Code integration.

### Usage

Save `open-vscode-wsl.ps1` in `C:\tools\vscode-wsl\`. Then double click the .reg file and accept the Windows registry prompts to install the custom Explorer context menu entry. Restart Windows Explorer so the new context menu entry is loaded:

```PowerShell
taskkill /f /im explorer.exe
start explorer.exe
```

In Windows File Explorer, navigate to a WSL2 directory using a UNC path such as `\\wsl$\Ubuntu\home\solero\wand` and choose `Open in VS Code (WSL)`. This implementation assumes `Ubuntu` is the distro.

### Removal

```PowerShell
reg delete "HKEY_CLASSES_ROOT\Directory\shell\VSCodeWSL" /f
reg delete "HKEY_CLASSES_ROOT\Directory\Background\shell\VSCodeWSL" /f
```

```PowerShell
taskkill /f /im explorer.exe
start explorer.exe
```