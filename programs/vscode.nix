{ pkgs, ... }:
{

  # Install and configure Visual Studio Code
  programs.vscode = {
    enable = true;
    # Install extensions
    profiles.default.extensions =
      with pkgs.vscode-extensions;
      [
        # Container tools
        ms-azuretools.vscode-docker # Docker container, image, and Compose management
        docker.docker # Docker DX extension from Docker Inc.
        ms-azuretools.vscode-containers # Container tools and views for Docker/Podman

        # General tools
        fill-labs.dependi # Dependency version and update management
        usernamehw.errorlens # Inline editor diagnostics (errors and warnings)
        tamasfe.even-better-toml # TOML language support
        mhutchie.git-graph # Git commit graph and repository history viewer
        mechatroner.rainbow-csv # CSV/TSV syntax highlighting and querying
        streetsidesoftware.code-spell-checker # Spell checker for code and comments

        # JavaScript
        esbenp.prettier-vscode # Prettier code formatter

        # Nix
        jnoortheen.nix-ide # Nix language support and tooling
        mkhl.direnv # direnv integration
        arrterian.nix-env-selector # Select Nix development environments

        # Python
        ms-python.python # Python language support
        ms-python.vscode-pylance # Pylance Python language server
        ms-python.pylint # Pylint linter integration
        ms-python.debugpy # Python debugger
        ms-toolsai.jupyter # Jupyter notebook support
        ms-toolsai.jupyter-keymap # Jupyter notebook keybindings
        ms-toolsai.jupyter-renderers # Additional Jupyter output renderers

        # Remote tools
        ms-vscode-remote.remote-ssh # Remote development over SSH
        ms-vscode-remote.remote-ssh-edit # Edit SSH configuration files from VS Code
        ms-vscode.remote-explorer # View and manage remote connections

        # Rust
        rust-lang.rust-analyzer # Rust language server and tooling

        # Viewers
        ms-toolsai.datawrangler # Data viewer and wrangler for notebooks/datasets
      ]
      ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
        {
          # Python auto-formatting with autopep8
          name = "autopep8";
          publisher = "ms-python";
          version = "2026.6.0";
          sha256 = "sha256-3n/SRVmaQ41F3291CFADj6oNf+zVnoN9ljmwy2DRfbU=";
        }
        {
          # Dioxus framework tooling
          name = "dioxus";
          publisher = "dioxuslabs";
          version = "0.7.3";
          sha256 = "sha256-FwHjYjFy0Dk0i7G+Y8htwXKk2+lAqol2lTNkK4zzrd8=";
        }
        {
          # OpenTofu language support
          name = "vscode-opentofu";
          publisher = "opentofu";
          version = "0.6.3";
          sha256 = "sha256-q1Em4j1vlwCKcoXWRUArVkGlAMIrGb9onJBWlUFjRgU=";
        }
        {
          # Path autocompletion in editor inputs
          name = "path-autocomplete";
          publisher = "ionutvmi";
          version = "1.26.0";
          sha256 = "sha256-DVHAhQnc78yf1dwjmRxhWNYCsSiYlvJlmqhtO4jKofE=";
        }
        {
          # SQLTools database client and query runner
          name = "sqltools";
          publisher = "mtxr";
          version = "0.28.6"; # Adjust version if a newer one is live
          sha256 = "sha256-SpVFH+Qf9tpnNm4J5z3fOhWzzYP0LknDNm88JHMxkIU=";
        }
      ];
    # Set the theme in userSettings
    profiles.default.userSettings = {
      "editor.formatOnSave" = true;
      "workbench.colorTheme" = "Dark Modern";
      "python.analysis.typeCheckingMode" = "standard";

      # Use Clippy for Rust diagnostics so Clippy-only lints appear in the
      # editor. rust-analyzer already passes `--all-targets`.
      "rust-analyzer.check.command" = "clippy";
      "rust-analyzer.check.extraArgs" = [
        "--"
        "-D"
        "warnings"
      ];

      # The marketplace VSIX bundles an ARM64 `tofu-ls`, which fails on x86_64
      # with exit code 126 ("cannot execute binary file"). Point the extension
      # at the x86_64 builds from Nix instead.
      "opentofu.languageServer.path" = "${pkgs.tofu-ls}/bin/tofu-ls";
      "opentofu.languageServer.tofu.path" = "${pkgs.opentofu}/bin/tofu";

      # Language-scoped settings use "[<language id>]", not a dotted setting.
      # This extension's language ids are `opentofu` (.tf/.tofu) and
      # `opentofu-vars` (.tfvars); multiple language ids share one block.
      "[opentofu][opentofu-vars]" = {
        "editor.defaultFormatter" = "opentofu.vscode-opentofu";
        "editor.formatOnSave" = true;
        "editor.formatOnSaveMode" = "file";
      };
    };
  };
}
