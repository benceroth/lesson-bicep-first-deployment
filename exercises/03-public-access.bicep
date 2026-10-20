// Exercise 3: identical to main.bicep except public blob access is enabled.
// Use it for what-if only. Do not deploy it.
@description('Azure region for the Northstar Notes development storage account.')
param location string = 'westeurope'

@description('Globally unique, deterministic storage account name.')
param storageAccountName string = 'stnorthstar${uniqueString(resourceGroup().id)}'

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  sku: {
    // Northstar uses locally redundant storage for this development workload.
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    // CHANGED: was false.
    allowBlobPublicAccess: true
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
