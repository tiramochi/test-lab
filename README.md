# Test Lab

A Windows 11 test VM on Azure, built and deleted with two GitHub buttons. No web page, no app sign-in and no access tokens to create or renew.

**Status:** Draft. The buttons version was checked with stand-ins for Azure and GitHub, not yet run on a real subscription.

| I want to | Do |
|---|---|
| Build the lab | **Actions > Build lab > Run workflow**. Type your PC's IPv4 address, or leave it empty for the saved one |
| Find the VM's address | Azure portal > **Virtual machines** > the `labvm` VM > **Public IP address**. If this repo is private, the finished run shows it too |
| Allow a new IP address | Run **Build lab** again with the new one |
| Start or stop the VM | Azure portal, on the VM's page |
| Delete the lab | **Actions > Delete lab > Run workflow** |

**Every day:** the VM shuts down at 18:30 and is deleted after 19:00 Japan time. GitHub can start the delete late. Save your files somewhere else first.

## Set up a subscription (once)

You need the **Owner** role on the subscription and admin rights on this repo.

1. In the Azure portal, open **Cloud Shell** and choose **PowerShell**. Check that it's the right subscription.
2. Sign in to GitHub. Choose GitHub.com, HTTPS, then the web browser:

   ```powershell
   gh auth login
   ```

3. Run the setup. Check that it names the right repo and subscription before you type `y`:

   ```powershell
   irm https://raw.githubusercontent.com/tiramochi/test-lab/main/setup.ps1 | iex
   ```

   **Expected:** `Done.` and a VM password. Save it, because it isn't shown again.

4. Run **Build lab**.

**Moving to another tenant or subscription:** run the same command there. It replaces the old values in GitHub.

