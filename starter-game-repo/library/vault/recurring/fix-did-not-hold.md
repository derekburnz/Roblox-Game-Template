---
name: fix-did-not-hold
description: A fix merges and passes its test, but the owner does not see it in the real thing and has to ask again
areas: [all]
match: ["still", "again", "did not hold", "asked again", "earlier fix", "every copy"]
---
# A fix that did not hold in the real thing

**Keeps happening:** The fix is tested only where it was written: a test with made up data, one size, a fresh account. The real thing differs. The switch is off, or needs another switch. A setting or older data takes another path. Real data is longer, or lands later, than the test's. The narrowest reading of the ask was built. Or users still run older code. The issue closes on the merge, so nobody looks again until the owner does.

**Seen:** carried over with the kit. In the project it came from, one audit found more than twenty asks the owner had to repeat, several of them three or four times.

**Check:**
- The pull request has its three Proof lines (`library/_shared/rules.md` section 2), and Seen walks the owner's own way in.
- A bug fix names the test that fails without it.
- A repeat ask starts by finding why the last fix did not show. Only then is code changed.
- A thing that exists in several copies is fixed in every copy.
- The issue closes after the check in the real thing, not at the merge.

**Scripted:** not yet. A script can require the Proof lines in the pull request body. Whether Seen really covers the change is the reviewer's.
