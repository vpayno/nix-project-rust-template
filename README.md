# nix-project-rust-template

Nix flake Rust project template.

## Developer Enviromnent

I'm using a Nix flake with a `devShell` and with `nix-direnv/direnv` to automatically enter and exit the shell.

## Releases/Tags

### list tags

```bash { name=tag-list excludeFromRunAll=true interactive=true mimeType=text/plain closeTerminalOnSuccess=true background=false }
nix run .#tag-list
```

```text
$ tag-list


   Date                    │ Tag          │ Subject
  ─────────────────────────┼──────────────┼─────────────────────────────────────────
   2026-11-29 15:07:36:UTC │ 20261129.0.0 │ 20261129.0.0: 1st working version
   2026-11-28 19:53:49:UTC │ 20261128.0.0 │ 20261128.0.0: initial nix flake & crate
```

### tag new release

RunMe playbook for running `tag-release` interactively:

```bash { name=tag-release excludeFromRunAll=true interactive=true mimeType=text/plain closeTerminalOnSuccess=true background=false }
stty cols 80
stty rows 24

nix run .#tag-release ask
```

There are two ways to run tag-releae from the command line:

- with the arguments passed via the command line

```text
$ tag-release minior "fix blah blah"
```

- interactively via "ask" mode

```text
$ tag-release ask

Type of version bump:
  major
> minor
  patch

release note
> fix blah blah

enter submit

Mode: minor
 Tag: 20261129.0.0 -> 20261129.1.0
Note: fix blah blah



   Upgrading rust-project-template from 20261129.0.0 to 20261129.1.0


[main 64a1573] release(20261129.1.0): fix blah blah
 3 files changed, 11 insertions(+), 11 deletions(-)


tag 20261129.1.0
Tagger: Victor Payno <vpayno.oss@gmail.com>
Date:   Sun Nov 29 10:19:35 2026 -0800

20261129.1.0: fix blah blah
-----BEGIN SSH SIGNATURE-----
U1NIU0lHAAAAAQAAADMAAAALc3NoLWVkMjU1MTkAAAAgh5d4gIc2nkbIGBrigW7uF5PSfu
XXar3loR24LO2tnEgAAAADZ2l0AAAAAAAAAAZzaGE1MTIAAABTAAAAC3NzaC1lZDI1NTE5
AAAAQHiPDwofZz72dpCav+K6h0MNgejuebE58VrPWfB7B1CsDwtaF+cgirpCyiQ/+leUO4
QfEXakLE/8szLZJdb5UgY=
-----END SSH SIGNATURE-----

commit 64a15735677d42225d96531e6dae324aba418ded (HEAD -> main, tag: 20261129.1.0)
Author: Victor Payno <vpayno.oss@gmail.com>
Date:   Sun Nov 29 10:19:35 2026 -0800

    release(20261129.1.0): fix blah blah

diff --git a/Cargo.lock b/Cargo.lock
index 53eb4b1..955e6f5 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -4,4 +4,4 @@ version = 4

 [[package]]
 name = "rust-project-template"
-version = "20261129.0.0"
+version = "20261129.1.0"
diff --git a/Cargo.toml b/Cargo.toml
index a40d1d4..e33fb58 100644
--- a/Cargo.toml
+++ b/Cargo.toml
@@ -6,7 +6,7 @@ license     = "MIT OR Apache-2.0"
 name        = "rust-project-template"
 readme      = "README.md"
 repository  = "https://codeberg.org/vpayno/nix-project-rust-template"
-version     = "20261129.0.0"
+version     = "20261129.1.0"

 authors = [
   "Victor Payno <vpayno.oss@gmail.com>",
diff --git a/flake.nix b/flake.nix
index 9b1653a..8c9712d 100644
--- a/flake.nix
+++ b/flake.nix
@@ -50,7 +50,7 @@
         }:
         let
           pname = "nix-project-rust-template";
-          version = "20261129.0.0";
+          version = "20261129.1.0";
           name = "${pname}-${version}";

           flake_repo_url = "github:vpayno/nix-project-rust-template";

 Push tag 20261129.1.0?

    Yes        No

←→ toggle • enter submit • y Yes • n No
```
