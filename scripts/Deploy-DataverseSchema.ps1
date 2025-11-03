# PowerShell script to deploy Dataverse tables for VerifyID POC
# Prerequisites: Install Power Platform CLI (pac CLI)
# Install: https://aka.ms/PowerPlatformCLI

param(
    [Parameter(Mandatory=$true)]
    [string]$EnvironmentUrl,

    [Parameter(Mandatory=$false)]
    [string]$SolutionName = "VerifyIDPOC"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "VerifyID POC - Dataverse Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Authenticate to Power Platform
Write-Host "Authenticating to Power Platform..." -ForegroundColor Yellow
pac auth create --url $EnvironmentUrl

if ($LASTEXITCODE -ne 0) {
    Write-Host "Authentication failed. Please check your credentials." -ForegroundColor Red
    exit 1
}

Write-Host "Authentication successful!" -ForegroundColor Green
Write-Host ""

# Create solution
Write-Host "Creating solution: $SolutionName..." -ForegroundColor Yellow
pac solution init --publisher-name "KunaT" --publisher-prefix "kt"

# Create Customer table
Write-Host ""
Write-Host "Creating Customer table..." -ForegroundColor Yellow
pac table create `
    --name "Customer" `
    --logical-name "kt_customer" `
    --display-name "Customer" `
    --plural-name "Customers" `
    --primary-attribute-name "kt_name" `
    --primary-attribute-display-name "Full Name" `
    --primary-attribute-description "Customer's full name"

# Add Customer columns
Write-Host "Adding Customer columns..." -ForegroundColor Yellow

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_email" `
    --display-name "Email" `
    --type "string" `
    --max-length 100 `
    --format "email" `
    --required

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_phone" `
    --display-name "Phone" `
    --type "string" `
    --max-length 20 `
    --format "phone"

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_dateofbirth" `
    --display-name "Date of Birth" `
    --type "datetime" `
    --format "dateonly"

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_address" `
    --display-name "Address" `
    --type "memo" `
    --max-length 2000

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_verificationstatus" `
    --display-name "Verification Status" `
    --type "picklist" `
    --required

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_verificationdate" `
    --display-name "Verification Date" `
    --type "datetime"

pac column create `
    --table-logical-name "kt_customer" `
    --name "kt_verificationnotes" `
    --display-name "Verification Notes" `
    --type "memo" `
    --max-length 4000

Write-Host "Customer table created successfully!" -ForegroundColor Green

# Create Identity Document table
Write-Host ""
Write-Host "Creating Identity Document table..." -ForegroundColor Yellow
pac table create `
    --name "IdentityDocument" `
    --logical-name "kt_identitydocument" `
    --display-name "Identity Document" `
    --plural-name "Identity Documents" `
    --primary-attribute-name "kt_name" `
    --primary-attribute-display-name "Document Name" `
    --primary-attribute-description "Document identifier"

# Add Identity Document columns
Write-Host "Adding Identity Document columns..." -ForegroundColor Yellow

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_customer" `
    --display-name "Customer" `
    --type "lookup" `
    --target-table "kt_customer" `
    --required

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_documenttype" `
    --display-name "Document Type" `
    --type "picklist" `
    --required

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_documentnumber" `
    --display-name "Document Number" `
    --type "string" `
    --max-length 100

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_issuingcountry" `
    --display-name "Issuing Country" `
    --type "string" `
    --max-length 100

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_issuedate" `
    --display-name "Issue Date" `
    --type "datetime" `
    --format "dateonly"

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_expirydate" `
    --display-name "Expiry Date" `
    --type "datetime" `
    --format "dateonly"

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_extractedfullname" `
    --display-name "Extracted Full Name" `
    --type "string" `
    --max-length 200

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_extracteddateofbirth" `
    --display-name "Extracted Date of Birth" `
    --type "datetime" `
    --format "dateonly"

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_extractedaddress" `
    --display-name "Extracted Address" `
    --type "memo" `
    --max-length 2000

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_rawairesponse" `
    --display-name "Raw AI Response" `
    --type "memo" `
    --max-length 10000

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_qualityscore" `
    --display-name "Quality Score" `
    --type "decimal" `
    --precision 5

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_validationstatus" `
    --display-name "Validation Status" `
    --type "picklist" `
    --required

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_validationnotes" `
    --display-name "Validation Notes" `
    --type "memo" `
    --max-length 4000

pac column create `
    --table-logical-name "kt_identitydocument" `
    --name "kt_isexpired" `
    --display-name "Is Expired" `
    --type "boolean"

Write-Host "Identity Document table created successfully!" -ForegroundColor Green

# Create Verification Log table
Write-Host ""
Write-Host "Creating Verification Log table..." -ForegroundColor Yellow
pac table create `
    --name "VerificationLog" `
    --logical-name "kt_verificationlog" `
    --display-name "Verification Log" `
    --plural-name "Verification Logs" `
    --primary-attribute-name "kt_name" `
    --primary-attribute-display-name "Log Entry Name" `
    --primary-attribute-description "Log entry identifier"

# Add Verification Log columns
Write-Host "Adding Verification Log columns..." -ForegroundColor Yellow

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_customer" `
    --display-name "Customer" `
    --type "lookup" `
    --target-table "kt_customer" `
    --required

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_identitydocument" `
    --display-name "Identity Document" `
    --type "lookup" `
    --target-table "kt_identitydocument"

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_verificationtype" `
    --display-name "Verification Type" `
    --type "picklist" `
    --required

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_result" `
    --display-name "Result" `
    --type "picklist" `
    --required

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_details" `
    --display-name "Details" `
    --type "memo" `
    --max-length 10000

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_timestamp" `
    --display-name "Timestamp" `
    --type "datetime" `
    --required

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_performedby" `
    --display-name "Performed By" `
    --type "string" `
    --max-length 100

pac column create `
    --table-logical-name "kt_verificationlog" `
    --name "kt_confidence" `
    --display-name "Confidence" `
    --type "decimal" `
    --precision 5

Write-Host "Verification Log table created successfully!" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Deployment completed successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Navigate to Power Apps (make.powerapps.com)" -ForegroundColor White
Write-Host "2. Select your environment" -ForegroundColor White
Write-Host "3. Go to Solutions and verify the tables are created" -ForegroundColor White
Write-Host "4. Configure AI Builder models" -ForegroundColor White
Write-Host "5. Import Power Automate flows" -ForegroundColor White
Write-Host ""
