@description('Deployment region.')
param location string = 'westeurope'

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
}
