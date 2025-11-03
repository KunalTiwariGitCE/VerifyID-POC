# Power App: Document Upload Interface

## Overview
This Canvas App provides the document upload interface that is launched from the Copilot conversation.

## Components to Create

### 1. Screen: DocumentUploadScreen

#### Controls:

**Camera Control (CameraControl1)**
- Type: Camera
- Position: Top center
- Size: 640x480
- OnSelect: `Set(capturedImage, CameraControl1.Stream)`

**Image Display (ImageDisplay1)**
- Type: Image
- Position: Below camera
- Size: 320x240
- Image: `capturedImage`
- Visible: `!IsBlank(capturedImage)`

**Upload Button (BtnCapture)**
- Type: Button
- Text: "📸 Capture Document"
- OnSelect:
```
Set(capturedImage, CameraControl1.Photo);
UpdateContext({showPreview: true})
```

**File Upload Alternative (FileUpload1)**
- Type: Add picture
- OnSelect:
```
Set(uploadedFile, FileUpload1.SelectedFile);
UpdateContext({showPreview: true})
```

**Preview Section**
- Visible: `showPreview`
- Contains:
  - Image preview
  - Quality indicator
  - Confirm/Retake buttons

**Confirm Button (BtnConfirm)**
- Text: "✅ Confirm Upload"
- OnSelect:
```powerFx
// Create document record
Set(newDoc, Patch(
    'Identity Documents',
    Defaults('Identity Documents'),
    {
        'Document Name': "Doc-" & Text(Now(), "yyyymmdd-hhmmss"),
        Customer: LookUp('Customers', 'Customer' = Param("customerId")),
        'Document Type': Param("documentType"),
        'Document Image': If(
            !IsBlank(capturedImage),
            capturedImage,
            uploadedFile
        ),
        'Validation Status': 'Validation Status (Identity Documents)'.Processing
    }
));

// Log the upload
Patch(
    'Verification Logs',
    Defaults('Verification Logs'),
    {
        'Log Entry Name': "Upload-" & Text(Now()),
        Customer: LookUp('Customers', 'Customer' = Param("customerId")),
        'Identity Document': newDoc,
        'Verification Type': 'Verification Type (Verification Logs)'.'Document Upload',
        Result: 'Result (Verification Logs)'.Success,
        Timestamp: Now(),
        'Performed By': User().FullName
    }
);

// Return to copilot
Launch(Param("returnUrl") & "?documentId=" & newDoc.'Identity Document')
```

**Retake Button (BtnRetake)**
- Text: "🔄 Retake Photo"
- OnSelect:
```powerFx
UpdateContext({
    showPreview: false,
    capturedImage: Blank()
})
```

**Quality Tips Panel**
- Type: Container
- Contains helpful tips:
  - "Ensure good lighting"
  - "Avoid shadows and glare"
  - "Keep document flat"
  - "Capture all edges"

#### Variables Used:
```powerFx
// On App Start
OnStart =
    Set(customerId, Param("customerId"));
    Set(documentType, Param("documentType"));
    Set(returnUrl, Param("returnUrl"));

// Screen variables
capturedImage: Image
uploadedFile: File
showPreview: Boolean
newDoc: Record
```

## Power Apps Formula Reference

### Creating the Document Record
```powerFx
Patch(
    'Identity Documents',
    Defaults('Identity Documents'),
    {
        'Document Name': "Doc-" & Text(Now(), "yyyymmdd-hhmmss"),
        Customer: {
            '@odata.type': "#Microsoft.Dynamics.CRM.kt_customer",
            'kt_customerid': GUID(Param("customerId"))
        },
        'Document Type': Value(Param("documentType")),
        'Document Image': capturedImage,
        'Validation Status': 100000001  // Processing
    }
)
```

### Image Quality Pre-Check (Optional)
```powerFx
// Basic image quality check before upload
If(
    CountRows(
        Filter(
            Split(JSON(capturedImage, JSONFormat.IncludeBinaryData), ","),
            Len(Value) > 10000  // Minimum file size check
        )
    ) > 0,
    true,  // Good quality
    Notify("Image quality too low. Please retake.", NotificationType.Warning);
    false
)
```

## Setup Instructions

### Step 1: Create Canvas App
1. Go to Power Apps (make.powerapps.com)
2. Create new Canvas app (Tablet layout)
3. Name it "VerifyID Document Upload"

### Step 2: Add Data Sources
1. Click "Data" in left panel
2. Add connections:
   - Dataverse (kt_customer)
   - Dataverse (kt_identitydocument)
   - Dataverse (kt_verificationlog)

### Step 3: Build the Interface
1. Insert Camera control
2. Add Image control for preview
3. Add buttons (Capture, Confirm, Retake)
4. Add File upload control as alternative
5. Style with your theme

### Step 4: Configure Formulas
Copy the formulas from above into respective OnSelect properties

### Step 5: Test the App
1. Save and publish
2. Test camera functionality
3. Test file upload
4. Verify records are created in Dataverse

### Step 6: Get App ID
1. Go to app details
2. Copy the App ID (Web link)
3. Use this ID in Copilot Studio topic
   - Replace `[YOUR_POWER_APP_ID]` with actual ID

## Alternative: Use Power Apps Component Framework (PCF)

If you want a more integrated experience, consider building a PCF control instead of a full Canvas App. This can be embedded directly in the Model-Driven App.

## Security Considerations

1. **Permissions**: Ensure app has proper permissions to create records
2. **Image Storage**: Images are stored in Dataverse (encrypted at rest)
3. **Access Control**: Only authenticated users can upload
4. **Audit Trail**: All uploads are logged in Verification Log table

## Troubleshooting

**Camera not working:**
- Check browser permissions
- Ensure HTTPS connection
- Try file upload as alternative

**Upload fails:**
- Check Dataverse connection
- Verify table permissions
- Check file size limits (max 30MB for Dataverse images)

**Image quality poor:**
- Add pre-flight quality check
- Provide real-time feedback
- Show sample images
