# VerifyID POC - Identity Verification System

![Power Platform](https://img.shields.io/badge/Power%20Platform-Ready-blue)
![AI Builder](https://img.shields.io/badge/AI%20Builder-Enabled-green)
![Status](https://img.shields.io/badge/Status-POC-yellow)

## 🎯 Overview

VerifyID is a proof-of-concept identity verification system built on Microsoft Power Platform. It enables customers to upload identity documents (Passport, Medicare Card, Driver's License), uses AI to extract and validate information, and stores the data in Dataverse for compliance and record-keeping.

### Key Features

- 🤖 **AI-Powered Document Processing**: Uses AI Builder to extract information from identity documents
- 💬 **Conversational Interface**: Copilot guides users through the verification process
- 📱 **Mobile-Friendly**: Supports camera capture and file upload
- 📊 **Quality Checks**: Validates document quality and expiry dates
- 🔐 **Secure Storage**: All data encrypted in Dataverse
- 📝 **Audit Trail**: Complete logging of all verification activities
- ⚡ **Automated Workflows**: Power Automate handles document processing

### Supported Documents

- Australian Passport
- Medicare Card
- Australian Driver's License

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Copilot Studio                       │
│            (Conversational Interface)                   │
└───────────────────────┬─────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│                  Power Apps (Canvas)                    │
│              (Document Upload Interface)                │
└───────────────────────┬─────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│              Power Automate (Flow)                      │
│         • Document Processing                           │
│         • AI Builder Integration                        │
│         • Quality Validation                            │
│         • Data Updates                                  │
└───────────────────────┬─────────────────────────────────┘
                        │
            ┌───────────┴───────────┐
            │                       │
            ▼                       ▼
┌───────────────────┐   ┌──────────────────────┐
│   AI Builder      │   │    Dataverse         │
│   • ID Doc Reader │   │    • kt_customer     │
│   • OCR           │   │    • kt_identitydoc  │
└───────────────────┘   │    • kt_verifylog    │
                        └──────────────────────┘
```

## 📋 Prerequisites

### Required Licenses
- Power Apps Premium (for Dataverse)
- Power Automate Premium
- AI Builder capacity (for document processing)
- Copilot Studio (included in Power Apps Premium)

### Required Permissions
- Environment Maker role
- System Customizer or System Administrator

### Tools Required
- Power Platform CLI (pac)
- PowerShell 7.x or later
- Git
- Modern web browser

## 🚀 Deployment Guide

### Step 1: Environment Setup

1. **Navigate to Power Platform Admin Center**
   ```
   https://admin.powerplatform.microsoft.com
   ```

2. **Verify your KT-Dev environment exists**
   - If not, create a new Developer/Sandbox environment

3. **Enable required features**
   - AI Builder
   - Dataverse
   - Copilot Studio

### Step 2: Deploy Dataverse Schema

#### Option A: Using PowerShell (Recommended)

```powershell
# Navigate to project directory
cd VerifyID-POC/scripts

# Run deployment script
./Deploy-DataverseSchema.ps1 -EnvironmentUrl "https://[YOUR_ENV].crm.dynamics.com"
```

#### Option B: Manual Creation

1. Go to [Power Apps](https://make.powerapps.com)
2. Select your KT-Dev environment
3. Go to **Tables** > **New table**
4. Create tables based on JSON schemas in `/dataverse` folder

Refer to detailed schemas:
- [Customer Table](./dataverse/01-CustomerTable.json)
- [Identity Document Table](./dataverse/02-IdentityDocumentTable.json)
- [Verification Log Table](./dataverse/03-VerificationLogTable.json)

### Step 3: Configure AI Builder

1. **Go to AI Builder** in Power Apps
   ```
   make.powerapps.com > AI Builder
   ```

2. **Create ID Document Reader Model**
   - Click "Build" > "Extract information from identity documents"
   - Select "Prebuilt" model
   - Configure for: Passport, ID Card, Driver's License
   - Note the Model ID for use in Flow

3. **Test the Model**
   - Upload sample documents
   - Verify extraction accuracy
   - Adjust confidence thresholds if needed

### Step 4: Import Power Automate Flow

1. **Go to Power Automate**
   ```
   make.powerautomate.com
   ```

2. **Import Flow**
   - Click "Import" > "Import Package (Legacy)"
   - Upload: `/flows/DocumentProcessingFlow.json`
   - Configure connections
   - Replace `[YOUR_AI_BUILDER_MODEL_ID]` with actual Model ID

3. **Enable the Flow**
   - Test with sample data
   - Monitor run history

### Step 5: Create Power App

Follow the detailed guide in:
[Power App Document Upload Guide](./docs/PowerApp-DocumentUpload-Guide.md)

**Quick Steps:**
1. Create new Canvas App (Tablet)
2. Add Dataverse data sources
3. Add Camera and upload controls
4. Implement formulas from guide
5. Publish and note the App ID

### Step 6: Configure Copilot

1. **Go to Copilot Studio**
   ```
   https://copilotstudio.microsoft.com
   ```

2. **Create New Copilot**
   - Name: "VerifyID Assistant"
   - Description: "Identity verification assistant"

3. **Import Topic**
   - Create new topic
   - Copy content from `/copilot/IdentityVerificationTopic.yaml`
   - Replace `[YOUR_POWER_APP_ID]` with actual App ID

4. **Configure Actions**
   - Connect to Dataverse
   - Test topic flows
   - Adjust conversation as needed

5. **Publish Copilot**

### Step 7: Create Model-Driven App (Optional)

For admin/staff to review verifications:

1. **Create Model-Driven App**
   - Include Customer, Identity Document, Verification Log tables
   - Create views and forms
   - Configure security roles

2. **Configure Forms**
   - Customer form with verification status
   - Document form with image viewer
   - Log form for audit trail

## 📖 Usage

### For End Users

1. Access the Copilot (via embedded chat or direct link)
2. Start conversation: "Verify my identity"
3. Follow prompts to:
   - Provide consent
   - Enter basic information
   - Upload documents
   - Review extracted data
4. Receive verification status

### For Administrators

1. Open Model-Driven App
2. Review verification requests
3. Check document quality and extracted data
4. Approve/reject verifications
5. View audit logs

## 🧪 Testing

### Test Scenarios

1. **Happy Path**
   - Upload clear passport image
   - Verify AI extracts data correctly
   - Check customer record updated

2. **Quality Failure**
   - Upload blurry image
   - Verify system requests re-upload
   - Check appropriate log entry

3. **Expired Document**
   - Upload expired passport
   - Verify system detects expiry
   - Check rejection message

4. **Multiple Documents**
   - Upload passport, then Medicare card
   - Verify both stored correctly
   - Check customer status

### Test Data

Sample images should be:
- At least 800x600 pixels
- JPEG or PNG format
- Clear, well-lit
- Shows entire document

## 📊 Monitoring

### Key Metrics to Track

- Documents processed per day
- Average processing time
- Quality check pass/fail rate
- Document type distribution
- Verification completion rate

### Audit Logs

All actions logged in `kt_verificationlog` table:
- Document uploads
- AI processing
- Quality checks
- Manual reviews

Query example:
```sql
SELECT
    kt_name,
    kt_timestamp,
    kt_verificationtype,
    kt_result,
    kt_confidence
FROM kt_verificationlog
WHERE kt_timestamp >= DATEADD(day, -7, GETDATE())
ORDER BY kt_timestamp DESC
```

## 🔒 Security & Compliance

### Data Protection
- All images encrypted at rest in Dataverse
- TLS encryption in transit
- Role-based access control
- Audit logging enabled

### Privacy Considerations
- Obtain explicit consent before collection
- Implement data retention policies
- Provide data deletion capability
- Comply with Australian Privacy Act

### Recommended Policies
- Delete documents after verification (30-90 days)
- Restrict access to authorized personnel
- Log all data access
- Regular security audits

## 🐛 Troubleshooting

### Common Issues

**AI Builder not extracting data**
- Check AI Builder capacity
- Verify model is published
- Check image quality
- Review error logs

**Flow failing**
- Check connections are active
- Verify permissions
- Check AI Builder credits
- Review flow run history

**Copilot not triggering flow**
- Verify topic is published
- Check action connections
- Test with debugger
- Review conversation logs

**Upload not working**
- Check browser permissions (camera)
- Verify HTTPS connection
- Check file size limits
- Test with different browser

## 📈 Future Enhancements

### Phase 2 Features
- ✅ DVS integration (when approved)
- ✅ Facial recognition matching
- ✅ Liveness detection
- ✅ Multi-language support
- ✅ SMS/Email verification
- ✅ Digital signature capture

### Scalability Improvements
- Queue-based processing for high volume
- Azure Functions for complex validations
- Azure Blob Storage for large files
- Power BI dashboard for analytics

## 📝 License

This is a proof-of-concept project for demonstration purposes.

## 🤝 Support

For issues or questions:
1. Check documentation in `/docs` folder
2. Review troubleshooting section
3. Contact Power Platform admin

## 📚 Additional Resources

- [Power Platform Documentation](https://docs.microsoft.com/power-platform/)
- [AI Builder Documentation](https://docs.microsoft.com/ai-builder/)
- [Copilot Studio Documentation](https://docs.microsoft.com/power-virtual-agents/)
- [Australian DVS](https://www.documentverification.gov.au/)

---

**Built with ❤️ using Microsoft Power Platform**