**Lost the VM password?** Run **Delete lab**, then make a new one:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/tiramochi/test-lab/main/setup.ps1))) -NewVmPassword
```

## How it signs in without a token

GitHub proves to Azure which repo and branch is running, and Azure answers with a sign-in that lasts only for that run. Nothing expires that you have to renew.

| Saved in GitHub | Secret? |
|---|---|
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | IDs only. Useless without this repo's `main` branch |
| `CLIENT_IP` | Your usual address, optional |
| `VM_PASSWORD` | **Yes.** The Windows password of the VM |

**Warning:** the sign-in has Contributor on the whole subscription, so anyone who can push to `main` can change things in it. Give nobody else write access.

## Troubleshooting

| Problem | Fix |
|---|---|
| Remote Desktop doesn't connect | Your IP address changed. Run **Build lab** with the new one. Look it up on the PC itself: Cloud Shell and Codespaces show their own address |
| `Ensure 'client-id' and 'tenant-id' are supplied` | The secrets are missing. Run `setup.ps1` |
| `AADSTS70021` or `AADSTS700213`, no matching federated identity | The repo was renamed, or the run wasn't on `main`. Run `setup.ps1` again |
| Azure login fails right after setup | Wait a few minutes and run it again |
| `QuotaExceeded` or size not available | The subscription doesn't allow 4 CPUs of `Standard_B4ps_v2` in Japan East. Change `vmSize` in `bicep/testlab.bicep`. The image is ARM64, so pick a size with a `p`, such as `Standard_B2ps_v2` |
| Changing `adminPassword` isn't allowed | The password changed while a lab existed. Run **Delete lab**, then **Build lab** |
| The lab wasn't deleted at night | GitHub turns timers off in a public repo after 60 days without activity. **Build lab** turns it back on. Run **Delete lab** by hand once |

## Costs

- The VM, its disk and IP address cost money until they're deleted.
- Data coming in is free. Data going out is free for the first 100 GB a month, then about $0.12 per GB from Japan (December 2026).
- A student subscription is disabled when its credit runs out.

More: [CHANGELOG.md](CHANGELOG.md), [LEARNINGS.md](LEARNINGS.md), [HANDOVER.md](HANDOVER.md), [PROMPTS.md](PROMPTS.md)

## Client PC

* When using Azure VPN client on test lab sometimes needs certificate install

# First-time setup

Paste into any PowerShell window. It asks for **Basics** or **Full**, then for administrator rights if it needs them (setup continues in a new window). Safe to run again: anything already installed is skipped.

| | Basics | Full |
|---|---|---|
| Fix, repair or add winget | ✓ | ✓ |
| App Installer, Windows App, Prevent Computer Sleep | ✓ | ✓ |
| Azure VPN Client, WinSCP | | ✓ |
| DigiCert root certificates | | ✓ |

To skip the question, change the last line from `}` to `} -Mode Basics` or `} -Mode Full`.

```powershell
& {
    param(
        [ValidateSet('Basics', 'Full')][string]$Mode,
        [switch]$Relaunched
    )

    # 0. Choose what to install
    if ($Relaunched -and $PSCommandPath) { Remove-Item -LiteralPath $PSCommandPath -ErrorAction SilentlyContinue }

    while (-not $Mode) {
        Write-Host "`n=== Test Lab setup ===" -ForegroundColor Cyan
        Write-Host "  1. Basics  winget, App Installer, Windows App, Prevent Computer Sleep"
        Write-Host "  2. Full    Basics + Azure VPN Client, WinSCP, DigiCert root certificates"
        switch ((Read-Host "Choose 1 or 2 (Q to quit)").Trim()) {
            '1' { $Mode = 'Basics' }
            '2' { $Mode = 'Full' }
            'q' { return }
        }
    }

    # 0.1 Restart in Windows PowerShell as administrator if needed (the script passes itself on)
    $IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $IsAdmin -or $PSVersionTable.PSEdition -eq 'Core') {
        if ($Relaunched) {
            Write-Host "Still not running as administrator. Stopping." -ForegroundColor Red
            return
        }
        $ScriptFile = Join-Path ([System.IO.Path]::GetTempPath()) "testlab-setup-$([guid]::NewGuid()).ps1"
        $OldModulePath = $env:PSModulePath
        try {
            Set-Content -LiteralPath $ScriptFile -Value $MyInvocation.MyCommand.ScriptBlock.ToString() -Encoding UTF8 -ErrorAction Stop
            $env:PSModulePath = $null   # stops PowerShell 7 modules leaking into Windows PowerShell
            Start-Process -FilePath "powershell.exe" -Verb RunAs -ErrorAction Stop -ArgumentList "-NoProfile -NoExit -ExecutionPolicy Bypass -File `"$ScriptFile`" -Mode $Mode -Relaunched"
            Write-Host "Continuing in the new administrator window." -ForegroundColor Green
        } catch {
            Remove-Item -LiteralPath $ScriptFile -ErrorAction SilentlyContinue
            Write-Host "Could not start as administrator: $($_.Exception.Message)" -ForegroundColor Red
        } finally {
            $env:PSModulePath = $OldModulePath
        }
        return
    }

    # 0.2 Settings for this window only
    try { Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force -ErrorAction Stop } catch { Write-Verbose "Execution policy is set by group policy." }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    $Failed = New-Object System.Collections.Generic.List[string]

    function Get-WinGetPath {
        $Command = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($Command) { return $Command.Source }
        $Alias = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\winget.exe"
        if (Test-Path -LiteralPath $Alias) { return $Alias }
    }

    function Install-WinGetPackage {
        param (
            [Parameter(Mandatory)][string]$PackageId,
            [Parameter(Mandatory)][string]$PackageName,
            [string]$Source = "winget"
        )
        Write-Host "`nChecking $PackageName..."
        & $WinGet list --id $PackageId --exact --source $Source --accept-source-agreements --disable-interactivity | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "$PackageName is already installed. Skipping." -ForegroundColor Green
            return
        }
        Write-Host "Installing $PackageName..."
        & $WinGet install --id $PackageId --exact --source $Source --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
        $Code = $LASTEXITCODE
        # winget's codes for "already installed", "no newer version" and "newer version installed"
        $AlreadyInstalled = -1978335189, -1978335153, -1978335135, -1978334963, -1978334962
        if ($Code -eq 0) {
            Write-Host "$PackageName installed." -ForegroundColor Green
        } elseif ($Code -in $AlreadyInstalled) {
            Write-Host "$PackageName is already installed." -ForegroundColor Green
        } elseif ($Code -eq -1978334967) {
            Write-Host "$PackageName installed. Restart the PC to finish." -ForegroundColor Yellow
        } else {
            Write-Warning "$PackageName failed. Exit code: $Code"
            $Failed.Add($PackageName)
        }
    }

    # 1. Fix winget
    Write-Host "`n=== Fixing winget ===" -ForegroundColor Cyan
    try {
        if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
            Write-Host "Installing NuGet package provider..."
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -ErrorAction Stop | Out-Null
        }
        if (-not (Get-Module -Name Microsoft.WinGet.Client -ListAvailable)) {
            Write-Host "Installing Microsoft.WinGet.Client module..."
            Install-Module -Name Microsoft.WinGet.Client -Repository PSGallery -Scope AllUsers -Force -ErrorAction Stop
        }
        Import-Module Microsoft.WinGet.Client -ErrorAction Stop
        Write-Host "Installing or repairing winget..."
        Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
    } catch {
        Write-Warning "winget repair failed: $($_.Exception.Message)"
        $Failed.Add("winget repair")
    }

    $WinGet = Get-WinGetPath
    if ($WinGet) { & $WinGet --version | Out-Host }
    if (-not $WinGet -or $LASTEXITCODE -ne 0) {
        Write-Host "winget still doesn't work, so nothing else was installed. See 'Fix winget manually' in the README." -ForegroundColor Red
        return
    }

    # 2. Install applications
    Write-Host "`n=== Installing applications ($Mode) ===" -ForegroundColor Cyan

    # 2.1 Azure VPN Client
    if ($Mode -eq 'Full') { Install-WinGetPackage -PackageId "9NP355QT2SQB" -PackageName "Azure VPN Client" -Source "msstore" }

    # 2.2 App Installer
    Install-WinGetPackage -PackageId "Microsoft.AppInstaller" -PackageName "App Installer"

    # 2.3 Windows App
    Install-WinGetPackage -PackageId "Microsoft.WindowsApp" -PackageName "Windows App"

    # 2.4 WinSCP
    if ($Mode -eq 'Full') { Install-WinGetPackage -PackageId "WinSCP.WinSCP" -PackageName "WinSCP" }

    # 2.5 Prevent Computer Sleep
    Install-WinGetPackage -PackageId "VovSoft.PreventComputerSleep" -PackageName "Prevent Computer Sleep"

    # 3. Install DigiCert trusted root certificates
    if ($Mode -eq 'Full') {
        Write-Host "`n=== Installing DigiCert certificates ===" -ForegroundColor Cyan
        $Folder = "C:\tmp\DigiCertRoots"
        $Page = "https://knowledge.digicert.com/general-information/digicert-trusted-root-authority-certificates"
        $Installed = 0
        $Roots = 0
        try {
            New-Item -ItemType Directory -Path $Folder -Force -ErrorAction Stop | Out-Null
            $Response = Invoke-WebRequest -Uri $Page -UseBasicParsing -ErrorAction Stop
            $Links = [regex]::Matches($Response.Content, '(?i)href=["'']([^"'']+\.(?:crt|cer|pem))["'']') |
                ForEach-Object { [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value) } |
                Select-Object -Unique

            foreach ($Link in $Links) {
                try {
                    $Uri = [uri]::new([uri]$Page, $Link)
                    $FilePath = Join-Path $Folder ([System.IO.Path]::GetFileName($Uri.AbsolutePath))
                    Invoke-WebRequest -Uri $Uri.AbsoluteUri -OutFile $FilePath -UseBasicParsing -ErrorAction Stop
                    $Cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($FilePath)
                    if ($Cert.Subject -ne $Cert.Issuer) { continue }   # only self-signed roots
                    $Roots++
                    if (Test-Path -Path "Cert:\LocalMachine\Root\$($Cert.Thumbprint)") {
                        Write-Host "Already installed: $($Cert.Subject)" -ForegroundColor Yellow
                    } else {
                        Import-Certificate -FilePath $FilePath -CertStoreLocation "Cert:\LocalMachine\Root" -ErrorAction Stop | Out-Null
                        Write-Host "Installed: $($Cert.Subject)" -ForegroundColor Green
                        $Installed++
                    }
                } catch {
                    Write-Warning "Skipped $Link : $_"
                }
            }
            if ($Roots -eq 0) { throw "No root certificates found on the DigiCert page." }
        } catch {
            Write-Warning "DigiCert certificates failed: $($_.Exception.Message)"
            $Failed.Add("DigiCert certificates")
        }

        # 4. Verify DigiCert certificates
        Write-Host "`n=== DigiCert certificate verification ===" -ForegroundColor Cyan
        Get-ChildItem -Path "Cert:\LocalMachine\Root" | Where-Object {
            $_.Issuer -like "*DigiCert*" -or $_.Subject -like "*DigiCert*"
        } | Format-Table Subject, Thumbprint, NotAfter -AutoSize | Out-Host
        Write-Host "New DigiCert root certificates installed: $Installed"
    }

    # 5. Summary
    Write-Host "`n=== $Mode setup finished ===" -ForegroundColor Cyan
    if ($Failed.Count) {
        Write-Host "Failed: $($Failed -join ', '). Run the script again to retry." -ForegroundColor Red
    } else {
        Write-Host "Everything installed." -ForegroundColor Green
    }
}
```

## Fix winget manually if script fails

```text
Missing or outdated base images. Many Windows Server images on Azure do not include the App Installer (Microsoft.DesktopAppInstaller) by default. On images that do include it, the pre-installed version and its SSL certificate chain are often outdated by the time the VM is provisioned.
```

```powershell
Install-PackageProvider -Name NuGet -Force
Install-Module -Name Microsoft.WinGet.Client -Force -Repository PSGallery
Repair-WinGetPackageManager -Force -Latest
```

## Certificate install for Digicert

```powershell

