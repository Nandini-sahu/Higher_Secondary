param (
    [string]$siteName,
    [string]$deployPath,
    [string]$backupPath = "C:\Backup"  # Default backup location
)

# Ensure the script runs as Administrator
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal($currentUser)
$adminRole = [Security.Principal.WindowsBuiltInRole]::Administrator

# Function to check and kill processes locking files
function Release-LockedFiles {
    param ([string]$folderPath)

    Write-Host "Checking for locked files in $folderPath..."

    # Get list of files in the deployment path
    $files = Get-ChildItem -Path $folderPath -Recurse -File
    $lockedFiles = @()

    foreach ($file in $files) {
        try {
            $fileStream = [System.IO.File]::Open($file.FullName, 'Open', 'Read', 'None')
            $fileStream.Close()
        } catch {
            $lockedFiles += $file.FullName
        }
    }

    if ($lockedFiles.Count -gt 0) {
        Write-Host "Locked files detected:"
        $lockedFiles | ForEach-Object { Write-Host $_ }

        Write-Host "Stopping IIS worker processes (w3wp.exe) to release locked files..."
        Stop-Process -Name "w3wp" -Force -ErrorAction SilentlyContinue
        Write-Host "All IIS worker processes stopped."
    } else {
        Write-Host "No locked files found."
    }
}

# Check and add application pool if it does not exist
$appPoolCheck = & $env:windir\system32\inetsrv\appcmd list apppool /name:$siteName
if ($appPoolCheck -eq $null) {
    Write-Host "Creating App Pool: $siteName"
    & $env:windir\system32\inetsrv\appcmd add apppool /name:$siteName /managedRuntimeVersion:""
}

# Check and add IIS Site if it does not exist
$siteCheck = & $env:windir\system32\inetsrv\appcmd list site /name:$siteName
if ($siteCheck -eq $null) {
    Write-Host "Creating IIS Site: $siteName"
    & $env:windir\system32\inetsrv\appcmd add site /name:$siteName /bindings:http/*:80:$siteName /physicalPath:$deployPath

        # Assign app pool to site's root application
    & $env:windir\system32\inetsrv\appcmd set app "$siteName/" /applicationPool:$siteName
    Write-Host "Assigned Application Pool '$siteName' to Site '$siteName'."

}

# Stop the App Pool if running
$appPoolStatus = & $env:windir\system32\inetsrv\appcmd list apppool $siteName /text:state
if ($appPoolStatus -eq "Started") {
    Write-Host "Stopping IIS App Pool: $siteName (Currently Running)"
    & $env:windir\system32\inetsrv\appcmd stop apppool /apppool.name:$siteName
    Write-Host "App Pool $siteName has been stopped."
} else {
    Write-Host "App Pool $siteName is already stopped."
}

# Stop IIS Site if running
$siteStatus = & $env:windir\system32\inetsrv\appcmd list site $siteName /text:state
if ($siteStatus -eq "Started") {
    Write-Host "Stopping IIS Site: $siteName"
    & $env:windir\system32\inetsrv\appcmd stop site /site.name:$siteName
    Write-Host "Site $siteName has been stopped."
} else {
    Write-Host "Site $siteName is already stopped."
}

# Release any locked files in the deployment directory
Release-LockedFiles -folderPath $deployPath

# Read excluded files/folders from Azure DevOps Variable Group
if ($env:ExcludedItems) {
    $excludedItems = $env:ExcludedItems -split ',' | ForEach-Object { $_.Trim() }
    Write-Host "Excluding items: $excludedItems"
} else {
    Write-Host "No exclusion list found in Variable Group."
    $excludedItems = @()
}

### Step 1: Backup Existing Deployment Files
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupFolder = "$backupPath\$siteName-$timestamp"

Write-Host "Creating backup at $backupFolder..."
New-Item -ItemType Directory -Path $backupFolder -Force | Out-Null

# Copy all files and folders except excluded items
Get-ChildItem -Path $deployPath -Exclude $excludedItems | Copy-Item -Destination $backupFolder -Recurse -Force

Write-Host "Backup completed successfully."

### Step 2: Cleanup Deployment Folder (Keep Excluded Items)
Write-Host "Cleaning up deployment directory while keeping: $excludedItems..."
Get-ChildItem -Path $deployPath -Exclude $excludedItems | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "PreDeployment steps completed!"
