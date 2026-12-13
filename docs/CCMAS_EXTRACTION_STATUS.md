# Clariva — NUC CCMAS Extraction Status

Status date: 13 December 2026

## Batch 01 — PR #114

[PR #114 — ten-programme course contents and outcomes](https://github.com/ProIdeaCodeStudio/Clariva/pull/114) remains open and in draft, based on the CCMAS catalogue extraction branch.

- Ten Engineering and Technology programme sections have working extracts.
- All 140 programme-prefixed course codes have a corresponding record or explicit status note.
- Shared-course working catalogue: 41 numbered entries representing 38 distinct course codes.
- Detailed content/outcome records include TEL 402, BME 214, GET 501 and GET 502.
- TAE 555 is confirmed as a four-unit compulsory project with 180 practical hours, but a dedicated detailed content/outcome block was not located in the inspected section.
- AAE 506 is confirmed as Engineering Project II (four units, compulsory, PH 180) in the programme table; a dedicated detailed block was not located.

Outstanding:
- AAE 506 and TAE 555 still need dedicated detailed course blocks or an explicit final source-location note.
- AAE 101, CPE 102/112 and TEL 100/102 source identity/metadata discrepancies remain open.
- ELE 101 remains a truncated text-layer passage.
- TEL 402 retains the global-table versus detailed-heading practical-hour discrepancy.
- AAE 501 remains intentionally limited to safe, high-level academic design scope; sensitive operational propulsion/trajectory material is not reproduced. AAE 405/407 remain restricted-content omissions.
- Three repeated shared-course headings and programme-specific GET 404 title variants need reconciliation.
- Rendered-page/image verification remains incomplete because the official PDF rendered-page screenshot endpoint was inaccessible through the available viewer. No page-image verification is claimed.

## Batch 02 — PR #118

[PR #118 — ten Environmental Engineering course records](https://github.com/ProIdeaCodeStudio/Clariva/pull/118) remains open and in draft.

- Text-layer review is complete for EVE 101, EVE 202, EVE 203, CEE 301, CEE 303, CEE 304, CEE 305, EVE 301, EVE 302 and EVE 401.
- Environmental Engineering values are retained where CEE 303/304/305 differ from the Civil Engineering records.
- EVE 401 preserves both source presentations: the Environmental Engineering 400-Level table lists 3 units, compulsory, LH 40, PH 45; the detailed heading lists 3 units, compulsory, LH 30, PH 45.
- Rendered-page verification remains incomplete. Do not import this batch into the live content bank yet.

## Curriculum extraction is not question extraction

These batches extract and reconcile CCMAS programme structures, course contents and learning outcomes. They are not past examination questions and are not a CBT question bank.

The earlier CBT validation infrastructure was deployed to production, but the later product policy no longer requires human mathematical review for eligible AI-generated practice questions. The no-review access policy and student-facing accuracy notice were deployed on 13 December 2026, with PostgreSQL 16 regression tests passing. Production still has no question records. The ten-question MTS 201 pilot batch remains draft-only and has not been imported.

The planned workflow is to use curriculum material as source context and generate original AI-assisted practice questions. Eligible AI-generated questions may be used without a separate human-review approval step, but must be clearly labelled and accompanied by an accuracy notice. Never represent AI-generated questions as official NUC questions or verified past questions. The no-review access policy does not imply that a question bank has already been imported or populated.

Preserve source discrepancies rather than inferring missing content or outcomes. Do not merge PR #114 or #118, import the batches or generate CBT questions from them until the remaining source-reconciliation and page-image gates are resolved.
