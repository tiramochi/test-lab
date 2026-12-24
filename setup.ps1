<#
  One-time setup. Lets this repo's GitHub workflows build and delete the lab in your Azure.
  Run in Azure Cloud Shell (PowerShell), after `gh auth login`:

    irm https://raw.githubusercontent.com/tiramochi/test-lab/main/setup.ps1 | iex

  Or run it from a clone. In a clone or fork it sets up that repo, otherwise tiramochi/test-lab.
  Needs the Owner role on the subscription. Safe to run again.

    ./setup.ps1                  set up, or repair
    ./setup.ps1 -NewVmPassword   make a new VM password (delete the lab first)

  It creates one managed identity in Azure and trusts only this repo's main branch.
  No app registration and no Azure password are needed.
#>
param([switch]$NewVmPassword)
$ErrorActionPreference = 'Stop'

function Stop-IfFailed($What) { if ($LASTEXITCODE -ne 0) { throw "$What failed. See the error above." } }

# ---- 1. Which repo and which subscription ----
gh api user --jq .login | Out-Null
Stop-IfFailed 'Checking the GitHub sign-in (run gh auth login first)'
$repo = 'tiramochi/test-lab'
if (git rev-parse --show-toplevel 2>$null) {
    $repo = gh repo view --json nameWithOwner --jq .nameWithOwner
    Stop-IfFailed 'Reading the GitHub repo of this folder'
}
$info = gh api "repos/$repo" | ConvertFrom-Json
Stop-IfFailed 'Reading the GitHub repo'
$sub = az account show -o json | ConvertFrom-Json
Stop-IfFailed 'Reading the Azure subscription (run az login first)'
Write-Host "GitHub repo:   $repo"
Write-Host "Subscription:  $($sub.name) ($($sub.id))"
if ((Read-Host 'Set these up? (y/N)') -ne 'y') { return }

# ---- 2. Azure services the lab uses ----
Write-Host 'Turning on the Azure services (a few minutes the first time)...'
foreach ($provider in 'Microsoft.Compute', 'Microsoft.Network', 'Microsoft.DevTestLab', 'Microsoft.ManagedIdentity') {
    az provider register -n $provider --wait
    Stop-IfFailed "Registering $provider"
}

# ---- 3. The identity GitHub signs in with ----
$group = 'github-builder'   # permanent: the delete workflow never touches it
$name = 'github-builder'
az group create -n $group -l japaneast -o none
Stop-IfFailed 'Creating the resource group'
$identity = az identity create -g $group -n $name -l japaneast -o json | ConvertFrom-Json
Stop-IfFailed 'Creating the identity'

# GitHub names a repo by name, or with permanent IDs for newer repos. Trust both.
$owner, $short = $repo.Split('/')
$subjects = [ordered]@{
    'main'     = "repo:${repo}:ref:refs/heads/main"
    'main-ids' = "repo:${owner}@$($info.owner.id)/${short}@$($info.id):ref:refs/heads/main"
}
foreach ($key in $subjects.Keys) {
    az identity federated-credential create -g $group --identity-name $name -n $key `
        --issuer 'https://token.actions.githubusercontent.com' --subject $subjects[$key] `
        --audiences 'api://AzureADTokenExchange' -o none
    Stop-IfFailed 'Trusting the GitHub repo'
}

# A new identity can take a minute to appear, so try a few times.
$done = $false
for ($try = 1; $try -le 8 -and -not $done; $try++) {
    az role assignment create --assignee-object-id $identity.principalId --assignee-principal-type ServicePrincipal `
        --role Contributor --scope "/subscriptions/$($sub.id)" -o none
    $done = ($LASTEXITCODE -eq 0)
    if (-not $done) { Write-Host 'Not ready yet, trying again...'; Start-Sleep -Seconds 15 }
}
if (-not $done) { throw 'Could not give the identity access. You need the Owner role on the subscription.' }

# ---- 4. GitHub secrets ----
function Set-Secret($Key, $Value) {
    $Value | gh secret set $Key --repo $repo
    Stop-IfFailed "Saving the GitHub secret $Key"
}
# These three are IDs, not passwords. Azure only accepts them from this repo's main branch.
Set-Secret 'AZURE_CLIENT_ID' $identity.clientId
Set-Secret 'AZURE_TENANT_ID' $sub.tenantId
Set-Secret 'AZURE_SUBSCRIPTION_ID' $sub.id

$ip = (Read-Host 'IPv4 address of the PC you usually connect from (Enter to skip)').Trim()
if ($ip) { Set-Secret 'CLIENT_IP' $ip }

$existing = @(gh secret list --repo $repo --json name --jq '.[].name')
Stop-IfFailed 'Reading the GitHub secrets'
if ($NewVmPassword -or $existing -notcontains 'VM_PASSWORD') {
    $letters = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    $random = -join (1..20 | ForEach-Object { $letters[[Security.Cryptography.RandomNumberGenerator]::GetInt32($letters.Length)] })
    $password = "Lab-${random}7a"
    Set-Secret 'VM_PASSWORD' $password
    Write-Host "`nSave this now. GitHub never shows it again:" -ForegroundColor Yellow
    Write-Host '  User:     auser'
    Write-Host "  Password: $password"
}

Write-Host "`nDone. Go to https://github.com/$repo/actions, choose Build lab, then Run workflow." -ForegroundColor Green
