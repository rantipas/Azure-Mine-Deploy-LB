param location string = 'uaenorth'
param resourceGroupName string
param vnetName string = 'my-vnet'
param subnetName string = 'subnet-web'
param adminUsername string
@secure()
param adminPassword string

var vmNames = [
  'webvm01'
  'webvm02'
]

resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' existing = {
  name: vnetName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-05-01' existing = {
  name: '${vnet.name}/${subnetName}'
}

resource nics 'Microsoft.Network/networkInterfaces@2023-05-01' = [for vm in vmNames: {
  name: '${vm}-nic'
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
}]

resource vms 'Microsoft.Compute/virtualMachines@2023-07-01' = [for (vm, i) in vmNames: {
  name: vm
  location: location
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    osProfile: {
      computerName: vm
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
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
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
}]

resource vmExtension 'Microsoft.Compute/virtualMachines/extensions@2023-07-01' = [for (vm, i) in vmNames: {
  name: '${vm}/install-web'
  location: location
  properties: {
    publisher: 'Microsoft.Compute'
    type: 'CustomScriptExtension'
    typeHandlerVersion: '1.10'
    settings: {
      fileUris: [
        'https://rantipas@dev.azure.com/rantipas/AgileProject/_git/vnet/vm-web-config.ps1'
      ]
      commandToExecute: 'powershell -ExecutionPolicy Unrestricted -File vm-web-config.ps1'
    }
  }
}]
