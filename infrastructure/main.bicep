param environment string = 'dev'
param resourcePrefix string = 'jl'

// Updated locations based on availability
var apiRegion = 'southindia'  // APIM, Logic Apps, Functions
var staticWebRegion = 'centralus'  // Static Web Apps only here
var storageRegion = 'southindia'

// Resource Groups
var centralRG = 'rg-${resourcePrefix}-${environment}-api'
var southRG = 'rg-${resourcePrefix}-${environment}-static'

// ===== RESOURCE GROUPS =====
resource apiResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: centralRG
  location: apiRegion
}

resource staticResourceGroup 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: southRG
  location: staticWebRegion
}

// ===== 1. STORAGE ACCOUNT (South India) =====
resource storageAccount 'Microsoft.Storage/storageAccounts@2022-09-01' = {
  name: 'st${resourcePrefix}${environment}${uniqueString(resourceGroup().id)}'
  location: apiRegion
  resourceGroup: apiResourceGroup.name
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
  }
}

// ===== 2. FUNCTION APP (South India - Consumption Plan) =====
resource functionPlan 'Microsoft.Web/serverfarms@2022-09-01' = {
  name: 'plan-${resourcePrefix}-${environment}'
  location: apiRegion
  resourceGroup: apiResourceGroup.name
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
  name: 'func-${resourcePrefix}-${environment}'
  location: apiRegion
  resourceGroup: apiResourceGroup.name
  kind: 'functionapp'
  properties: {
    serverFarmId: functionPlan.id
    siteConfig: {
      appSettings: [
        { name: 'FUNCTIONS_WORKER_RUNTIME', value: 'dotnet' }
        { name: 'FUNCTIONS_EXTENSION_VERSION', value: '~4' }
        { name: 'AzureWebJobsStorage', value: 'DefaultEndpointsProtocol=https;AccountName=${storageAccount.name};AccountKey=${storageAccount.listKeys().keys[0].value};EndpointSuffix=core.windows.net' }
      ]
    }
  }
}

// ===== 3. API MANAGEMENT (South India - Consumption) =====
resource apiManagement 'Microsoft.ApiManagement/service@2022-08-01' = {
  name: 'apim-${resourcePrefix}-${environment}'
  location: apiRegion
  resourceGroup: apiResourceGroup.name
  sku: {
    name: 'Consumption'
  }
  properties: {
    publisherEmail: 'admin@justiceleague.com'
    publisherName: 'Justice League'
  }
}

// ===== 4. LOGIC APP (South India - Consumption) =====
resource logicApp 'Microsoft.Logic/workflows@2019-05-01' = {
  name: 'la-${resourcePrefix}-${environment}'
  location: apiRegion
  resourceGroup: apiResourceGroup.name
  properties: {
    state: 'Enabled'
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      parameters: {
        functionUrl: {
          type: 'string'
          defaultValue: 'https://${functionApp.properties.defaultHostName}/api/ProcessSignal'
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
              city: '@body(''Parse_Request'')?[''city'']'
              threat: '@body(''Parse_Request'')?[''threat'']'
              hero: '@body(''Parse_Request'')?[''hero'']'
            }
          }
        }
        Response: {
          type: 'Response'
          inputs: {
            statusCode: 200
            body: {
              message: '@{action(''Call_Function'')?[''body'']?[''message'']}'
              timestamp: '@utcNow()'
            }
          }
        }
      }
    }
  }
}

// ===== 5. STATIC WEB APP (Central US - Free) =====
resource staticWebApp 'Microsoft.Web/staticSites@2022-09-01' = {
  name: 'swa-${resourcePrefix}-${environment}'
  location: staticWebRegion
  resourceGroup: staticResourceGroup.name
  sku: {
    name: 'Free'
  }
  properties: {
    allowConfigFileUpdates: true
    repositoryUrl: 'https://github.com/yourusername/justice-league-integration-hub'
    repositoryBranch: 'main'
  }
}

// ===== OUTPUTS =====
output functionAppUrl string = 'https://${functionApp.properties.defaultHostName}'
output apiManagementUrl string = 'https://${apiManagement.properties.gatewayUrl}'
output staticWebAppUrl string = 'https://${staticWebApp.properties.defaultHostname}'
output logicAppUrl string = '${logicApp.properties.definition.triggers.manual.inputs.uri}'
