param environment string = 'dev'
param location string = 'centralindia'
param resourcePrefix string = 'jl'

// Central India Resources
var centralLocation = 'centralindia'
var southLocation = 'southindia'

// Resource Group Names
var centralRG = 'rg-${resourcePrefix}-${environment}-central'
var southRG = 'rg-${resourcePrefix}-${environment}-south'

// ===== CENTRAL INDIA RESOURCES =====
targetScope = 'subscription'

resource centralResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: centralRG
  location: centralLocation
}

resource southResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: southRG
  location: southLocation
}

// ===== 1. API Management (Central India) =====
resource apiManagement 'Microsoft.ApiManagement/service@2022-08-01' = {
  parent: centralResourceGroup
  name: 'apim-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: centralLocation
  sku: {
    name: 'Consumption'
  }
  properties: {
    publisherEmail: 'admin@justiceleague.com'
    publisherName: 'Justice League'
  }
}

// ===== 2. Logic Apps (Central India) =====
resource logicApp 'Microsoft.Logic/workflows@2019-05-01' = {
  parent: centralResourceGroup
  name: 'la-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: centralLocation
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      // More definition here
    }
  }
}

// ===== 3. Function App (South India) =====
resource storageAccount 'Microsoft.Storage/storageAccounts@2022-09-01' = {
  parent: southResourceGroup
  name: 'st${resourcePrefix}${environment}${uniqueString(resourceGroup().id)}'
  location: southLocation
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
}

resource functionApp 'Microsoft.Web/sites@2022-09-01' = {
  parent: southResourceGroup
  name: 'func-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: southLocation
  kind: 'functionapp'
  properties: {
    serverFarmId: functionPlan.id
  }
}

resource functionPlan 'Microsoft.Web/serverfarms@2022-09-01' = {
  parent: southResourceGroup
  name: 'plan-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: southLocation
  sku: {
    name: 'Y1'
    tier: 'Dynamic'
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

// ===== 4. Storage for Angular UI (South India) =====
resource staticWebApp 'Microsoft.Web/staticSites@2022-09-01' = {
  parent: southResourceGroup
  name: 'swa-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: southLocation
  sku: { name: 'Free' }
  properties: {
    allowConfigFileUpdates: true
  }
}

// ===== 5. Entra ID App Registration (Manual) =====
// Note: App registration must be done manually via Azure Portal
