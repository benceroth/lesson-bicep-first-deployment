// Exercise 2: identical to main.bicep except the SKU is Standard_GRS.
@description('Azure region for the Northstar Notes development storage account.')
param location string = 'westeurope'

@description('Globally unique, deterministic storage account name.')
param storageAccountName string = 'stnorthstar${uniqueString(resourceGroup().id)}'

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  sku: {
    // CHANGED: was Standard_LRS.
    name: 'Standard_GRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
  tags: {
    environment: 'dev'
    owner: 'platform-team'
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      // Deleted blobs remain recoverable for exactly seven days.
      days: 7
    }
  }
}

// Pipelines can consume the deployed account name without rebuilding the expression.
output deployedStorageAccountName string = storage.name
