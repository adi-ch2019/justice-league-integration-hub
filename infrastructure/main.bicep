param environment string = 'dev'
param resourcePrefix string = 'jl'

// Available regions for Static Web Apps
var staticWebAppLocation = 'eastasia'  // Closest to South India
var functionLocation = 'southindia'    // OK for Functions
var centralLocation = 'centralindia'   // OK for APIM + Logic Apps

// Resource Groups
var centralRG = 'rg-${resourcePrefix}-${environment}-central'
var southRG = 'rg-${resourcePrefix}-${environment}-south'
var eastRG = 'rg-${resourcePrefix}-${environment}-east'

// ===== EAST ASIA (Static Web Apps) =====
resource eastResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: eastRG
  location: staticWebAppLocation
}

// ===== Static Web App (East Asia) =====
resource staticWebApp 'Microsoft.Web/staticSites@2022-09-01' = {
  parent: eastResourceGroup
  name: 'swa-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: staticWebAppLocation
  sku: {
    name: 'Free'
  }
  properties: {
    allowConfigFileUpdates: true
  }
}

// ===== CENTRAL INDIA (APIM + Logic Apps) =====
resource centralResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: centralRG
  location: centralLocation
}

// ===== SOUTH INDIA (Function App) =====
resource southResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: southRG
  location: functionLocation
}

// ===== Function App (South India) =====
resource storageAccount 'Microsoft.Storage/storageAccounts@2022-09-01' = {
  parent: southResourceGroup
  name: 'st${resourcePrefix}${environment}${uniqueString(resourceGroup().id)}'
  location: functionLocation
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
}

resource functionPlan 'Microsoft.Web/serverfarms@2022-09-01' = {
  parent: southResourceGroup
  name: 'plan-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: functionLocation
  sku: {
    name: 'Y1'
    tier: 'Dynamic'
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

resource functionApp 'Microsoft.Web/sites@2022-09-01' = {
  parent: southResourceGroup
  name: 'func-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: functionLocation
  kind: 'functionapp'
  properties: {
    serverFarmId: functionPlan.id
  }
}

// ===== API Management (Central India) =====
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

// ===== Logic Apps (Central India) =====
resource logicApp 'Microsoft.Logic/workflows@2019-05-01' = {
  parent: centralResourceGroup
  name: 'la-${resourcePrefix}-${environment}-${uniqueString(resourceGroup().id)}'
  location: centralLocation
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      parameters: {
        functionUrl: {
          type: 'string'
          defaultValue: 'https://${functionApp.name}.azurewebsites.net/api/ProcessSignal'
        }
      }
      triggers: {
        manual: {
          type: 'Request'
          kind: 'Http'
          inputs: {
            schema: {
              type: 'object'
              properties: {
                city: { type: 'string' }
                threat: { type: 'string' }
                hero: { type: 'string' }
              }
            }
          }
        }
      }
      actions: {
        Parse_Request: {
          type: 'ParseJson'
          inputs: {
            content: '@triggerBody()'
            schema: {
              type: 'object'
              properties: {
                city: { type: 'string' }
                threat: { type: 'string' }
                hero: { type: 'string' }
              }
            }
          }
        }
        Call_Function: {
          type: 'Http'
          inputs: {
            method: 'POST'
            uri: "@parameters('functionUrl')"
            body: {
              city: "@body('Parse_Request')?['city']"
              threat: "@body('Parse_Request')?['threat']"
              hero: "@body('Parse_Request')?['hero']"
            }
          }
        }
        Response: {
          type: 'Response'
          inputs: {
            statusCode: 200
            body: "@body('Call_Function')"
          }
        }
      }
    }
  }
}
