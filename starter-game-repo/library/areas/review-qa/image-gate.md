# Image gate (review-qa area): read before any picture reaches Roblox

Every image goes through this gate before it reaches Roblox by any route: the upload workflow, a store workflow, or by hand.

Learned the hard way: in the first game the owner's Roblox account was suspended for a week after Roblox's filter misread a plain thumbs up icon as rude. An automatic filter judges shapes, not intent, and the account that uploads pays.

## An image FAILS if it has any of these
- hands, fingers or thumbs, in any pose
- a long rounded shape standing on its own: a stub, a tube, an upright capsule or a knob on top
- skin tone blobs, or large skin tone fields
- floating brown blobs or splats
- real-money symbols ($, € and the like)
- text other than the game's title or a short item badge such as "2x" or "+1"; logos; weapons; body parts

How to check: look at it full size, at 48 px and at 24 px, and as a black silhouette of the subject. When in doubt, it is a FAIL.

## How a picture gets uploaded
1. Review-QA makes a sheet per picture (full size, 48 px, 24 px, silhouette) and looks at it.
2. Gate PR: on its own branch Review-QA appends `sha256  path` lines to `.github/upload-allow.txt` (exactly as `sha256sum <path>` prints them), opens the PR ready for review with a title starting `Upload gate:`. It merges itself on green when it only adds lines to that one file.
3. Once the gate PR and the art PR are both merged, a gameplay or tools thread dispatches `upload-asset.yml` on main. The workflow refuses any file whose sha256 and path are not on main's allow list, and any file whose sha256 is on `.github/upload-blocked.txt`, for good and under any name.
4. One run at a time, at most 20 files a run, stopping at the first refusal by Roblox. A refusal is reported to the coordinator at once and the file's sha256 goes on the blocked list.
5. A changed file needs a new line: the sha256 must match.

The store page art (icon, thumbnails) is uploaded by the owner unless `library/_shared/owner.md` says otherwise. It passes this gate first all the same.

## Verdicts
Write each verdict on the PR that carries the picture: the file, its sha256 prefix, PASS or FAIL, and what you saw. Nothing is kept here.
