$ErrorActionPreference = "Stop"

$location = "centralindia"
$owner = "vitthal"
$envName = "dev"
$prefix = "vitthal-rg"
$count = 3  # Change this if you want more (e.g., 5 creates vitthal-rg-1 to vitthal-rg-5)

foreach ($i in 1..$count) {
    $rg = "$prefix-$i"
    Write-Host "Creating resource group: $rg in $location..."
    az group create `
        --name $rg `
        --location $location `
        --tags "owner=$owner" "env=$envName" `
        --output table

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create resource group: $rg"
    }
}

Write-Host "`nYour resource groups:"
az group list `
    --query "[?starts_with(name,'vitthal-')].{Name:name,Location:location,Status:properties.provisioningState}" `
    --output table