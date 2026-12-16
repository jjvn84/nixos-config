{ pkgs, ... }:
{

  # Install and configure Zed
  programs.zed-editor = {
    enable = true;

    # Extensions from https://zed.dev/extensions
    extensions = [
      # Container tools
      "dockerfile"
      "docker-compose"

      # General tools
      "toml"
      "cspell"
      "rainbow-csv"

      # Nix
      "nix"

      # Infrastructure as code
      "opentofu"

      # SQL
      "sql"
    ];

    # Tools made available to Zed (language servers, formatters, runtimes).
    # Python, Rust, and OpenTofu toolchains are intentionally left to each
    # project's flake/dev shell, which Zed loads via direnv.
    extraPackages = with pkgs; [
      # Nix
      nixd
      nixfmt

      # TOML
      taplo

      # Docker
      dockerfile-language-server
      docker-language-server
    ];

    userSettings = {
      # Ease the transition from VS Code.
      base_keymap = "VSCode";

      theme = {
        mode = "dark";
        dark = "One Dark";
        light = "One Light";
      };

      # Match VS Code's editor.formatOnSave.
      format_on_save = "on";
      ensure_final_newline_on_save = true;
      remove_trailing_whitespace_on_save = true;

      # Inline diagnostics (similar to VS Code's Error Lens).
      diagnostics.inline.enabled = true;

      # Useful inline type/parameter hints for Rust, Python, etc.
      inlay_hints = {
        enabled = true;
        show_type_hints = true;
        show_parameter_hints = true;
        show_other_hints = true;
      };

      # Use Zed's built-in Prettier integration for HTML, JSON, JavaScript,
      # TypeScript, CSS, Markdown, YAML, etc. It prefers a project-local
      # node_modules/prettier when present and otherwise uses Zed's managed
      # Prettier installation.
      prettier.allowed = true;

      # Automatically use direnv environments (direnv is configured in home.nix).
      load_direnv = "direct";

      # OpenCode as an ACP external agent in Zed's Agent Panel.
      # Authenticate once with `opencode auth login`.
      agent_servers.OpenCode = {
        type = "custom";
        command = "${pkgs.opencode}/bin/opencode";
        args = [ "acp" ];
        env = { };
      };

      file_types = {
        "OpenTofu" = [
          "tf"
          "tofu"
        ];
        "OpenTofu Vars" = [ "tfvars" ];
        "Dockerfile" = [
          "Dockerfile.*"
          "Containerfile.*"
        ];
      };

      lsp = {
        # Use Clippy for Rust diagnostics so Clippy-only lints appear in the
        # editor, matching the VS Code configuration.
        "rust-analyzer".initialization_options.check = {
          command = "clippy";
          extraArgs = [
            "--"
            "-D"
            "warnings"
          ];
        };

        # Match the Python type-checking mode used in VS Code.
        basedpyright.settings.basedpyright.analysis.typeCheckingMode = "standard";
      };

      languages = {
        # Prefer nixd over nil so only one Nix language server runs.
        "Nix" = {
          language_servers = [
            "nixd"
            "!nil"
          ];
          format_on_save = "on";
          formatter.external = {
            command = "${pkgs.nixfmt}/bin/nixfmt";
            arguments = [ "-" ];
          };
        };

        # TOML support with the opt-in Taplo language server.
        "TOML" = {
          language_servers = [ "taplo" ];
          format_on_save = "on";
          formatter = "language_server";
        };

        "OpenTofu" = {
          format_on_save = "on";
          formatter = "language_server";
        };

        "OpenTofu Vars" = {
          format_on_save = "on";
          formatter = "language_server";
        };

        "Python" = {
          format_on_save = "on";
          formatter.language_server.name = "ruff";
        };
      };
    };
  };
}
