# AI Builder Setup Guide

This guide walks you through setting up AI Builder models for the VerifyID POC.

## Prerequisites

- AI Builder capacity allocated to your environment
- Power Apps Premium license
- Access to Power Apps environment

## AI Builder Capacity

### Check Current Capacity

1. Go to Power Platform Admin Center
2. Select your environment
3. Navigate to Resources > Capacity
4. Check AI Builder credits

### AI Builder Credits Required

**For POC/Testing:**
- ~100 credits (included in trial)

**For Production:**
- Estimate: 1 credit per document
- Budget accordingly based on expected volume

## Model Setup

### Option 1: Prebuilt ID Document Reader (Recommended)

This is the easiest option and works for most scenarios.

#### Step-by-Step Setup:

1. **Navigate to AI Builder**
   ```
   https://make.powerapps.com > AI Builder > Explore
   ```

2. **Select Prebuilt Model**
   - Click "Extract information from identity documents"
   - Select "Use prebuilt model"

3. **Test the Model**
   - Click "Try it out"
   - Upload sample documents:
     - Australian Passport
     - Medicare Card
     - Driver's License

4. **Review Extraction Fields**

   **Passport:**
   - Full Name (Given Names + Surname)
   - Date of Birth
   - Passport Number
   - Issue Date
   - Expiry Date
   - Nationality
   - Sex

   **Driver's License:**
   - Full Name
   - Date of Birth
   - License Number
   - Address
   - Issue Date
   - Expiry Date
   - State

   **Medicare Card:**
   - Name
   - Medicare Number
   - Individual Reference Number (IRN)
   - Expiry Date

5. **Note the Model ID**
   - Click on model details
   - Copy Model ID (looks like: `msdyn_idreader_...`)
   - Save for use in Power Automate flow

6. **Configure in Power Automate**
   - Open DocumentProcessingFlow
   - Find "Extract_Document_Info" action
   - Paste Model ID

### Option 2: Custom Model

Use this if you need to extract additional fields not covered by prebuilt model.

#### Create Custom Model:

1. **Start Custom Model**
   - AI Builder > Build > Document processing
   - Name: "VerifyID Custom Extractor"

2. **Define Document Types**

   **Document Type 1: Passport**
   - Add collections (fields to extract):
     - Passport Number
     - Full Name
     - Date of Birth
     - Issue Date
     - Expiry Date
     - Nationality

   **Document Type 2: Medicare Card**
   - Add collections:
     - Medicare Number
     - IRN
     - Full Name
     - Expiry Date

   **Document Type 3: Driver's License**
   - Add collections:
     - License Number
     - Full Name
     - Date of Birth
     - Address
     - State
     - Expiry Date

3. **Upload Sample Documents**
   - Need at least 5 examples of each document type
   - Ensure variety (different states, formats)

4. **Tag Fields**
   - For each sample, draw boxes around fields
   - Label them correctly
   - Be consistent

5. **Train Model**
   - Click "Train"
   - Wait 15-30 minutes
   - Review training report

6. **Test Model**
   - Use "Quick test" with new images
   - Verify accuracy
   - Retrain if needed (add more samples)

7. **Publish Model**
   - Click "Publish"
   - Note Model ID

## Integration with Power Automate

### Configure Flow Action

```json
{
  "type": "AIBuilder.ExtractInformationFromIdentityDocuments",
  "inputs": {
    "modelId": "[YOUR_MODEL_ID]",
    "documentImage": "@triggerOutputs()?['body/kt_documentimage']"
  },
  "outputs": {
    "predictionOutput": {
      "fullName": "string",
      "dateOfBirth": "datetime",
      "documentNumber": "string",
      "expiryDate": "datetime",
      "issueDate": "datetime",
      "address": "string",
      "country": "string"
    },
    "confidence": "number"
  }
}
```

### Handle Different Document Types

