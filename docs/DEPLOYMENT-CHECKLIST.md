# VerifyID POC Deployment Checklist

Use this checklist to ensure all components are properly deployed and configured.

## Pre-Deployment

### Environment Preparation
- [ ] Power Platform environment created (KT-Dev)
- [ ] Required licenses assigned
  - [ ] Power Apps Premium
  - [ ] Power Automate Premium
  - [ ] AI Builder capacity
- [ ] User permissions verified
  - [ ] Environment Maker role
  - [ ] System Customizer or System Administrator
- [ ] Power Platform CLI installed
- [ ] PowerShell 7.x installed

### Planning
- [ ] Solution name decided: `VerifyIDPOC`
- [ ] Publisher prefix: `kt`
- [ ] Environment URL noted: `https://[YOUR_ENV].crm.dynamics.com`
- [ ] Deployment timeline planned
- [ ] Test users identified

## Phase 1: Dataverse Schema

### Table Creation
- [ ] Customer table (kt_customer) created
  - [ ] All columns added
  - [ ] Validation rules configured
  - [ ] Forms created
- [ ] Identity Document table (kt_identitydocument) created
  - [ ] All columns added
  - [ ] Lookup relationships configured
  - [ ] Image column enabled
- [ ] Verification Log table (kt_verificationlog) created
  - [ ] All columns added
  - [ ] Lookup relationships configured

### Verification Steps
- [ ] Can create Customer record manually
- [ ] Can create Identity Document record
- [ ] Can upload image to Identity Document
- [ ] Lookup relationships work
- [ ] All picklists display correctly

### Documentation
- [ ] Table schemas documented
- [ ] Relationships diagram created
- [ ] Security roles planned

## Phase 2: AI Builder

### Model Configuration
- [ ] AI Builder capacity allocated
- [ ] Prebuilt ID Document Reader model accessed
- [ ] Model tested with sample documents
  - [ ] Passport sample tested
  - [ ] Medicare card sample tested
  - [ ] Driver's license sample tested
- [ ] Model ID copied and saved
- [ ] Confidence thresholds determined

### Testing
- [ ] Clear images tested (expected: high confidence)
- [ ] Blurry images tested (expected: low confidence)
- [ ] Expired documents tested
- [ ] Field extraction accuracy verified
- [ ] Processing time acceptable (<5 seconds)

### Documentation
- [ ] Model ID documented
- [ ] Supported fields listed
- [ ] Confidence thresholds documented

## Phase 3: Power Automate

### Flow Import
- [ ] DocumentProcessingFlow imported
- [ ] Dataverse connections configured
- [ ] AI Builder connection configured
- [ ] Model ID updated in flow
- [ ] Environment variables set

### Flow Configuration
- [ ] Trigger configured (Dataverse table)
- [ ] AI Builder action configured
- [ ] Conditions configured
  - [ ] Quality check threshold
  - [ ] Expiry check
- [ ] Error handling configured
- [ ] Logging actions configured

### Testing
- [ ] Flow runs on document upload
- [ ] AI extraction works correctly
- [ ] Quality check works
- [ ] Expiry check works
- [ ] Success path tested
- [ ] Failure path tested
- [ ] Error handling tested
- [ ] Logs created correctly

### Documentation
- [ ] Flow documented
- [ ] Error codes documented
- [ ] Run history reviewed

## Phase 4: Power Apps

### Canvas App Creation
- [ ] Canvas app created
- [ ] Dataverse connections added
- [ ] Camera control added
- [ ] File upload control added
- [ ] Image preview added

### Formula Implementation
- [ ] OnStart formula configured
- [ ] Capture button formula implemented
- [ ] Upload button formula implemented
- [ ] Confirm button formula implemented
- [ ] Retake button formula implemented
- [ ] Quality tips panel added

### Testing
- [ ] Camera works in browser
- [ ] File upload works
- [ ] Image preview displays
- [ ] Document record created
- [ ] Image stored in Dataverse
- [ ] Navigation works
- [ ] Error handling works

### Publishing
- [ ] App published
- [ ] App ID copied
- [ ] App shared with test users
- [ ] Mobile responsive testing done

### Documentation
- [ ] App ID documented
- [ ] Formula reference documented
- [ ] User guide created

## Phase 5: Copilot Studio

### Copilot Creation
- [ ] Copilot created
- [ ] Name: "VerifyID Assistant"
- [ ] Description added
- [ ] Icon/avatar configured

### Topic Configuration
- [ ] Identity Verification topic created
- [ ] Trigger phrases added
- [ ] Conversation flow configured
- [ ] Variables defined
- [ ] Questions configured

### Actions Configuration
- [ ] Dataverse actions configured
  - [ ] Create Customer
  - [ ] Get Document Status
  - [ ] Update Customer
- [ ] Power App launch configured
  - [ ] App ID updated
  - [ ] Parameters configured
  - [ ] Return URL configured

### Testing
- [ ] Trigger phrases work
- [ ] Conversation flow natural
- [ ] Customer creation works
- [ ] Power App launches correctly
- [ ] Document status retrieval works
- [ ] Success messages display
- [ ] Error messages display
- [ ] Retry logic works
- [ ] Multiple documents tested

