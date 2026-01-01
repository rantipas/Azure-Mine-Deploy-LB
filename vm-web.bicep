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

var powershellCommand = '''
powershell -ExecutionPolicy Unrestricted -Command "
Install-WindowsFeature Web-Server,Web-Asp-Net45,Web-ISAPI-Ext,Web-ISAPI-Filter;
Enable-WindowsOptionalFeature -Online -FeatureName IIS-ManagementService -All;
Set-ItemProperty HKLM:\\SOFTWARE\\Microsoft\\WebManagement\\Server -Name EnableRemoteManagement -Value 1;
Restart-Service WMSVC;
Invoke-WebRequest https://download.microsoft.com/download/0/1/D/01D06854-CA0C-46F8-BE4E-BCF98B3E1A9C/WebDeploy_amd64_en-US.msi -OutFile WebDeploy.msi;
Start-Process msiexec.exe -ArgumentList '/i WebDeploy.msi /quiet /norestart' -Wait
"
'''

resource vmExtensions 'Microsoft.Compute/virtualMachines/extensions@2023-09-01' = [
  for (vmName, i) in vmNames: {
    name: 'install-web'
    parent: vms[i]
    location: location
    properties: {
      publisher: 'Microsoft.Compute'
      type: 'CustomScriptExtension'
      typeHandlerVersion: '1.10'
      autoUpgradeMinorVersion: true
      settings: {
        commandToExecute: powershellCommand
      }
    }
  }
]

