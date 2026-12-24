targetScope = 'subscription'

// The whole lab: network + VM in testlab-<suffix> (last 4 characters of the subscription ID).
// Built and deleted by the GitHub workflows. Running it again only updates the Remote Desktop rule.

param location string = 'japaneast'

@description('Public IPv4 address allowed to use Remote Desktop.')
param clientIp string

@secure()
param adminPassword string

param adminUsername string = 'auser'

var suffix = substring(subscription().id, length(subscription().id) - 4, 4)

resource group 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'testlab-${suffix}'
  location: location
}

module network './network.bicep' = {
  name: 'network'
  scope: group
  params: {
    location: location
    subscriptionSuffix: suffix
    clientIp: clientIp
  }
}

module vm './testlab.bicep' = {
  name: 'vm'
  scope: group
  params: {
    location: location
    subscriptionSuffix: suffix
    adminUsername: adminUsername
    adminPassword: adminPassword
    subnetId: network.outputs.subnetId
  }
}

output publicIp string = vm.outputs.vmPublicIpAddress
