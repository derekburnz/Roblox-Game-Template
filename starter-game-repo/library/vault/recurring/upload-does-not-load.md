---
name: upload-does-not-load
description: A picture, sound or animation is blank in the real game, or an upload gets the account in trouble
areas: [model, motion-fx, ui]
match: ["blank", "does not load", "grey", "moderated", "wrong owner", "upload", "placeholder"]
---
# An upload that does not load

**Keeps happening:** An asset uploaded under a person loads in Studio for that person and is blank for players in a group-owned game. Placeholder art hides it for days. A picture is uploaded before anyone looked at its shape, and an automatic filter misreads it: the account that uploaded is the one suspended.

**Seen:** carried over from the first game, where one misread icon cost a week's suspension.

**Check:**
- Every picture passes the image gate first (`library/areas/review-qa/image-gate.md`), and only files on `.github/upload-allow.txt` upload.
- The upload runs through `upload-asset.yml` with the game's owner as the creator.
- Each new id is seen loading on dev, then on live after its push.
- After a model's face or colour changes, every picture that shows it is rendered and uploaded again.

**Scripted:** in part. `upload-asset.yml` refuses a file that is not on the allow list or is on the blocked list. Loading on dev is checked by eye or with the asset check.
