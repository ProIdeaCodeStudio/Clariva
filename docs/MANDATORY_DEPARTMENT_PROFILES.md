# Mandatory Department Profile Field

## Scope
- Add `students.department` as a nullable text field with a 2–120 character validation constraint.
- Require a department during new student registration and pass it through Supabase Auth metadata.
- Extend the existing auth-user trigger so new student profiles store the submitted department.
- Prompt every existing signed-in account with a blocking, non-dismissable one-time department form on the undergraduate, admin, and owner dashboards when its department is missing.
- Save the current user's department through an authenticated RPC. The exposed RPC uses an invoker wrapper and delegates to a narrowly scoped private implementation that checks the caller's own account and accepts only student, admin, or owner profiles.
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
## Release status — 5 December 2026

- Merged into `main` in pull request #102.
- Production migration `20261205160000_mandatory_student_department` applied successfully.
- The production check found 35 existing profiles and all 35 initially have no department value. No department values were inferred or backfilled.
- The frontend change is merged. Service-worker cache refreshes PR #104 and PR #109 ensure installed clients can retrieve the updated profile script; PR #109 also refreshes the shared route-guard script and app-shell cache to v52.
- The public Pages rollout and live account-by-account acceptance are not independently confirmed in this record.
- The existing-account gate is expected to require each account holder to enter their own department when the updated dashboard is available online. Offline mode intentionally skips the prompt so saved resources remain accessible.
- The migration's public RPC is a SECURITY INVOKER wrapper; the scoped SECURITY DEFINER implementation resides in the private schema.
