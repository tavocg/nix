{ self, inputs, ... }: {
    flake.nixosModules.packagesBase = { config, pkgs, ... }: {
        imports = [ self.nixosModules.packagesEmacs ];

        environment.systemPackages = with pkgs; [
            # editors
            neovim
            config.local.packages.emacs

            # files
            yazi
            trash-cli
            file

            # finance
            ledger

            # hardware
            usbutils
            bluetui

            # cli tools
            tmux
            btop
            bubblewrap
            dnsutils
            eza
            fd
            fzf
            glow
            jq
            openssl
            pv
            ripgrep
            sqlite
            inputs.wlctl.packages.${pkgs.stdenv.hostPlatform.system}.default

            # documents
            mupdf-headless
            poppler-utils
            zbar
            qrencode

            # media
            ffmpeg-full
            imagemagick
            exiftool
            librsvg
            tesseract
            wiremix
            # cliamp

            # typesetting
            groff
            ghostscript
            pandoc
            graplang
            tectonic
            typst
            tinymist
            flex

            # language
            ispell
            (aspellWithDicts (
                dicts: with dicts; [
                    en
                    es
                    fr
                    de
                    pt_BR
                    pt_PT
                ]
            ))

            # archiving
            arj
            atool
            brotli
            bzip2
            cabextract
            cpio
            gzip
            gnutar
            lhasa
            libarchive
            lrzip
            lz4
            lzip
            lzop
            p7zip
            pbzip2
            pigz
            pixz
            # FIXME: Replace this override with unar once the following succeeds.
            # nix build .#nixosConfigurations.desktop.pkgs.unar --no-link
            # Clang 23 rejects GNUstep 1.29's constant-string probe and
            # the __block instance variable in its public headers.
            (
                let
                    clangStdenv = llvmPackages_21.stdenv;
                in
                unar.override {
                    inherit clangStdenv;
                    gnustep-base = pkgs.gnustep-base.override { inherit clangStdenv; };
                }
            )
            unzip
            zip
            unrar
            xz
            zopfli
            zstd

            # misc
            (pass.withExtensions (exts: [ exts.pass-otp ]))
        ];
    };
}
