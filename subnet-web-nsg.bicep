param location string = 'uaenorth'
param vnetName string = 'my-vnet'
param subnetName string = 'subnet-web'
param nsgName string = 'nsg-web'

resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' existing = {
  name: vnetName
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-05-01' existing = {
  name: nsgName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-05-01' = {
  name: '${vnet.name}/${subnetName}'
  properties: {
    networkSecurityGroup: {
      id: nsg.id
    }
  }
}
