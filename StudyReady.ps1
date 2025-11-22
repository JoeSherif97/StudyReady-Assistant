# =========================================================
# StudyReady.ps1  (Subfolder-aware, relative paths)
# Finds folders/files for a subject, user chooses what to open.
# =========================================================

# ---------- CONFIG ----------
$StudyPath = "C:\Users\marve\Desktop\University"
$allowedExtensions = @(".pdf", ".pptx", ".docx")

# ---------- INPUT ----------
$subject = Read-Host "What subject will you study today?"
if (-not $subject) { Write-Host "No subject entered. Exiting..."; exit }

Write-Host "`nSelected Subject: '$subject'`n"

# ---------- Regex ----------
$subjectPattern = [regex]::new([regex]::Escape($subject), "IgnoreCase")
function FileMatches([string]$fileName) { return $subjectPattern.IsMatch($fileName) }
function PathMatches([string]$pathOrName) { return $subjectPattern.IsMatch($pathOrName) }

# ---------- Relative path function ----------
function Get-RelativePath($fullPath, $subjectFolderPath) {
    $full = [IO.Path]::GetFullPath($fullPath)
    $base = [IO.Path]::GetFullPath($subjectFolderPath)
    if ($full.StartsWith($base)) { return $full.Substring($base.Length).TrimStart("\","/") }
    else { return $fullPath }
}

# ---------- Gather candidate folders ----------
Write-Host "Scanning folders (this may take a while)..."
$allDirs = Get-ChildItem -Path $StudyPath -Directory -Recurse -ErrorAction SilentlyContinue
$candidateDirs = @()

foreach ($dir in $allDirs) {
    if (PathMatches($dir.Name) -or PathMatches($dir.FullName)) {
        $candidateDirs += $dir
        continue
    }
    try {
        $files = Get-ChildItem -Path $dir.FullName -File -ErrorAction SilentlyContinue
        foreach ($f in $files) {
            if (($allowedExtensions -contains $f.Extension.ToLower()) -and (FileMatches($f.Name))) {
                $candidateDirs += $dir
                break
            }
        }
    } catch {}
}

$candidateDirs = $candidateDirs | Sort-Object -Unique -Property FullName

# ---------- Determine subject root folder ----------
$subjectRoot = $candidateDirs | Where-Object { PathMatches($_.Name) } | Select-Object -First 1
if ($subjectRoot) { $subjectFolderPath = $subjectRoot.FullName } else { $subjectFolderPath = $StudyPath }

# ---------- Flatten subject folder into subfolder entries ----------
$foldersList = @()
$indexCounter = 1

# Include subject root folder
$subjectRootDirs = Get-ChildItem -Path $subjectFolderPath -Directory -Recurse -ErrorAction SilentlyContinue
$allFoldersForDisplay = @($subjectFolderPath) + ($subjectRootDirs | ForEach-Object { $_.FullName })

foreach ($f in $allFoldersForDisplay) {
    try {
        $matchingFiles = Get-ChildItem -Path $f -Recurse -File -ErrorAction SilentlyContinue |
                         Where-Object { $allowedExtensions -contains $_.Extension.ToLower() }

        if ($matchingFiles.Count -gt 0) {
            $foldersList += [PSCustomObject]@{
                Index = $indexCounter
                FullName = $f
                Name = Get-RelativePath $f $subjectFolderPath
                FileCount = $matchingFiles.Count
                Files = $matchingFiles
            }
            $indexCounter++
        }
    } catch {}
}

# ---------- Orphan files ----------
Write-Host "Searching for orphan files..."
$allMatchingFiles = Get-ChildItem -Path $StudyPath -Recurse -File -ErrorAction SilentlyContinue |
                    Where-Object { ($allowedExtensions -contains $_.Extension.ToLower()) -and (FileMatches($_.Name)) }

$includedPaths = $foldersList.FullName
$orphanFiles = @()
foreach ($f in $allMatchingFiles) {
    $parent = $f.DirectoryName
    $inside = $false
    foreach ($p in $includedPaths) {
        if ($parent -and $parent.StartsWith($p, "InvariantCultureIgnoreCase")) { $inside = $true; break }
    }
    if (-not $inside) { $orphanFiles += $f }
}

# ---------- Display results ----------
Write-Host "`nFound matching folders:`n"
if ($foldersList.Count -eq 0) { Write-Host "  (No folders found)" } 
else {
    foreach ($entry in $foldersList) {
        Write-Host ("[{0}] {1}  — {2} file(s)" -f $entry.Index, $entry.Name, $entry.FileCount)
    }
}
Write-Host "`nOrphan matching files: $($orphanFiles.Count)`n"

# ---------- Folder selection ----------
$chosenFolders = @()
if ($foldersList.Count -gt 0) {
    Write-Host "Select folders (e.g., 1,3 or all or none):"
    $sel = Read-Host "Your choice"
    if ($sel -eq "all") { $chosenFolders = $foldersList }
    elseif ($sel -ne "none" -and $sel) {
        $indexes = @()
        foreach ($p in $sel -split ",") {
            $p = $p.Trim()
            if ($p -match "^\d+$") { $indexes += [int]$p }
            elseif ($p -match "^\d+-\d+$") {
                $b = $p -split "-"
                for ($i=[int]$b[0]; $i -le [int]$b[1]; $i++) { $indexes += $i }
            }
        }
        foreach ($i in $indexes | Sort-Object -Unique) {
            $item = $foldersList | Where-Object { $_.Index -eq $i }
            if ($item) { $chosenFolders += $item }
        }
    }
}

# ---------- Choose files inside chosen folders ----------
$openedSet = New-Object System.Collections.Generic.HashSet[string]
foreach ($folder in $chosenFolders) {
    Write-Host "`n---- Folder: $($folder.Name) ----"
    $files = $folder.Files | Sort-Object FullName
    for ($i=0; $i -lt $files.Count; $i++) {
        $relative = Get-RelativePath $files[$i].FullName $subjectFolderPath
        Write-Host ("  ({0}) {1}" -f ($i+1), $relative)
    }

    Write-Host "Enter file numbers, range (1-3), all, or none:"
    $selFiles = Read-Host "Your choice"

    if ($selFiles -eq "all") {
        foreach ($f in $files) { if ($openedSet.Add($f.FullName)) { Start-Process $f.FullName } }
    } elseif ($selFiles -ne "none" -and $selFiles) {
        $idxs = @()
        foreach ($p in $selFiles -split ",") {
            $p = $p.Trim()
            if ($p -match "^\d+$") { $idxs += [int]$p }
            elseif ($p -match "^\d+-\d+$") {
                $b = $p -split "-"
                for ($n=[int]$b[0]; $n -le [int]$b[1]; $n++) { $idxs += $n }
            }
        }
        
        foreach ($i in ($idxs | Sort-Object -Unique)) {
            if ($i -ge 1 -and $i -le $files.Count) {
                $f = $files[$i-1]
                if ($openedSet.Add($f.FullName)) { Start-Process $f.FullName }
            }
        }
    }
}

# ---------- Orphan files ----------
if ($orphanFiles.Count -gt 0) {
    Write-Host "`n---- Orphan files ----"
    $sortedOrphan = $orphanFiles | Sort-Object FullName
    for ($i=0; $i -lt $sortedOrphan.Count; $i++) {
        $relative = Get-RelativePath $sortedOrphan[$i].FullName $subjectFolderPath
        Write-Host ("  ({0}) {1}" -f ($i+1), $relative)
    }

    Write-Host "Open orphan files? (all/none or numbers):"
    $osel = Read-Host
    if ($osel -eq "all") {
        foreach ($f in $sortedOrphan) { if ($openedSet.Add($f.FullName)) { Start-Process $f.FullName } }
    } elseif ($osel -ne "none" -and $osel) {
        $idxs = @()
        foreach ($p in $osel -split ",") { if ($p -match "^\d+$") { $idxs += [int]$p } }
        foreach ($i in $idxs) {
            if ($i -ge 1 -and $i -le $sortedOrphan.Count) {
                $f = $sortedOrphan[$i-1]
                if ($openedSet.Add($f.FullName)) { Start-Process $f.FullName }
            }
        }
    }
}

# ------------------------------
# Study Modes (programmer, vibe)
# ------------------------------
function Open-VSCode {
    try {
        # Try running directly
        Start-Process "code"
    }
    catch {
        Write-Host "VS Code not found in PATH. Trying fallback..." -ForegroundColor Yellow

        # Common installation paths
        $possiblePaths = @(
            "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe",
            "$env:ProgramFiles\Microsoft VS Code\Code.exe",
            "$env:ProgramFiles(x86)\Microsoft VS Code\Code.exe"
        )

        foreach ($path in $possiblePaths) {
            if (Test-Path $path) {
                Write-Host "VS Code found at $path" -ForegroundColor Green
                Start-Process $path
                return
            }
        }

        Write-Host "❌ Could not find VS Code. Make sure it is installed." -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "=== Optional Study Modes ===" -ForegroundColor Cyan
Write-Host "1. Programmer Mode (Opens VS Code)"
Write-Host "2. Vibe Mode (Opens Spotify Web)"
Write-Host "3. Both"
Write-Host "4. None"
$modeChoice = Read-Host "Select your mode"

switch ($modeChoice) {
    "2" {
        Write-Host "Vibe Mode Enabled..." -ForegroundColor Green
        Start-Process "https://open.spotify.com/"
    }
    "1" {
    Write-Host "Programmer Mode Enabled..." -ForegroundColor Green
    Open-VSCode
}
"3" {
    Write-Host "Programmer + Vibe Mode Enabled..." -ForegroundColor Green
    Open-VSCode
    Start-Process "https://open.spotify.com/"
}

    default {
        Write-Host "No mode selected." -ForegroundColor Yellow
    }
}

# ---------- Websites ----------
Write-Host "`nOpen ChatGPT & NotebookLM & Pomofocus? (y/n)"
$openWeb = Read-Host
if ($openWeb -match "^[yY]") {
    Start-Process "https://chat.openai.com/"
    Start-Process "https://notebooklm.google.com/"
    Start-Process "https://pomofocus.io/"
}


Write-Host "`nAll done. Good luck, champ! 🚀"

