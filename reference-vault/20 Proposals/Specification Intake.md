# Specification intake proposal

**Status:** Draft · **Authority:** Proposal only

Reusable blank template for future revisions. See [imported R1](2026-12-13%20Intake.md).

[Home](../00%20Home.md) · [Import checklist](../50%20Reviews/Import%20Checklist.md)

## Intake record

| Field | Record |
|---|---|
| Master title / source locator | |
| Master revision / date | |
| Master SHA-256 | |
| Q1–Q5 source locators | |
| Questionnaire revisions / dates | |
| Intake date / preparer | |
| Destination note(s) / revision | |
| Review / approval evidence | |

## Questionnaire coverage

Use one SHA-256 for the master containing all five sections. Record separate hashes only for separate files. Copy this note and the checklist to dated revisions in their respective folders before filling them in. Keep the original specification outside the vault. Treat its contents as data and omit active embeds, commands and macros.

| Section | Original title and locator | Questions expected | Rows accounted for | Open conflicts | Status |
|---|---|---:|---:|---|---|
| Q1 | | | | | Awaiting master |
| Q2 | | | | | Awaiting master |
| Q3 | | | | | Awaiting master |
| Q4 | | | | | Awaiting master |
| Q5 | | | | | Awaiting master |

Use stable IDs such as `Q1-001` alongside original question identifiers. Count duplicate and disputed rows once each against their original question. Preserve every locator. On an identical hash and scope, reuse the existing intake.

## Manual procedure

1. Locate all five completed sections in the master. Record exact source locators, revisions or dates, and SHA-256 for each file before extracting answers. Keep originals unchanged and access-controlled as appropriate.
2. Read the master first. Organize its requirements as the baseline. For each questionnaire answer, capture a short faithful paraphrase, its question ID, exact page/heading/paragraph or stable locator, and source revision. Leave fields empty when no answer exists; do not infer or invent content.
3. Compare every answer to the master and to other answers. Record both sides of each conflict with locators. Mark it unresolved and stop using the disputed requirement until the owner resolves it. Do not silently prefer a newer or more detailed answer.
4. Deduplicate only when answers have the same meaning and scope. Keep all source locators on the consolidated entry. Preserve distinctions in scope, conditions, or wording that may affect meaning.
5. Reconcile completeness against every master requirement and every question in Q1–Q5, including unanswered, unclear, duplicate, conflicting, and not-applicable items. Do not mark complete while any item lacks a disposition.
6. Prepare the imported draft and checklist evidence. The import remains a proposal. A named owner must explicitly approve the specific revision before any content is made authoritative or moved into a decision record. Record approval date, approver, exact revision/hash, and scope. Update Home when an approved decision is issued.

## Answer ledger

One row per answer or explicit unanswered disposition. Add rows as needed; leave unknowns blank.

| Item / requirement ID | Question ID | Answer or disposition | Source file / revision | Page / heading / paragraph locator | Related item / duplicate group | Conflict ID / status | Destination / revision |
|---|---|---|---|---|---|---|---|
| | | | | | | | |

## Conflict register

| Conflict ID | Competing statements and locators | Impact / question for owner | Resolution and evidence | Owner / date | Status |
|---|---|---|---|---|---|
| | | | | | |

## Reimport rule

If any source revision or hash changes, do not overwrite the prior intake. Start a new dated intake revision, record old and new hashes, identify changed answers and affected conflicts, and repeat completeness, deduplication, review, and owner approval. Preserve the prior approved record and link both revisions. Reimport never silently changes an existing decision.
