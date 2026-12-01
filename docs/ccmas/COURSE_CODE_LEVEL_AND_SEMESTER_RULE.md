# Clariva Course-Code Parsing Rule

**Status:** Product-owner rule supplied for the national catalogue's initial classification logic; must remain configurable and auditable.

## Rule supplied

For a standard course code whose numeric component has three digits:

1. **Level:** the first digit identifies the level: 1 = 100 Level, 2 = 200 Level, 3 = 300 Level, 4 = 400 Level, 5 = 500 Level.
2. **Semester:** the final digit identifies the semester by parity: odd = First Semester; even = Second Semester.

Examples:
- CSC 101 → 100 Level, First Semester
- CSC 102 → 100 Level, Second Semester
- GET 211 → 200 Level, First Semester
- TEL 324 → 300 Level, Second Semester
- EEE 593 → 500 Level, First Semester

## Implementation requirements

- Parse the numeric component after removing the course prefix and whitespace; preserve the original code exactly as printed.
- Apply this rule only when the numeric component matches the expected three-digit pattern and its first digit is in the supported 1–5 range.
- Store the derived values with provenance, e.g. `level_source = 'course_code_rule'`, `semester_source = 'course_code_parity_rule'`, and a rule version.
- Do not overwrite explicit source or institution curriculum values. Store source/institution values separately and resolve conflicts through a visible exception/override record.
- If a code is malformed, uses a nonstandard numeric shape, or cannot be parsed confidently, leave the derived value unset and flag it for review.
- Do not infer a programme's availability at an institution from a national CCMAS code.

## Explicit exception identified in the Engineering and Technology CCMAS

The Engineering and Technology CCMAS has a special SIWES/Engineering Valuation note: GET 299, GET 399, GET 499 and GET 404 are described as credited for GPA computation in the second semester of 400 Level. This source-level scheduling note must be preserved as an explicit exception to ordinary code-derived placement. It does not change the code-derived level identity of each course (e.g. GET 299 remains code-derived as 200 Level); it is a separate scheduling/credit rule recorded against the programme curriculum.

This distinction is essential: the course-code rule provides a useful default classification, while a source- or institution-specific explicit rule takes precedence for the relevant scheduling context.

## Required validation

- Check every extracted code against its table's stated level. Flag mismatches rather than silently moving the course.
- Check for explicit source notes that override code-derived semester or scheduling.
- Compare the national default with institution-approved curricula before presenting institution-specific registration details.
- Keep a review report of all exceptions and malformed codes.

## Example validation cases

| Code | Derived level | Derived semester | Handling |
|---|---:|---|---|
| CSC 101 | 100 | First | Standard parse |
| CSC 102 | 100 | Second | Standard parse |
| GET 299 | 200 | First | Retain code-derived values; separately apply explicit SIWES scheduling note where applicable |
| GET 404 | 400 | Second | Standard parity agrees with SIWES/valuation note |
| TEL 100 | 100 | Second | Standard parse; even final digit |
