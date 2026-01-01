Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Install-WindowsFeature Web-Asp-Net45
Install-WindowsFeature Web-ISAPI-Ext
Install-WindowsFeature Web-ISAPI-Filter

# Enable IIS remote management
Set-WebConfigurationProperty `
  -Filter "/system.webServer/management" `
  -Name "enabled" `
  -Value "True"

# Install Web Deploy 3.6
$msi = "https://download.microsoft.com/download/1/D/1/1D1E7A1E-B48E-4E2A-A3B7-3F7D32C0C9E7/WebDeploy_amd64_en-US.msi"
$path = "$env:TEMP\webdeploy.msi"
Invoke-WebRequest $msi -OutFile $path
Start-Process msiexec.exe -ArgumentList "/i $path /quiet" -Wait
