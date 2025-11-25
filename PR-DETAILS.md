# PR Details

This pull request introduces two core smart contracts for the Evidence-Based-Scholarships project.

## Summary
- Added `scholar-vault` contract to manage locked scholarship funds and conditional disbursements.
- Added `edu-records-oracle` contract to store verified academic metrics for students.

## Implementation Notes
- No cross-contract calls or traits are used; each contract is self-contained.
- Eligibility checks in `scholar-vault` rely on GPA and credit thresholds passed in as arguments.
- Academic records store GPA (scaled by 100), earned credits, and an attendance flag.

## Testing
- Run `clarinet check` to validate contract syntax and static analysis.
- Future work: add unit tests in the `tests` directory for both contracts.
