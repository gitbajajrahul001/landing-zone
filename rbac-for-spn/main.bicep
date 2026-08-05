targetScope = 'managementGroup'

@description('Service Principal Object ID (Enterprise Application Object ID)')
param principalId string

// =========================
// Built-in Role Definitions
// =========================

resource contributorRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: 'b24988ac-6180-42a0-ab88-20f7382dd24c'
}

resource storageAccountContributorRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: '17d1049b-9a84-46fb-8f53-869881c3d3ab'
}

resource keyVaultContributorRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: 'f25e0fa2-a7c8-4377-a976-54943a77a395'
}

resource userAccessAdministratorRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: '18d7d88d-d35e-4fb5-a5c3-7773c20a72d9'
}

resource keyVaultSecretsOfficerRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: 'b86a8fe4-44ce-4948-aee5-eccb2c155cd7'
}

resource acrPullRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: tenant()
  name: '7f951dda-4ed3-4680-a7ca-43fe172d538d'
}

// =========================
// Role Assignments
// =========================

resource contributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, contributorRole.name)
  properties: {
    roleDefinitionId: contributorRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource storageContributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, storageAccountContributorRole.name)
  properties: {
    roleDefinitionId: storageAccountContributorRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource keyVaultContributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, keyVaultContributorRole.name)
  properties: {
    roleDefinitionId: keyVaultContributorRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource userAccessAdministratorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, userAccessAdministratorRole.name)
  properties: {
    roleDefinitionId: userAccessAdministratorRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource keyVaultSecretsOfficerAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, keyVaultSecretsOfficerRole.name)
  properties: {
    roleDefinitionId: keyVaultSecretsOfficerRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource acrPullAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, acrPullRole.name)
  properties: {
    roleDefinitionId: acrPullRole.id
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