```json
{
  "type": "Switch",
  "expression": "@triggerOutputs()?['body/kt_documenttype']",
  "cases": {
    "100000000": {
      "case": "Passport",
      "actions": ["Extract passport fields"]
    },
    "100000001": {
      "case": "Medicare",
      "actions": ["Extract Medicare fields"]
    },
    "100000002": {
      "case": "License",
      "actions": ["Extract license fields"]
    }
  }
}
```

## Field Mapping

### Passport → Dataverse

| AI Builder Field | Dataverse Column |
|-----------------|------------------|
| fullName | kt_extractedfullname |
| dateOfBirth | kt_extracteddateofbirth |
| documentNumber | kt_documentnumber |
| expiryDate | kt_expirydate |
| issueDate | kt_issuedate |
| nationality | kt_issuingcountry |

### Medicare Card → Dataverse

| AI Builder Field | Dataverse Column |
|-----------------|------------------|
| fullName | kt_extractedfullname |
| medicareNumber | kt_documentnumber |
| expiryDate | kt_expirydate |

### Driver's License → Dataverse

| AI Builder Field | Dataverse Column |
|-----------------|------------------|
| fullName | kt_extractedfullname |
| dateOfBirth | kt_extracteddateofbirth |
| licenseNumber | kt_documentnumber |
| expiryDate | kt_expirydate |
| address | kt_extractedaddress |
| state | kt_issuingcountry |

## Quality & Confidence Thresholds

### Recommended Thresholds

```
Confidence > 90% : Auto-approve
Confidence 70-90% : Manual review
Confidence < 70%  : Reject/re-upload
```

### Implement in Flow

```json
{
  "type": "Condition",
  "expression": "@outputs('Extract_Document_Info')?['confidence']",
  "greater": 0.7,
  "actions": {
    "if_yes": "Process document",
    "if_no": "Request re-upload"
  }
}
```

## Optimization Tips

### Improve Accuracy

1. **Image Quality**
   - Minimum resolution: 1024x768
   - Good lighting (no shadows)
   - No glare or reflections
   - Document fills most of frame

2. **Training Data**
   - Use diverse samples
   - Include edge cases
   - Different lighting conditions
   - Various document conditions (new, worn)

3. **Pre-processing**
   - Auto-rotate documents
   - Adjust brightness/contrast
   - Crop to document edges

### Reduce Costs

1. **Client-Side Validation**
   - Check image quality before upload
   - Verify file size
   - Basic format check

2. **Caching**
   - Don't reprocess same document
   - Cache results temporarily

3. **Batch Processing**
   - Process multiple pages at once
   - Use scheduled flows for non-urgent

## Monitoring

### Track Model Performance

1. **AI Builder Analytics**
   - Go to AI Builder > Analytics
   - Review:
     - Success rate
     - Average confidence
     - Processing time

2. **Custom Telemetry**
   Store in Verification Log:
   - Confidence scores
   - Processing time
   - Success/failure rate
   - Field extraction accuracy

### Common Issues

**Low Confidence Scores**
- Image quality poor
- Document type not in training set
- Model needs retraining

**Wrong Data Extracted**
- Field tagging incorrect
- Need more training samples
- Document format changed

**Slow Processing**
- High concurrent load
- Large image files
- Check AI Builder service health

## Testing Checklist

- [ ] Test with clear, high-quality images
- [ ] Test with poor quality images
- [ ] Test with different document types
- [ ] Test expired documents
- [ ] Test foreign passports (if applicable)
- [ ] Test edge cases (damaged documents, old formats)
- [ ] Verify all fields extracted correctly
- [ ] Check confidence scores
- [ ] Test error handling
- [ ] Monitor AI Builder credits usage

## Resources

- [AI Builder Documentation](https://docs.microsoft.com/ai-builder/)
- [ID Document Reader](https://docs.microsoft.com/ai-builder/prebuilt-id-reader)
- [AI Builder Licensing](https://docs.microsoft.com/ai-builder/administer-licensing)
- [Best Practices](https://docs.microsoft.com/ai-builder/learn-ai-builder)

## Support

For AI Builder issues:
1. Check AI Builder service health
2. Review model training report
3. Test with known-good samples
4. Contact Microsoft Support if persists
