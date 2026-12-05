# Owner Dashboard — User Management Directory

**Merged:** 5 December 2026 (PR #108)  
**Production migration:** `20261205210000_owner_user_management_directory` applied successfully  
**Frontend asset:** `OwnerDashboard.js?v=20261205-1`  
**App-shell cache:** v53

## Directory layout

The owner account directory is intentionally compact and does not require horizontal scrolling. Its table shows only:
- Name
- Verification status

The directory filters are:
- All
- Admins
- Students
- Course reps

The search field searches account names. Selecting a name opens the account detail view rather than expanding the table with more columns.

## Account detail view

The selected account view includes:
- Email address and phone number
- Email, phone-call and WhatsApp contact actions
- Last dashboard login and last authentication sign-in
- Account creation timestamp
- Account role and verification status
- Academic level and department
- Academic-level confirmation and timeline information
- Course-representative appointment history, including course, department, level, term and revocation information

Existing owner controls for changing eligible roles, verifying/revoking verification and removing eligible non-owner accounts remain in the detail view. The owner's own account and all owner accounts remain protected from these controls.

## Course representative classification

Course representative is an appointment, not a global account role. The directory's Course reps filter uses a non-revoked appointment whose start and end month/year include the current month. The account's actual role remains Student, Admin or Owner.

## Data access and privacy

The compact directory RPC returns only the fields needed to render the list and filter appointments. Contact and academic details are fetched only after the owner selects a name. Both RPCs enforce an owner check in private functions; their public API wrappers are SECURITY INVOKER. Anonymous execution is revoked.

## Responsive table correction

PR #111 removed a legacy 760px minimum-width rule that would have overridden the compact table sizing. The app-shell cache was advanced to v53 so installed clients retrieve the corrected owner page.

## Release verification

Production checks confirmed:
- Both RPCs exist in the private schema with SECURITY DEFINER implementation.
- Both public wrappers are SECURITY INVOKER.
- Anonymous users cannot execute either public RPC.
- Authenticated callers can invoke the wrappers, with owner authorization enforced inside the private functions.

Still required in the live UI:
- Test All/Admins/Students/Course reps filters.
- Open several account details and confirm phone, email, timestamps, level and department.
- Verify mailto, tel and WhatsApp links.
- Test role, verification and removal controls, including protection for owner accounts.
- Confirm active, future, expired and revoked course-rep appointments are classified correctly.
- Verify the updated GitHub Pages frontend and installed PWA cache on an actual device.
