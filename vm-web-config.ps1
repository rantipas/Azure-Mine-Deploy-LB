Write-Output "Installing IIS and required features..."

Install-WindowsFeature -Name Web-Server, `
Web-WebServer, `
Web-Common-Http, `
Web-Default-Doc, `
Web-Static-Content, `
Web-Http-Errors, `
Web-App-Dev, `
Web-Asp-Net45, `
Web-Net-Ext45, `
Web-ISAPI-Ext, `
Web-ISAPI-Filter, `
Web-Mgmt-Tools, `
Web-Mgmt-Console `
-IncludeManagementTools

Write-Output "Enabling IIS remote management..."
Set-ItemProperty -Path HKLM:\SOFTWARE\Microsoft\WebManagement\Server `
-Name EnableRemoteManagement -Value 1

Start-Service WMSVC
Set-Service WMSVC -StartupType Automatic

Write-Output "Downloading Web Deploy 3.6..."
$msi = "https://download.microsoft.com/download/0/1/D/01DC28EA-638C-4A22-A57B-4CEF97755C6C/WebDeploy_amd64_en-US.msi"
$path = "$env:TEMP\WebDeploy.msi"

Invoke-WebRequest -Uri $msi -OutFile $path
Start-Process msiexec.exe -ArgumentList "/i `"$path`" /quiet /norestart" -Wait

Write-Output "Configuration completed successfully."
