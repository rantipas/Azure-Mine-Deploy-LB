param location string = 'uaenorth'
param vnetName string = 'my-vnet'
param subnetName string = 'subnet-web'
param adminUsername string
@secure()
param adminPassword string

var vmNames = [
  'webvm01'
  'webvm02'
]

resource vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [
  for vmName in vmNames: {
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
            id: nicResources[vmName].id
          }
        ]
      }
    }
  }
]

resource vmExtensions 'Microsoft.Compute/virtualMachines/extensions@2023-09-01' = [
  for (vm, i) in vms: {
    parent: vm
    name: 'install-web-components'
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
