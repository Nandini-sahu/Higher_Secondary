param (
    [string]$solutionFile ,
    [string]$csproj_path,
   
    [string]$publishPath = "$(Build.ArtifactStagingDirectory)\publish"

)

# Ensure .NET 7.0 is installed
Write-Host "Checking .NET 8.0 installation..."
$dotnetVersion = dotnet --version
Write-Host "Installed .NET Version: $dotnetVersion"

# Restore NuGet packages
Write-Host "Restoring NuGet packages..."
dotnet restore $solutionFile

# Build the solution
Write-Host "Building the solution: $solutionFile..."
dotnet build $solutionFile --configuration Release

# Publish the main application
Write-Host "Publishing .NET Web Application..."
dotnet publish $csproj_path -c Release -o $publishPath


Write-Host "Build and Plugin Copy process completed successfully!"
