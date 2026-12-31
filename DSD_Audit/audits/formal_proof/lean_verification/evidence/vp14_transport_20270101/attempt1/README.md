Run 53039186032, job 164234159207, commit 6ecc9ca00c4bb5c6a8d73ccd9d82482f233f031a.
VP13 regeneration and both baseline comparisons PASS; 18 checker controls PASS.
VP14 generic 10 exact roots strict PASS. Pinned compile failed because
warningAsError caught unused lambda binder c (line 86). Extracts from
GitHub job logs are not original artifact files; timestamps stripped.
The failed source is preserved byte-for-byte. All 9 pinned dependency
reports were printed, but failed strict exit is NOT a verification pass.
Fix replaces the unused binder with underscore only; retry required.
