param(
  [Parameter(Mandatory = $true)]
  [string]$Registry,

  [Parameter(Mandatory = $true)]
  [string]$ImageName,

  [string]$Tag = "latest",
  [string]$Context = ".",
  [string]$Dockerfile = "Dockerfile",

  [string]$CredentialPath = "$env:LOCALAPPDATA\nvs-certgen\registry.cred"
)

$ErrorActionPreference = "Stop"

$normalizedRegistry = $Registry.TrimEnd("/")
$localTag = "$ImageName`:$Tag"
$remoteTag = "$normalizedRegistry/$ImageName`:$Tag"

if (-not (Test-Path -Path $CredentialPath)) {
  Write-Host "No saved credentials found. Enter registry credentials to save."
  $cred = Get-Credential -Message "Credentials for $normalizedRegistry"
  $credDir = Split-Path -Parent $CredentialPath
  if (-not (Test-Path -Path $credDir)) {
    New-Item -ItemType Directory -Path $credDir | Out-Null
  }
  $cred | Export-Clixml -Path $CredentialPath
} else {
  $cred = Import-Clixml -Path $CredentialPath
}

if ($null -ne $cred) {
  Write-Host "Logging in to $normalizedRegistry using saved credentials..."
  $cred.GetNetworkCredential().Password |
    docker login $normalizedRegistry --username $cred.UserName --password-stdin
}

Write-Host "Building $localTag..."
docker build -f $Dockerfile -t $localTag $Context

Write-Host "Tagging $remoteTag..."
docker tag $localTag $remoteTag

Write-Host "Pushing $remoteTag..."
docker push $remoteTag

Write-Host "Done."
