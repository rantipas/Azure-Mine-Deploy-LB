param location string = 'uaenorth'
param adminUsername string
@secure()
param adminPassword string

param vnetName string = 'my-vnet'
param subnetName string = 'subnet-web'

var vmNames = [
  'webvm01'
  'webvm02'
]

resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' existing = {
  name: vnetName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-05-01' existing = {
  parent: vnet
  name: subnetName
}

resource nics 'Microsoft.Network/networkInterfaces@2023-05-01' = [
  for vmName in vmNames: {
    name: '${vmName}-nic'
    location: location
    properties: {
      ipConfigurations: [
        {
          name: 'ipconfig1'
          properties: {
            subnet: {
              id: subnet.id
            }
            privateIPAllocationMethod: 'Dynamic'
          }
        }
      ]
    }
  }
]

resource vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [
  for (vmName, i) in vmNames: {
    name: vmName
    location: location
    properties: {
      hardwareProfile: {
        vmSize: 'Standard_B2ms'
      }
      osProfile: {
        computerName: vmName
        adminUsername: adminUsername
        adminPassword: adminPassword
      }
      storageProfile: {
        imageReference: {
          publisher: 'MicrosoftWindowsServer'
          offer: 'WindowsServer'
          sku: '2019-Datacenter'
          version: 'latest'
        }
        osDisk: {
          createOption: 'FromImage'
        }
      }
      networkProfile: {
        networkInterfaces: [
          {
            id: nics[i].id
          }
        ]
      }
    }
  }
]

resource iisExtensions 'Microsoft.Compute/virtualMachines/extensions@2023-09-01' = [for (vmName, i) in vmNames: {
  name: '${vmName}/InstallIISAndWebDeploy'
  location: location
  properties: {
    publisher: 'Microsoft.Compute'
    type: 'CustomScriptExtension'
    typeHandlerVersion: '1.10'
    autoUpgradeMinorVersion: true
    settings: {
      commandToExecute: 'powershell -ExecutionPolicy Unrestricted -Command "Install-WindowsFeature -Name Web-Server, Web-Asp-Net45, Web-ISAPI-Ext, Web-ISAPI-Filter, Web-Mgmt-Service -IncludeManagementTools; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $url = \'https://download.microsoft.com/download/0/1/D/01DC28EA-638C-4A22-A57B-4CEF97755C6C/WebDeploy_amd64_en-US.msi\'; $file = \'C:\\Windows\\Temp\\webdeploy.msi\'; Invoke-WebRequest -Uri $url -OutFile $file; Start-Process msiexec.exe -ArgumentList \'/i\', $file, \'/quiet\', \'/norestart\', \'ADDLOCAL=ALL\' -Wait; Set-Service -Name wmsvc -StartupType Automatic; Start-Service -Name wmsvc"'
    }
  }
  dependsOn: [
    vms[i]
  ]
}]
