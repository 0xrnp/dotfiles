# Command output

Command output here is condensed to save tokens, keeping every signal and
dropping costly noise. Treat it as the complete result, and batch related
commands into one call to avoid extra turns. Truncated results state their
recovery path in their own output. Re-run a command as `rtk bypass <cmd>` only
when its result is unusable: empty when output was clearly expected,
contradicting its exit code, or garbled.

Write the `rtk` form yourself: `rtk ls`, `rtk git`, `rtk grep`, `rtk rg`,
`rtk find`, `rtk wc`, `rtk jq`, `rtk read <file>` (not `cat`), `rtk tsc` (not
`npx tsc`), `rtk cargo`, `rtk go`, `rtk docker`, `rtk aws`, `rtk psql`,
`rtk curl`. A hook rewrites these otherwise, and a rewrite after auto mode has
checked the call makes it fail and need a retry.
