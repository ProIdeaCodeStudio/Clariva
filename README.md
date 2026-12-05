# Clariva

**From Confusion to Confidence.**

Clariva is an educational platform developed by **Pro Idea**. Its current live experience provides organised academic resources and role-based study and resource-management tools, with a longer-term vision of supporting learners across tertiary institutions and senior secondary education.

**Website:** https://proideacodestudio.github.io/Clariva/

## Product scope

Clariva is not intended to be permanently limited to one university. FUTA is the initial environment for building, validating and improving the platform because it is the environment its founder knows directly. The wider direction includes learners at other tertiary institutions and senior secondary school students, including learners preparing for SSCE examinations.

That wider audience is a product direction, not a claim that every audience or feature is already supported in the live website. The current resource-library workflows are the available product experience; institution-wide onboarding and a dedicated SSCE learning and examination experience remain future expansion work.

## What you can access on Clariva

Clariva provides different workspaces according to each account's role. Your role determines which dashboard tools and responsibilities are available.

### Students

A verified student can:
- Browse academic resources organised by academic level and semester.
- Explore featured materials, search the collection and filter by resource type.
- Read PDF resources in the integrated document viewer and navigate between pages.
- Save selected PDFs to the device and revisit them from Saved Offline Resources.
- View and confirm academic profile information, including academic-level timeline details.
- Manage account access and personalise the profile avatar.
- Use the Learning Hub for personal flashcard decks and approved-question practice as reviewed question sets become available.
- Receive in-app notifications and enable device push notifications where supported. Some devices, including iPhones, may require Clariva to be installed on the Home Screen before push notifications can be enabled.

### Course representatives

A course representative continues to use their existing account and retains the student learning experience. During an active appointment, the representative receives only the additional resource-management permissions assigned to that appointment.

Depending on the appointment, this can include uploading resources and/or updating resources within the defined academic level, department and optional course scope. Appointment periods are recorded, and access is limited to the active appointment and granted permissions. Course representatives do not automatically receive full administrator privileges.

### Administrators

Verified administrators use the Admin Dashboard to:
- Review account and resource summaries and platform activity indicators.
- Upload, search, filter, edit and manage academic resources.
- Select files from device storage or Google Drive and submit reviewed batches.
- Appoint and manage course representatives, including their academic scope, permissions and term. The candidate search includes registered accounts across the available account roles; an appointment does not change the person's underlying account role.
- Publish announcements to all users, selected account roles or a chosen academic level.
- Receive relevant administrative notifications about new student registrations and resource activity.

### Owner

The Owner Dashboard includes the administrative resource-management experience and additional platform-wide oversight. The owner can:
- Review account totals, role and verification information, resource summaries and platform activity.
- Browse a compact account directory showing names and verification status, with filters for all accounts, admins, students and current course representatives.
- Open an account's details to view contact information, login and creation timestamps, academic level, department and course-representative appointment history.
- Contact users by email, phone or WhatsApp.
- Change eligible account roles and verification status.
- Revoke administrative access and remove eligible accounts.
- Access the resource-management, course-representative and announcement tools available in the administrative workspace.

Owner-level controls are reserved for the owner account.

## Learning and profile development

Clariva's Learning Hub foundation has been merged into the project. It introduces a separate practice and flashcard experience while keeping the existing Resource Library and saved-PDF workflow separate. The CBT engine serves approved questions only; **no approved question set is currently available**, so practice sessions will remain unavailable until reviewed material is added. AI Study Support remains a placeholder, and AI-generated questions must be labelled and academically reviewed before publication.

Department is now a required academic profile detail. New registrations collect it, and existing accounts are asked to provide it when the updated dashboard experience reaches them online. The requirement is deferred while using offline saved resources so the offline workflow is not blocked.

## Features shared across workspaces

Signed-in users have access to the notification centre, role-appropriate platform updates, guided introductions to dashboard features and connectivity feedback. The **My Academic Details** option is also available in navigation across the student, administrator and owner workspaces so each signed-in user can correct their own academic level and timeline. Changes are validated and recorded; changing level resets the prior confirmation and revokes any current or scheduled course-representative appointment, which must then be renewed.

Device push notifications are available across the student, course-representative, administrator and owner workspaces on supported browsers and devices. Platform-specific requirements may apply, including Home Screen installation on iPhones. Selecting a device notification opens the notification inbox in the dashboard associated with the user's account role.

Clariva includes an installable web-app setup with browser-specific guidance. On iPhone and iPad, use Safari’s Share menu and choose Add to Home Screen; on supported Android and desktop browsers, use the browser’s Install app option. Clariva also supports offline continuation for eligible returning users and access to previously saved learning resources. The Student Resource Library supports browser/device Back navigation through its level, semester and course views. iOS installation acceptance testing remains outstanding; broader low-bandwidth and offline capabilities continue to be developed and validated.

## Product overview

A public, non-technical account of Clariva's development and current user-facing capabilities is available in [CLARIVA_DEVELOPMENT_OVERVIEW.txt](docs/CLARIVA_DEVELOPMENT_OVERVIEW.txt).

This repository's public documentation is intentionally limited to product history and user-facing information. It does not provide technical operating instructions, internal implementation details, privileged procedures or troubleshooting guidance.

## Support and ownership

Clariva is developed and maintained by **Pro Idea**.

For technical questions, account-access issues requiring intervention, security concerns or change requests, contact the project owner directly:

**Email:** [proidea2025@gmail.com](mailto:proidea2025@gmail.com)

## Ownership and permitted use

Clariva's original source code, visual identity, graphics, written content and other original project materials are proprietary to their respective rights holders. Unless a separate written permission or third-party licence applies, no permission is granted to reproduce, redistribute, modify, publish or commercially exploit those materials.

See [LICENSE](LICENSE). Third-party libraries and services remain subject to their own licences and terms.

---

**Clariva** is a product developed by **Pro Idea**.  
Copyright © 2026 Pro Idea. All rights reserved.
