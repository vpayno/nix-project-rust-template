# flake.nix
{
  description = "Flake for rust development";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-26.05";

    flake-parts.url = "github:hercules-ci/flake-parts";

    treefmt-conf = {
      url = "github:vpayno/nix-treefmt-conf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      flake-parts,
      treefmt-conf,
      rust-overlay,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
      ];

      perSystem =
        {
          config,
          self',
          inputs',
          # pkgs,
          system,
          ...
        }:
        let
          pname = "nix-project-rust-template";
          version = "20261129.0.0";
          name = "${pname}-${version}";

          flake_repo_url = "github:vpayno/nix-project-rust-template";

          myOverlaysUnstableAmd64 = import ./nix/overlays/unstable-amd64.nix;
          myOverlaysStableAmd64 = import ./nix/overlays/stable-amd64.nix;

          myOverlaysUnstableArm64 = import ./nix/overlays/unstable-arm64.nix;
          myOverlaysStableArm64 = import ./nix/overlays/stable-arm64.nix;

          myOverlaysUnstableDarwin = import ./nix/overlays/unstable-darwin.nix;
          myOverlaysStableDarwin = import ./nix/overlays/stable-darwin.nix;

          myOverlayUnstableGlobal = import ./nix/overlays/unstable-global.nix;
          myOverlayStableGlobal = import ./nix/overlays/stable-global.nix;

          selectUnstableOverlay =
            system:
            {
              "x86_64-linux" = myOverlaysUnstableAmd64;
              "aarch64-linux" = myOverlaysUnstableArm64;
              "aarch64-darwin" = myOverlaysUnstableDarwin;
            }
            .${system} or (throw "nixpkgs-unstable system ${system} not supported");

          selectStableOverlay =
            system:
            {
              "x86_64-linux" = myOverlaysStableAmd64;
              "aarch64-linux" = myOverlaysStableArm64;
              "aarch64-darwin" = myOverlaysStableDarwin;
            }
            .${system} or (throw "nixpkgs-stable system ${system} not supported");

          nixpkgsConfig = {
            allowUnfree = true;
            permittedInsecurePackages = [
            ];
          };

          pkgs = import inputs.nixpkgs {
            inherit system;
            config = nixpkgsConfig;
            overlays = [
              (selectUnstableOverlay system)
              (import rust-overlay)
              myOverlayUnstableGlobal
            ];
          };

          pkgs-stable = import inputs.nixpkgs-stable {
            inherit system;
            config = nixpkgsConfig;
            overlays = [
              (selectStableOverlay system)
              (import rust-overlay)
              myOverlayStableGlobal
            ];
          };

          metadata = {
            homepage = "https://codeberg.org/vpayno/nix-project-rust-template";
            description = "Nixified Rust project template";
            license = with pkgs.lib.licenses; [
              asl20
              mit
            ];
            # maintainers = with pkgs.lib.maintainers; [vpayno];
            maintainers = [
              {
                email = "vpayno@users.noreply.github.com";
                github = "vpayno";
                githubId = 3181575;
                name = "Victor Payno";
              }
            ];
            inherit version;
          };

          usageMessagePre = ''
            Available ${name} flake commands:

              nix run .#flakeShowUsage | .#default     # this message
          '';

          scriptMetadata = {
            flake-show-usage =
              let
                pname = "flake-show-usage";
                inherit version;
                name = "${pname}-${version}";
              in
              {
                inherit pname version name;
                meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                  description = "Script that shows the flake usage screen";
                  inherit pname version name;
                };
              };

            flake-show-version =
              let
                pname = "flake-show-version";
                inherit version;
                name = "${pname}-${version}";
              in
              {
                inherit pname version name;
                meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                  description = "Script that shows the flake version message";
                  inherit pname version name;
                };
              };

            tag-release =
              let
                pname = "tag-release";
                inherit version;
                name = "${pname}-${version}";
              in
              {
                inherit pname version name;
                meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                  description = "Script that tags/releases the Python project";
                  inherit pname version name;
                };
              };

            tag-list =
              let
                pname = "tag-list";
                inherit version;
                name = "${pname}-${version}";
              in
              {
                inherit pname version name;
                meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                  description = "Script that list the latest tags";
                  inherit pname version name;
                };
              };

            check-all =
              let
                pname = "check-all";
                inherit version;
                name = "${pname}-${version}";
              in
              {
                inherit pname version name;
                meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                  description = "Script that run all rust checks";
                  inherit pname version name;
                };
              };
          };

          mkPureShellApplication =
            {
              name,
              meta,
              runtimeInputs,
              text,
            }:
            pkgs.symlinkJoin {
              inherit name;
              meta = meta // {
                mainProgram = "${name}";
              };
              paths = [
                (pkgs.writeShellApplication {
                  inherit
                    name
                    runtimeInputs
                    meta
                    text
                    ;
                })
              ];
              buildInputs = with pkgs; [
                makeWrapper
              ];
              postBuild = "wrapProgram $out/bin/${name} --set PATH $out/bin";
            };

          scripts = {
            flake-show-usage = mkPureShellApplication {
              name = scriptMetadata.flake-show-usage.pname;
              meta = scriptMetadata.flake-show-usage.meta;
              runtimeInputs = with pkgs; [
                coreutils
                jq
                gnugrep
                nix
              ];
              text = ''
                declare json_text
                declare -a commands
                declare -a comments
                declare -i i

                printf "\n"
                printf "%s" "${usageMessagePre}"
                printf "\n"

                json_text="$(nix flake show --json 2>/dev/null | jq --sort-keys .)"

                mapfile -t commands < <(printf "%s" "$json_text" | jq -r --arg system "${system}" '.apps[$system] | to_entries[] | select(.key | test("^(default|flakeShowUsage)$") | not) | "\("nix run .#")\(.key)"')
                mapfile -t comments < <(printf "%s" "$json_text" | jq -r --arg system "${system}" '.apps[$system] | to_entries[] | select(.key | test("^(default|flakeShowUsage)$") | not) | "\("# ")\(.value.description)"')

                for ((i = 0; i < ''${#commands[@]}; i++)); do
                  printf "  %-40s %s\n" "''${commands[$i]}" "''${comments[$i]}"
                done

                printf "\n"

                mapfile -t commands < <(printf "%s" "$json_text" | jq -r --arg system "${system}" '.devShells[$system] | to_entries[] | "\("nix develop .#")\(.key)"')
                mapfile -t comments < <(printf "%s" "$json_text" | jq -r --arg system "${system}" '.devShells[$system] | to_entries[] | "\("# ")\(.value.name)"')

                for ((i = 0; i < ''${#commands[@]}; i++)); do
                  printf "  %-40s %s\n" "''${commands[$i]}" "''${comments[$i]}"
                done

                printf "\n"
              '';
            };

            flake-show-version = mkPureShellApplication {
              name = scriptMetadata.flake-show-version.pname;
              meta = scriptMetadata.flake-show-version.meta;
              runtimeInputs = with pkgs; [
                coreutils
              ];
              text = ''
                printf "%s version: %s\n" "${pname}" "${version}"
              '';
            };

            tag-release = mkPureShellApplication {
              name = scriptMetadata.tag-release.pname;
              meta = scriptMetadata.tag-release.meta;
              runtimeInputs =
                with pkgs;
                [
                  cargo-edit
                  coreutils
                  gawk-with-extensions
                  git
                  # git-cliff
                  gnugrep
                  gnused
                  gum
                  less
                  # moreutils
                  openssh
                  openssl_3_5
                  # toml-cli
                  # yq-go
                ]
                ++ (
                  with pkgs;
                  if stdenv.hostPlatform.isLinux then
                    [
                      alsa-lib.dev # pure script, we need to pull this in for cargo build
                    ]
                  else
                    [ ]
                )
                ++ [
                  self'.packages.rust-stable
                ];
              text = ''
                declare current_branch
                current_branch="$(git branch --show-current)"

                if [[ ! $current_branch =~ ^(main|master)$ ]]; then
                  printf "\n"
                  printf "ERROR: you must be on the (main|master) branch before running this script.\n"
                  printf "\n"
                  exit 1
                fi

                if ! git diff-index --quiet HEAD; then
                  printf "\n"
                  printf "ERROR: git repo is dirty, commit or stash all of your changes before running this script.\n"
                  printf "\n"
                  exit 1
                fi

                # the double single quotes escape the $ so we can use it as a bash variable instead of a nix variable
                declare bump_mode="''${1:-}"
                declare note="''${2:-}"

                # secret mode
                if [[ $bump_mode =~ ^ask$ ]]; then
                  printf "\n"
                  bump_mode="$(gum choose --header.foreground=250 --header="Type of version bump:" --selected="minor" major minor patch)"
                  note="$(gum input --header.foreground=250 --header="release note" --placeholder="fix something")"
                  printf "\n"
                fi

                if [[ -z $bump_mode ]] || [[ -z $note ]]; then
                  printf "\n"
                  printf "Usage: nix run .#tag-release -- %s \"%s\"\n" "(major|minor|patch)" "fixed blah blah"
                  printf "\n"
                  exit 1
                fi

                if [[ ! $bump_mode =~ ^(major|minor|patch)$ ]]; then
                  printf "\n"
                  printf "ERROR: bump_mode string \"%s\" doesn't match the format \"^(major|minor|patch)$\"\n" "$bump_mode"
                  printf "\n"
                  exit 1
                fi

                declare version="${version}"

                case $bump_mode in
                  "major")
                    version="$(date +%Y%m%d).0.0"
                    ;;
                  "minor")
                    version="$(echo -n "${version}" | awk '{ split($0, v, "."); print v[1]"."(v[2]+1)".0" }')"
                    ;;
                  "patch")
                    version="$(echo -n "${version}" | awk '{ split($0, v, "."); print v[1]"."v[2]"."(v[3]+1) }')"
                    ;;
                    *)
                    printf "ERROR: invalid version bump mode '%s'\n" "$bump_mode"
                    exit 1
                    ;;
                esac

                if git tag | grep -q -E "^$version$"; then
                  printf "\n"
                  git show --summary "$version"
                  printf "\n"
                  printf "ERROR: tag %s already exists in the local checkout.\n" "$version"
                  printf "\n"
                  exit 1
                fi

                if git ls-remote --exit-code --tags --quiet origin | grep -q -E "refs/tags/$version$"; then
                  printf "\n"
                  git show --summary origin "$version"
                  printf "\n"
                  printf "ERROR: tag %s already exists on the remote.\n" "$version"
                  printf "\n"
                  exit 1
                fi

                # shellcheck disable=SC2155
                declare yesterday_major_version="$(date -d "1 day ago" +%Y%m%d.0.0)"
                declare last_version="${version}"
                # declare last_version
                # last_version="$(git tag --list -n0 | sed -e 's/^v//g' | sort -V | tail -n 1)"

                printf "\n"
                printf "Mode: %s\n" "$bump_mode"
                printf " Tag: %s -> %s\n" "$last_version" "$version"
                printf "Note: %s\n" "$note"
                printf "\n"

                # flake.nix:        version = "v202612128.0.0";
                # flake.nix:        version = "202612128.0.0";
                sed -r -i -e "s/^( +version = \")v?[0-9]{8}.[0-9]+.[0-9]+(\")/\1$version\2/g" ./flake.nix
                printf "\n"

                # git diff ./flake.nix
                # printf "\n"

                git add ./flake.nix
                printf "\n"

                if [[ -f ./Cargo.toml ]]; then
                  # Cargo.toml:version     = "202612128.0.0"
                  # toml set ./Cargo.toml package.version 202612128.0.0 | yq --input-format=toml --output-format=toml | sponge ./Cargo.toml
                  if [[ $bump_mode == "major" ]]; then
                    sed -r -i -e "s/^(version += \")[0-9]{8}.[0-9]+.[0-9]+(\")/\1$yesterday_major_version\2/g" ./Cargo.toml
                    printf "INFO: The from version below is set to last day to work around limitations of cargo set-version.\n"
                  fi
                  cargo set-version --bump="$bump_mode" # major minor patch dev
                  printf "\n"

                  # yq .package.version Cargo.toml
                  # printf "\n"

                  # cargo build
                  # printf "\n"

                  # cargo clippy
                  # printf "\n"

                  # git diff ./Cargo.toml ./Cargo.lock
                  # printf "\n"

                  git add ./Cargo.toml ./Cargo.lock
                  printf "\n"
                fi

                # git-cliff --tag="$version" --output=CHANGELOG.md
                # git add ./CHANGELOG.md
                # printf "\n"

                git commit -m "release($version): $note"
                printf "\n"

                # git commit -m "release($version): $note
                #
                # $(git-cliff "$last_version".. --tag "$version")
                # "
                # printf "\n"

                git tag -a -m "$version: $note" "$version"
                printf "\n"

                # git tag -a -m "$version: $note
                #
                # $(git-cliff "$last_version".. --tag "$version")
                # " "$version"
                # printf "\n"

                git show "$version"
                printf "\n"

                if gum confirm "Push tag $version?"; then
                  git push origin "$current_branch"
                  printf "\n"
                  git push origin tag "$version"
                  printf "\n"
                else
                  printf "\n"
                  printf "Run \"%s\" to push commits and tags.\n" "git push --follow-tags origin $current_branch"
                  printf "\n"
                fi
              '';
            };

            tag-list = mkPureShellApplication {
              name = scriptMetadata.tag-list.pname;
              meta = scriptMetadata.tag-list.meta;
              runtimeInputs = with pkgs; [
                coreutils
                git
                glow
              ];
              text = ''
                declare -i count="''${1:-10}"

                {
                  printf "| Date | Tag | Subject |\n| --- | --- | --- |\n"
                  TZ=UTC git for-each-ref --format="%(if)%(taggerdate)%(then)%(taggerdate:format-local:%Y-%m-%d %H:%M:%S:%Z)%(else)lightweight tag%(end) | %(refname:short) | %(subject) |" --sort=-taggerdate --count="$count" refs/tags
                } | glow --width=0
              '';
            };

            check-all = mkPureShellApplication {
              name = scriptMetadata.check-all.pname;
              meta = scriptMetadata.check-all.meta;
              runtimeInputs =
                with pkgs;
                [
                  coreutils
                ]
                ++ [
                  self'.packages.rust-stable
                ];
              text = ''
                printf "Checking Rust formatting..\n"
                cargo fmt --all --check
                printf "Running Clippy...\n"
                cargo clippy --workspace -- --deny warnings
                printf "Running tests...\n"
                cargo test
              '';
            };
          };

          packageMetadata = {
            rust-project-template = {
              pname = "rust-project-template";
              inherit version;
              meta = pkgs.lib.attrsets.recursiveUpdate metadata {
                inherit pname version;
                mainProgram = "rust-project-template";
              };
            };
          };

          rustLinuxOnlyPkgs =
            with pkgs;
            if stdenv.hostPlatform.isLinux then
              [
                cargo-deb
                cargo-llvm-cov
                cargo-ui
                alsa-lib.dev
              ]
            else
              [ ];

          rustDevShellBuildInputs = [
            pkgs.rust-bin.stable.latest.default
          ]
          ++ (with pkgs; [
            bacon
            cargo-about
            cargo-audit
            cargo-binutils
            cargo-bump
            cargo-bundle
            cargo-deny
            cargo-edit
            cargo-flamegraph
            cargo-fuzz
            cargo-hack
            cargo-info
            cargo-license
            cargo-lock
            cargo-msrv
            cargo-outdated
            cargo-readme
            cargo-seek
            cargo-sort
            cargo-spellcheck
            cargo-tarpaulin
            cargo-toml-lint
            cargo-update
            cargo-vet
            cargo-watch
            grcov
            rust-analyzer
            rust-code-analysis
            rustycli
            sccache
          ])
          ++ rustLinuxOnlyPkgs;

          devShellCommonPackages =
            with pkgs;
            [
              bashInteractive
              clang
              coreutils
              diffutils
              findutils
              gawk-with-extensions
              gnugrep
              gnused
              jq
              llvm
              moreutils
              openssl_3_5
              patchutils
              toml-cli
              yq-go
            ]
            ++ (with scripts; [
              check-all
              flake-show-usage
              flake-show-version
              tag-list
              tag-release
            ])
            ++ rustDevShellBuildInputs;
        in
        {
          _module.args = {
            inherit pkgs pkgs-stable;
          };

          formatter = treefmt-conf.formatter.${system};

          devShells = {
            default = pkgs.mkShell rec {
              packages = devShellCommonPackages;
              shellMotd = ''
                Starting ${name}
                  nix develop ${flake_repo_url}#default shell..
              '';
              shellHook = ''
                export CARGO_HOME="$PWD/.cargo"
                export RUSTC_WRAPPER="${pkgs.sccache}/bin/sccache"
                export RUSTUP_HOME="$PWD/.rustup"
                export RUST_SRC_PATH="${pkgs.rustPlatform.rustLibSrc}"
                ${pkgs.lib.getExe pkgs.cowsay} "${shellMotd}"
                printf "\n"
                rustc --version
                printf "\n"
              '';
            };

            rust-project-template = self'.packages.rust-project-template.overrideAttrs (oldAttrs: rec {
              nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ devShellCommonPackages;
              env = {
                CARGO_HOME = "$PWD/.cargo";
                PATH = "${pkgs.lib.makeBinPath nativeBuildInputs}:$PATH";
                RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
                RUSTUP_HOME = "$PWD/.rustup";
                RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
              };
            });
          };

          packages = {
            rust-stable = pkgs.rust-bin.stable.latest.default;
            inherit (pkgs)
              rust-analyzer
              ;
            inherit (scripts)
              flake-show-usage
              flake-show-version
              tag-list
              tag-release
              check-all
              ;
            rust-project-template = pkgs.callPackage ./nix/package.nix {
              inherit (packageMetadata.rust-project-template)
                pname
                version
                meta
                ;
            };
          };

          apps = {
            default = self.apps.${system}.flakeShowUsage;
            flakeShowUsage = {
              type = "app";
              program = "${pkgs.lib.getExe scripts.flake-show-usage}";
              meta = scripts.flake-show-usage.meta;
            };
            flakeShowVersion = {
              type = "app";
              program = "${pkgs.lib.getExe scripts.flake-show-version}";
              meta = scripts.flake-show-version.meta;
            };
            tagRelease = {
              type = "app";
              program = "${pkgs.lib.getExe scripts.tag-release}";
              meta = scripts.tag-release.meta;
            };
            tagList = {
              type = "app";
              program = "${pkgs.lib.getExe scripts.tag-list}";
              meta = scripts.tag-list.meta;
            };
            rust-project-template = {
              type = "app";
              program = "${pkgs.lib.getExe self'.packages.rust-project-template}";
              meta = self'.packages.rust-project-template.meta;
            };
            checkAll = {
              type = "app";
              program = "${pkgs.lib.getExe scripts.check-all}";
              meta = scripts.check-all.meta;
            };
          };

          checks = {
          }
          // scripts # add flake scripts to build them as part of the checks run
          // self.packages.${system} # add flake packages to build them as part of the checks run
          // self.devShells.${system}; # build all dev shells as part of the checks run
        };

      flake = {
        overlays = {
          myOverlaysUnstableAmd64 = import ./nix/overlays/unstable-amd64.nix { };
          myOverlaysStableAmd64 = import ./nix/overlays/stable-amd64.nix { };

          myOverlaysUnstableArm64 = import ./nix/overlays/unstable-arm64.nix { };
          myOverlaysStableArm64 = import ./nix/overlays/stable-arm64.nix { };

          myOverlaysUnstableDarwin = import ./nix/overlays/unstable-darwin.nix { };
          myOverlaysStableDarwin = import ./nix/overlays/stable-darwin.nix { };

          myOverlayUnstableGlobal = import ./nix/overlays/unstable-global.nix { };
          myOverlayStableGlobal = import ./nix/overlays/stable-global.nix { };

          oxalica-rust-overlay = rust-overlay;
        };
      };
    };
}
