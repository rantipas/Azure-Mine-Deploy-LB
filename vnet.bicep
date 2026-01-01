param location string = 'uaenorth'
param vnetName string = 'my-vnet'
param addressPrefix string = '10.0.0.0/16'
param subnetWebPrefix string = '10.0.1.0/24'

resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressPrefix
      ]
    }
    subnets: [
      {
        name: 'subnet-web'
        properties: {
          addressPrefix: subnetWebPrefix
        }
      }
    ]
  }
}