# Create download folder
$Folder = "C:\tmp\DigiCertRoots"
New-Item -ItemType Directory -Path $Folder -Force | Out-Null

# DigiCert official trusted root certificate page
$Page = "https://knowledge.digicert.com/general-information/digicert-trusted-root-authority-certificates"

# Download official root certificate files
$Response = Invoke-WebRequest -Uri $Page -UseBasicParsing

# Extract DigiCert certificate download links
$Links = [regex]::Matches(
    $Response.Content,
    'href=["'']([^"'']+\.(?:crt|cer|pem))["'']',
    [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
) | ForEach-Object {
    [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value)
} | Select-Object -Unique

$Installed = 0

foreach ($Link in $Links) {
    try {
        if ($Link -notmatch '^https?://') {
            $Link = [uri]::new([uri]$Page, $Link).AbsoluteUri
        }

        $FileName = [System.IO.Path]::GetFileName(
            ([uri]$Link).AbsolutePath
        )

        if (-not $FileName) { continue }

        $FilePath = Join-Path $Folder $FileName

        Invoke-WebRequest -Uri $Link -OutFile $FilePath -UseBasicParsing

        $Cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($FilePath)

        # Install only self-signed root certificates
        if ($Cert.Subject -eq $Cert.Issuer) {
            Import-Certificate -FilePath $FilePath `
                -CertStoreLocation "Cert:\LocalMachine\Root" `
                -ErrorAction Stop | Out-Null

            Write-Host "Installed: $($Cert.Subject)" -ForegroundColor Green
            $Installed++
        }
    }
    catch {
        Write-Warning "Skipped $Link : $_"
    }
}

Write-Host "`nTotal root certificates installed: $Installed" -ForegroundColor Cyan

# Verify DigiCert certificates
Get-ChildItem Cert:\LocalMachine\Root |
    Where-Object { $_.Issuer -like "*DigiCert*" -or $_.Subject -like "*DigiCert*" } |
    Format-Table Subject, Thumbprint, NotAfter -AutoSize
```

# Deploy the app by hand (fallback)

Normally GitHub Actions deploys the app on every push to `app/` (workflow **Test Lab · deploy app**). If GitHub isn't available:

```powershell
cd app
python zip.py      # packages the app into app.zip at the repo root (same script as Tango)
cd ..
./deploy.ps1       # deploys app.zip to labapp-<suffix> in vmpanel-<suffix>
```

# Watch the live logs

`./tail.ps1` streams the web app's logs (Ctrl+C to stop). Same script as Tango.
