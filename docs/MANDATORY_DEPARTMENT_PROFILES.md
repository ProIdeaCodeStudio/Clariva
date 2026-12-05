# Mandatory Department Profile Field

## Scope
- Add `students.department` as a nullable text field with a 2–120 character validation constraint.
- Require a department during new student registration and pass it through Supabase Auth metadata.
- Extend the existing auth-user trigger so new student profiles store the submitted department.
- Prompt every existing signed-in account with a blocking, non-dismissable one-time department form on the undergraduate, admin, and owner dashboards when its department is missing.
- Save the current user's department through an authenticated, security-definer RPC. The RPC checks the caller's own account and accepts only student, admin, or owner profiles.
- Preserve offline saved-resource access: the mandatory prompt is skipped in offline mode because the profile cannot be saved while disconnected.

## Existing-account behaviour
- The migration does not invent or backfill departments.
- Existing profiles remain null until their account holder submits the department.
- On the next online dashboard visit after deployment, an account with no department is prompted before normal dashboard interaction.
- The form has no dismiss or cancel action; a successful save reloads the current dashboard.

## Validation and release gates
- Apply the migration before publishing the updated frontend, so the new column and RPC exist when the frontend queries them.
- Test registration metadata → auth trigger → student profile persistence.
- Test the required prompt on student, admin, owner, and course-representative accounts.
- Test blank, whitespace-only, too-short, too-long, offline, and successful submissions.
- Verify one account cannot update another account's department.
- Test existing offline resource access remains available.
- This branch does not change the production database and is not deployed.