### Publishing
- [ ] Topic published
- [ ] Copilot published to:
  - [ ] Teams (if applicable)
  - [ ] Website (if applicable)
  - [ ] Embedded chat (if applicable)
- [ ] Test users can access

### Documentation
- [ ] Conversation flows documented
- [ ] Trigger phrases listed
- [ ] Variables documented

## Phase 6: Model-Driven App (Optional)

### App Creation
- [ ] Model-driven app created
- [ ] Tables added
  - [ ] Customer
  - [ ] Identity Document
  - [ ] Verification Log
- [ ] Site map configured

### Forms & Views
- [ ] Customer form customized
  - [ ] Verification status prominent
  - [ ] Document sub-grid added
- [ ] Identity Document form customized
  - [ ] Image viewer added
  - [ ] Extracted data section
  - [ ] Validation section
- [ ] Verification Log view created
- [ ] Custom views created
  - [ ] Pending verifications
  - [ ] Completed verifications
  - [ ] Failed verifications

### Security
- [ ] Security roles created
  - [ ] VerifyID Admin (full access)
  - [ ] VerifyID Reviewer (read + update)
  - [ ] VerifyID User (read only)
- [ ] Roles assigned to users

### Testing
- [ ] Can view customer records
- [ ] Can view documents
- [ ] Can see images
- [ ] Can update verification status
- [ ] Logs display correctly
- [ ] Search works
- [ ] Filters work

### Publishing
- [ ] App published
- [ ] Shared with appropriate users
- [ ] Added to app list

### Documentation
- [ ] User guide created
- [ ] Admin guide created
- [ ] Security model documented

## Phase 7: Integration Testing

### End-to-End Testing
- [ ] Complete user journey tested
  1. [ ] Start copilot conversation
  2. [ ] Provide consent
  3. [ ] Enter personal details
  4. [ ] Upload passport
  5. [ ] Verify extraction
  6. [ ] Upload Medicare card
  7. [ ] Upload driver's license
  8. [ ] Complete verification
- [ ] All data stored correctly
- [ ] All logs created
- [ ] Email notifications work (if configured)

### Edge Cases
- [ ] Expired document
- [ ] Poor quality image
- [ ] Wrong document type
- [ ] Network failure during upload
- [ ] Concurrent uploads
- [ ] Very large image files
- [ ] Unsupported file formats

### Performance Testing
- [ ] Response time < 5 seconds
- [ ] AI processing < 10 seconds
- [ ] Can handle 10 concurrent users
- [ ] No memory leaks in long sessions

### Security Testing
- [ ] Unauthorized access blocked
- [ ] Images encrypted at rest
- [ ] Audit logs created
- [ ] No sensitive data in logs
- [ ] HTTPS enforced
- [ ] Consent required

## Phase 8: Documentation & Training

### Documentation Complete
- [ ] README.md finalized
- [ ] Deployment guide reviewed
- [ ] Architecture diagram created
- [ ] API documentation (if applicable)
- [ ] Troubleshooting guide updated
- [ ] FAQ created

### Training Materials
- [ ] User guide created
- [ ] Admin guide created
- [ ] Video walkthrough recorded (optional)
- [ ] Screenshots added to guides
- [ ] Test account credentials provided

### Knowledge Transfer
- [ ] Demo to stakeholders completed
- [ ] Admin team trained
- [ ] Support team briefed
- [ ] Escalation process defined

## Phase 9: Monitoring & Maintenance

### Monitoring Setup
- [ ] AI Builder usage dashboard
- [ ] Flow run history review process
- [ ] Error alerting configured
- [ ] Usage analytics configured
- [ ] Backup strategy defined

### Maintenance Plan
- [ ] Update schedule defined
- [ ] Backup schedule configured
- [ ] Capacity monitoring process
- [ ] Incident response plan
- [ ] Change management process

## Phase 10: Go-Live

### Pre-Production Checklist
- [ ] All tests passed
- [ ] Performance acceptable
- [ ] Security reviewed
- [ ] Documentation complete
- [ ] Training complete
- [ ] Backup tested
- [ ] Rollback plan ready

### Production Deployment
- [ ] Production environment prepared
- [ ] Solution deployed to production
- [ ] Production testing completed
- [ ] Users notified
- [ ] Support team ready

### Post-Deployment
- [ ] Monitor for first 24 hours
- [ ] Collect user feedback
- [ ] Address any issues
- [ ] Review metrics
- [ ] Plan improvements

## Sign-Off

### Stakeholder Approval
- [ ] Business owner approval
- [ ] IT security approval
- [ ] Compliance approval
- [ ] End user acceptance

### Documentation
- [ ] Deployment date recorded
- [ ] Issues log created
- [ ] Lessons learned documented
- [ ] Next phase planned

---

## Notes

**Deployment Date:** _______________

**Deployed By:** _______________

**Environment:** _______________

**Version:** _______________

## Issues Encountered

| Issue | Resolution | Date |
|-------|------------|------|
|       |            |      |
|       |            |      |

## Next Steps

1.
2.
3.
