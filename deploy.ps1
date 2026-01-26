param ( 
    [string]$siteName,
    [string]$deployPath,
    [string]$artifactPath
)

# Ensure artifact path is valid
if (!(Test-Path $artifactPath)) {
    Write-Host "ERROR: Artifact path does not exist! $artifactPath"
    exit 1
}

Write-Host "Deploying application from $artifactPath\drop to $deployPath"

# If deploy path exists, clear it
if (Test-Path $deployPath) {
    Write-Host "Removing existing deployment folder: $deployPath"
    Remove-Item $deployPath -Recurse -Force
}

# Recreate deploy directory
New-Item -ItemType Directory -Path $deployPath | Out-Null

# Copy new files
Copy-Item -Path "$artifactPath\drop\*" -Destination $deployPath -Recurse -Force

# Restart IIS App Pool
Write-Host "Restarting IIS App Pool: $siteName"
& $env:windir\system32\inetsrv\appcmd stop apppool /apppool.name:$siteName
& $env:windir\system32\inetsrv\appcmd start apppool /apppool.name:$siteName

# Restart IIS Site
Write-Host "Restarting IIS Site: $siteName"
& $env:windir\system32\inetsrv\appcmd stop site /site.name:$siteName
& $env:windir\system32\inetsrv\appcmd start site /site.name:$siteName

Write-Host "Deployment completed successfully!"
