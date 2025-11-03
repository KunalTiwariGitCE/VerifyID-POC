# Quick Start Guide - VerifyID POC

Get up and running with VerifyID in 30 minutes!

## Prerequisites ✓

Before you begin, ensure you have:

- [ ] Access to Power Platform environment (KT-Dev)
- [ ] Power Apps Premium license
- [ ] AI Builder capacity (trial or paid)
- [ ] System Administrator or System Customizer role

## 5-Step Deployment

### Step 1: Create Tables (10 minutes)

**Manual Method:**

1. Go to [Power Apps](https://make.powerapps.com)
2. Select **KT-Dev** environment
3. Click **Tables** > **New table** > **Set advanced properties**

**Create Customer Table:**
```
Display name: Customer
Plural name: Customers
Primary column: Full Name
```

Add these columns:
- Email (Single line of text, Email format)
- Phone (Single line of text, Phone format)
- Date of Birth (Date and time, Date only)
- Address (Multiple lines of text)
- Verification Status (Choice - create options: Not Started, In Progress, Verified, Failed)
- Verification Date (Date and time)
- Verification Notes (Multiple lines of text)

**Create Identity Document Table:**
```
Display name: Identity Document
Plural name: Identity Documents
Primary column: Document Name
```

Add these columns:
- Customer (Lookup to Customer table)
- Document Type (Choice: Passport, Medicare Card, Driver's License)
- Document Number (Single line of text)
- Extracted Full Name (Single line of text)
- Extracted Date of Birth (Date and time, Date only)
- Expiry Date (Date and time, Date only)
- Quality Score (Decimal number, 0-100)
- Validation Status (Choice: Pending Upload, Processing, Extracted, Quality Check Failed, Validated, Rejected)
- Validation Notes (Multiple lines of text)
- Document Image (Image)

**Create Verification Log Table:**
```
Display name: Verification Log
Plural name: Verification Logs
Primary column: Log Entry Name
```

Add these columns:
- Customer (Lookup to Customer table)
- Identity Document (Lookup to Identity Document table)
- Verification Type (Choice: Document Upload, AI Extraction, Quality Check, Manual Review)
- Result (Choice: Success, Failed, Warning, Error)
- Details (Multiple lines of text)
- Timestamp (Date and time)
- Confidence (Decimal number, 0-100)

Click **Save** for each table.

---

### Step 2: Setup AI Builder (5 minutes)

1. In Power Apps, click **AI Builder** in left menu
2. Click **Explore** > **Extract information from identity documents**
3. Click **Use prebuilt model**
4. Click **Try it out**
5. Upload a sample passport image to test
6. Verify extraction works
7. Note the model ID (appears in URL or model details)

**Model ID:** Save this for later - looks like `msdyn_idreader_xxxxx`

---

### Step 3: Create Power Automate Flow (10 minutes)

1. Go to [Power Automate](https://make.powerautomate.com)
2. Click **Create** > **Automated cloud flow**
3. Name: `VerifyID - Process Document`
4. Trigger: **When a row is added, modified or deleted (Dataverse)**
   - Table: Identity Documents
   - Change type: Added, Modified
   - Scope: Organization

5. Add action: **Condition**
   - Left: Validation Status
   - Condition: equals
   - Right: Processing (100000001)

6. In **If yes** branch, add: **Extract information from identity documents (AI Builder)**
   - Document image: Document Image (from trigger)
   - Model: Select your AI Builder model

7. Add action: **Update a row (Dataverse)**
   - Table: Identity Documents
   - Row ID: Identity Document (ID from trigger)
   - Set fields:
     - Extracted Full Name = Full Name (from AI)
     - Extracted Date of Birth = Date of Birth (from AI)
     - Document Number = Document Number (from AI)
     - Expiry Date = Expiry Date (from AI)
     - Quality Score = Confidence × 100 (from AI)
     - Validation Status = Validated

8. Add action: **Add a new row (Dataverse)**
   - Table: Verification Logs
   - Set fields:
     - Log Entry Name = concat('Processed-', utcNow())
     - Customer = Customer (from trigger)
     - Identity Document = Identity Document (from trigger)
     - Verification Type = AI Extraction
     - Result = Success
     - Timestamp = utcNow()
     - Confidence = Quality Score

9. **Save** the flow

---

### Step 4: Create Simple Upload App (3 minutes)

For the POC, we'll create a minimal upload interface:

1. In Power Apps, click **Create** > **Canvas app from blank**
   - Name: VerifyID Upload
   - Format: Tablet

2. Click **Data** > Add data source > Select all three tables

3. Add controls:
   - **Add picture** control (for file upload)
   - **Dropdown** (for document type)
   - **Button** (Submit)

4. Configure **Dropdown**:
   - Items: `["Passport", "Medicare Card", "Driver's License"]`

5. Configure **Button** OnSelect:
```powerFx
Patch(
    'Identity Documents',
    Defaults('Identity Documents'),
    {
        'Document Name': "Doc-" & Text(Now(), "yymmdd-hhmmss"),
        'Document Image': Upload1.Media,
        'Document Type': Switch(
            Dropdown1.Selected.Value,
            "Passport", 'Document Type (Identity Documents)'.Passport,
            "Medicare Card", 'Document Type (Identity Documents)'.'Medicare Card',
            "Driver's License", 'Document Type (Identity Documents)'.'Driver''s License'
        ),
        'Validation Status': 'Validation Status (Identity Documents)'.Processing
    }
);
Notify("Document uploaded!", NotificationType.Success)
```

6. **Save** and **Publish**

---

### Step 5: Test End-to-End (2 minutes)

1. Open your VerifyID Upload app
2. Select "Passport" from dropdown
3. Upload a clear passport image (use a sample/test image)
4. Click Submit
5. Wait 5-10 seconds
6. Go to Power Apps > Tables > Identity Documents
7. Open the latest record
8. Verify:
   - ✓ Image uploaded
   - ✓ Status = Validated
   - ✓ Extracted data populated
   - ✓ Quality score > 70

**Success!** Your POC is working! 🎉

---

## What's Next?

### Enhance the POC

1. **Add Copilot Interface**
   - Follow: `/docs/copilot/IdentityVerificationTopic.yaml`
   - Create conversational experience

2. **Add Model-Driven App**
   - For admin review interface
   - Create views for pending/verified documents

3. **Improve Quality Checks**
   - Add expiry date validation
   - Add image quality pre-check
   - Add duplicate detection

4. **Add Notifications**
   - Email on successful verification
   - SMS for failed uploads
   - Admin alerts for reviews needed

### Production Readiness

- [ ] Security review
- [ ] Add error handling
- [ ] Set up monitoring
- [ ] Create backup process
- [ ] Document user guide
- [ ] Train support team

---

## Troubleshooting

### AI Builder not working
**Issue:** AI extraction returns empty
**Solution:**
- Check AI Builder capacity (Power Platform Admin Center)
- Verify model is published
- Test with high-quality sample image

### Flow not triggering
**Issue:** Flow doesn't run after upload
**Solution:**
- Check flow is turned ON
- Verify trigger table is correct
- Check flow run history for errors
- Ensure connections are active

### Image not uploading
**Issue:** Document Image column stays empty
**Solution:**
- Check image file size (max 30MB)
- Verify image column is enabled on table
- Use supported formats (JPG, PNG)
- Check app permissions

### Low quality score
**Issue:** Quality score consistently low
**Solution:**
- Use better quality images
- Ensure good lighting
- Avoid glare/shadows
- Document should fill frame
- Use at least 1024x768 resolution

---

## Sample Test Data

### Test Images

Create these test scenarios:

1. **Good Quality Passport**
   - Clear, well-lit image
   - All text readable
   - Expected: Quality > 90%

2. **Poor Quality Passport**
   - Blurry or dark
   - Expected: Quality < 70%

3. **Expired Passport**
   - Clear image but expiry date in past
   - Expected: Validation should note expiry

### Test Customer Data

```
Name: John Test Citizen
Email: john.test@example.com
Phone: +61 400 000 000
DOB: 1990-01-01
```

---

## Key URLs

Save these for quick access:

- **Power Apps:** https://make.powerapps.com
- **Power Automate:** https://make.powerautomate.com
- **AI Builder:** https://make.powerapps.com > AI Builder
- **Admin Center:** https://admin.powerplatform.microsoft.com
- **Your Environment:** https://[your-env].crm.dynamics.com

---

## Getting Help

### Common Questions

**Q: How much does this cost?**
A: For POC, you can use:
- Power Apps trial (free 30 days)
- AI Builder trial (5000 credits)
- Power Automate trial (free 30 days)

**Q: How long to deploy?**
A: Following this guide: 30 minutes
With Copilot and full features: 2-3 hours

**Q: Can I use in production?**
A: This POC needs enhancements for production:
- Security review
- Error handling
- Monitoring
- Compliance review

**Q: What about DVS integration?**
A: DVS requires government approval and is not included in POC. This uses AI-based validation only.

---

## Success Criteria

You've successfully deployed the POC when:

- ✅ Can upload passport image
- ✅ AI extracts name, DOB, document number
- ✅ Data stored in Dataverse
- ✅ Flow runs automatically
- ✅ Quality score calculated
- ✅ Logs created

---

**Next:** Review full [README.md](../README.md) for advanced features and production deployment.
