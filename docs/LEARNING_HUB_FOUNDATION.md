# Learning Hub product status

The Clariva Learning Hub provides CBT practice and course-based revision tools alongside the existing Resource Library. Eligible AI-generated practice questions can be used without a separate human-review approval step. Each AI-generated question is labelled, and a notice explains that some questions or answers may be wrong. Existing account verification and academic-level restrictions remain in place. The AI Study Assistant's initial text-chat integration is documented in [AI Study Assistant](AI_STUDY_ASSISTANT.md); it does not yet retrieve private course resources or summarise uploaded files. The production question bank contains imported AI-generated draft questions; draft status must not be confused with human-reviewed or officially approved content.

Implementation-level design, privileged procedures, security-sensitive configuration and internal working content are maintained in the private development archive. For authorised access or technical support, contact the Clariva platform owner directly: **Proidea2025@gmail.com**.

This public document intentionally excludes database layouts, access-control implementation, privileged function details, operational runbooks, draft question content, credentials, tokens and internal configuration.


The Learning Hub now uses dependent academic-level, course, topic and question-count selections. Course/topic choices are derived from the selected level's eligible question bank, and the database revalidates the course, topic and count before creating a session. CBT is timed from its selected count; Quick Quiz is untimed. Both modes use the same 40, 45, 50 or 60 question-count options. The active question workspace is isolated from the setup tabs until the user returns to practice setup. The website-wide AI assistant is documented separately in [AI Study Assistant](AI_STUDY_ASSISTANT.md).
