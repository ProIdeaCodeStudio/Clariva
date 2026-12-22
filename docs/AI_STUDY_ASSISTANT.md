# Clariva AI Study Assistant

## Purpose

The AI Study Assistant provides signed-in Clariva learners with conversational help for understanding academic concepts, working through problems and exploring study topics. It is a supplementary learning aid, not a replacement for lecturer guidance, course materials or independent verification.

## Learner experience

- The assistant is accessed through Clariva's compact floating AI widget.
- The widget remains positioned at the bottom-right on desktop and retains its compact interaction model.
- The open panel is deliberately larger for reading and composing longer academic explanations: up to 520px wide and 720px tall on desktop, with a near-screen-width, height-limited layout on mobile. The floating launcher remains compact.
- The conversation area is independently scrollable. Scrolling a long conversation is designed not to scroll the page behind the widget.
- Responses support readable headings, bold and italic emphasis, lists, inline code and fenced code. A rendering correction prevents Markdown emphasis markers from being left visibly around formatted text.
- Mathematical expressions can be rendered as formatted equations when the response includes supported LaTeX delimiters, including `\\(...\\)`, `\\[...\\]`, `$...$` and single-dollar inline math. Single-dollar expressions must also trigger the lazy MathJax loader.
- The conversation panel has contained scrolling: scrolling within a long conversation should not move the page beneath the compact widget.
- Generated text is displayed as text and supported formatting; model output is not treated as executable page HTML.

## Daily usage allowance

- Clariva applies two independent daily safeguards: a personal usage limit for each verified account and a shared usage limit for the platform. These limits reset on the next Nigeria calendar day.
- The widget refreshes the personal remaining-request count when opened and updates it after each accepted request. When a limit is reached, the learner sees a short, considerate message explaining that the relevant usage limit resets tomorrow; internal quota details and server explanations are not exposed.
- If the shared platform limit is reached while a learner still has personal requests available, the widget identifies the restriction as Clariva's daily usage limit without exposing the shared allowance or other learners' activity.
- Provider failover attempts are not separate learner requests; the learner quota is consumed once per accepted request. Provider and unexpected service failures use a neutral temporary-availability message rather than implying that the learner's internet connection is at fault.

## Accuracy and responsible use

AI responses can contain incorrect, incomplete or misleading information, including mathematical working. Learners should check important claims, calculations and course-specific interpretations against lecturer guidance and authoritative course materials. The assistant should explain its reasoning clearly and show units, assumptions and intermediate steps when relevant.

The assistant does not make an AI-generated answer an official university answer, past question or NUC-approved statement. Students remain responsible for their submissions and academic decisions.

## Current limitations

- The assistant does not yet retrieve or cite Clariva's private course-resource library automatically.
- It is not the PDF ingestion, curriculum extraction, flashcard-generation or CBT question-import pipeline.
- Conversation history is held in the active page session and is not a separately persisted chat archive.
- Availability and response capacity depend on the service's configured safeguards and provider availability.

## Privacy and account access

The assistant is available to signed-in, verified Clariva accounts. Provider credentials and service configuration are managed by Clariva and are not exposed in the learner interface. Usage and reliability monitoring is restricted to authorised platform oversight.

For account-access issues, technical support or correction requests, contact the platform owner at **Proidea2025@gmail.com**.
