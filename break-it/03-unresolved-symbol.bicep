resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: missingStorage
  name: 'default'
}
